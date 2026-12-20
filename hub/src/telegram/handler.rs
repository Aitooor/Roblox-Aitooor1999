use std::collections::HashMap;
use std::env;

use chrono::{DateTime, Utc};
use serde_json::Value;
use uuid::Uuid;

use crate::config::Config;
use crate::domain::models::{
    HubError, MessageKind, NewClaim, NewMessage, NewTask, PatchTask, Role, TaskStatus,
};
use crate::store::HubStore;
use crate::telegram::client::{TgCallbackQuery, TgMessage, TgUpdate, TgUser};
use crate::telegram::format;

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum TopicKind {
    Ideas,
    Crear,
    General,
    Logs,
}

impl TopicKind {
    pub fn from_name(name: &str) -> Option<Self> {
        let norm = name.trim().to_ascii_lowercase();
        match norm.as_str() {
            "pensar ideas" | "ideas" => Some(Self::Ideas),
            "crear" => Some(Self::Crear),
            "general" => Some(Self::General),
            "logs" => Some(Self::Logs),
            _ => None,
        }
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct AlertLink {
    pub task_id: Option<Uuid>,
    pub message_seq: Option<i64>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum PendingAction {
    NewTask,
    NewIdea,
    NewNote,
    NewLock,
    EditTaskTitle(Uuid),
    EditIdeaBody(i64),
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct PendingInput {
    pub panel_message_id: i64,
    pub action: PendingAction,
}

#[derive(Debug, Default)]
pub struct BotState {
    pub topic_map: HashMap<i64, TopicKind>,
    pub alert_links: HashMap<i64, AlertLink>,
    pub pending: HashMap<i64, PendingInput>,
}

impl BotState {
    pub fn new() -> Self {
        Self::default()
    }

    pub fn from_env() -> Self {
        let mut state = Self::new();
        let overrides = [
            ("TELEGRAM_TOPIC_IDEAS", TopicKind::Ideas),
            ("TELEGRAM_TOPIC_CREAR", TopicKind::Crear),
            ("TELEGRAM_TOPIC_GENERAL", TopicKind::General),
            ("TELEGRAM_TOPIC_LOGS", TopicKind::Logs),
        ];
        for (key, kind) in overrides {
            if let Ok(raw) = env::var(key) {
                if let Ok(tid) = raw.trim().parse::<i64>() {
                    state.topic_map.insert(tid, kind);
                }
            }
        }
        state
    }

    pub fn resolve_topic(&self, thread_id: Option<i64>) -> Option<TopicKind> {
        if let Some(tid) = thread_id {
            if let Some(kind) = self.topic_map.get(&tid) {
                return Some(*kind);
            }
            if tid == 1 {
                return Some(TopicKind::General);
            }
            None
        } else {
            Some(TopicKind::General)
        }
    }

    pub fn topic_id_for(&self, kind: TopicKind) -> Option<i64> {
        self.topic_map
            .iter()
            .find_map(|(&tid, &k)| if k == kind { Some(tid) } else { None })
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum BotAction {
    SendMessage {
        thread_id: Option<i64>,
        text: String,
        reply_markup: Option<Value>,
        reply_to_message_id: Option<i64>,
        track_alert_task_id: Option<Uuid>,
    },
    EditMessageText {
        message_id: i64,
        text: String,
        reply_markup: Option<Value>,
    },
    AnswerCallbackQuery {
        callback_query_id: String,
        text: Option<String>,
    },
}

pub async fn handle_update(
    store: &dyn HubStore,
    state: &mut BotState,
    update: &TgUpdate,
    config: &Config,
) -> Result<Vec<BotAction>, HubError> {
    handle_update_at(store, state, update, config, Utc::now()).await
}

pub async fn handle_update_at(
    store: &dyn HubStore,
    state: &mut BotState,
    update: &TgUpdate,
    config: &Config,
    now: DateTime<Utc>,
) -> Result<Vec<BotAction>, HubError> {
    if let Some(ref msg) = update.message {
        if !is_authorized(msg.chat.id, msg.from.as_ref(), config) {
            return Ok(Vec::new());
        }
        if now.timestamp() - msg.date > 180 {
            return Ok(Vec::new());
        }
        return handle_message(store, state, msg, config).await;
    }

    if let Some(ref cb) = update.callback_query {
        let Some(ref msg) = cb.message else {
            return Ok(Vec::new());
        };
        if !is_authorized(msg.chat.id, Some(&cb.from), config) {
            return Ok(Vec::new());
        }
        return match handle_callback(store, state, cb, msg, config).await {
            Err(HubError::NotFound(_)) => Ok(vec![ack(&cb.id, Some("El elemento ya no existe."))]),
            Err(HubError::Conflict(_) | HubError::Forbidden(_)) => Ok(vec![ack(
                &cb.id,
                Some("Conflicto de tarea o reserva. Actualiza el panel."),
            )]),
            result => result,
        };
    }

    Ok(Vec::new())
}

fn is_authorized(chat_id: i64, user: Option<&TgUser>, config: &Config) -> bool {
    let Some(ref allowed_chat) = config.telegram_chat_id else {
        return false;
    };
    if chat_id.to_string() != allowed_chat.trim() {
        return false;
    }

    telegram_actor(user, config).is_some()
}

fn telegram_actor<'a>(user: Option<&TgUser>, config: &'a Config) -> Option<&'a str> {
    let id = user?.id.to_string();
    config
        .telegram_owner_id
        .as_deref()?
        .split(',')
        .find_map(|pair| {
            let (actor, uid) = pair.trim().split_once(':')?;
            (matches!(actor, "aitor" | "aldo") && uid == id).then_some(actor)
        })
}

async fn handle_message(
    store: &dyn HubStore,
    state: &mut BotState,
    msg: &TgMessage,
    config: &Config,
) -> Result<Vec<BotAction>, HubError> {
    discover_topic(state, msg);

    let clean = crate::api::scrub::scrub_secrets(msg.text.as_deref().unwrap_or(""));
    let raw_text = clean.trim();
    if raw_text.is_empty() {
        return Ok(Vec::new());
    }

    if let Some((cmd, args)) = parse_command(raw_text) {
        if let Some(u) = msg.from.as_ref() {
            state.pending.remove(&u.id);
        }
        return handle_command(store, msg, config, cmd, args).await;
    }

    if let Some(u) = msg.from.as_ref() {
        if let Some(pending) = state.pending.remove(&u.id) {
            return handle_pending_input(store, state, msg, config, pending, raw_text).await;
        }
    }

    let topic = state.resolve_topic(msg.message_thread_id);
    let author = telegram_actor(msg.from.as_ref(), config)
        .ok_or_else(|| HubError::forbidden("unknown sender"))?
        .to_owned();
    let project = &config.default_project;

    match topic {
        Some(TopicKind::Ideas) => {
            let saved = store
                .post_message(
                    project,
                    NewMessage {
                        task_id: None,
                        author,
                        client_ai: "telegram".to_string(),
                        kind: MessageKind::Idea,
                        body: raw_text.to_string(),
                        mentions: extract_mentions(raw_text),
                    },
                )
                .await?;

            let text = format::format_idea_message(saved.seq, &saved.author, &saved.body, &[]);
            Ok(vec![BotAction::SendMessage {
                thread_id: msg.message_thread_id,
                text,
                reply_markup: Some(format::idea_keyboard(saved.seq)),
                reply_to_message_id: Some(msg.message_id),
                track_alert_task_id: None,
            }])
        }
        Some(TopicKind::Crear) => {
            let branch = format!("{}-{}", format::suggested_branch(raw_text), msg.message_id);
            let task = store
                .create_task(
                    project,
                    NewTask {
                        parent_id: None,
                        title: raw_text.to_string(),
                        status: Some(TaskStatus::Todo),
                        owner: None,
                        branch: Some(branch),
                        pr_url: None,
                        tg_topic_id: msg.message_thread_id,
                    },
                )
                .await?;

            Ok(vec![BotAction::SendMessage {
                thread_id: msg.message_thread_id,
                text: format::format_task_created(&task),
                reply_markup: Some(format::task_keyboard(task.id)),
                reply_to_message_id: Some(msg.message_id),
                track_alert_task_id: None,
            }])
        }
        Some(TopicKind::General) => {
            if let Some(ref replied) = msg.reply_to_message {
                // Ignore Telegram's automatic reply_to_message pointing to forum_topic_created.
                if replied.forum_topic_created.is_some() {
                    return Ok(Vec::new());
                }
                let linked_task_id = state
                    .alert_links
                    .get(&replied.message_id)
                    .and_then(|link| link.task_id);
                let saved = store
                    .post_message(
                        project,
                        NewMessage {
                            task_id: linked_task_id,
                            author,
                            client_ai: "telegram".to_string(),
                            kind: MessageKind::Note,
                            body: raw_text.to_string(),
                            mentions: extract_mentions(raw_text),
                        },
                    )
                    .await?;
                return Ok(vec![BotAction::SendMessage {
                    thread_id: msg.message_thread_id,
                    text: format!("💬 Respuesta guardada en el board (#{}).", saved.seq),
                    reply_markup: None,
                    reply_to_message_id: Some(msg.message_id),
                    track_alert_task_id: None,
                }]);
            }
            Ok(Vec::new())
        }
        Some(TopicKind::Logs) | None => Ok(Vec::new()),
    }
}

async fn handle_command(
    store: &dyn HubStore,
    msg: &TgMessage,
    config: &Config,
    cmd: &str,
    args: &str,
) -> Result<Vec<BotAction>, HubError> {
    let project = &config.default_project;
    let reply_text_action = |text: String, markup: Option<Value>| BotAction::SendMessage {
        thread_id: msg.message_thread_id,
        text,
        reply_markup: markup,
        reply_to_message_id: Some(msg.message_id),
        track_alert_task_id: None,
    };

    match cmd {
        "/panel" => Ok(vec![reply_text_action(
            format::format_panel_overview(),
            Some(format::panel_keyboard()),
        )]),
        "/ahora" => {
            let tasks = store.list_tasks(project, None).await?;
            let claims = store.list_claims(project).await?;
            let messages = store.list_messages(project, None, 50).await?;
            Ok(vec![reply_text_action(
                format::format_ahora(&tasks, &claims, &messages),
                None,
            )])
        }
        "/nota" => {
            let body = args.trim();
            if body.is_empty() {
                return Ok(vec![reply_text_action(
                    "Uso: /nota <texto>".to_string(),
                    None,
                )]);
            }
            let saved = store
                .post_message(
                    project,
                    NewMessage {
                        task_id: None,
                        author: telegram_actor(msg.from.as_ref(), config)
                            .ok_or_else(|| HubError::forbidden("unknown sender"))?
                            .to_owned(),
                        client_ai: "telegram".to_string(),
                        kind: MessageKind::Note,
                        body: body.to_string(),
                        mentions: extract_mentions(body),
                    },
                )
                .await?;
            Ok(vec![reply_text_action(
                format!("💬 Nota guardada en el board (#{}).", saved.seq),
                None,
            )])
        }
        "/handoff" => {
            let task_id = if args.is_empty() {
                None
            } else {
                let tasks = store.list_tasks(project, None).await?;
                let prefix = args.to_ascii_lowercase();
                let mut matches = tasks
                    .iter()
                    .filter(|t| t.id.to_string().starts_with(&prefix));
                match (matches.next(), matches.next()) {
                    (Some(t), None) if prefix.len() >= 8 => Some(t.id),
                    _ => {
                        return Ok(vec![reply_text_action(
                            "Indica el ID de tarea completo o sus primeros 8 caracteres.".into(),
                            None,
                        )])
                    }
                }
            };
            let handoff = store.find_handoff(project, task_id).await?;
            Ok(vec![reply_text_action(
                format::format_handoff(handoff.as_ref()),
                None,
            )])
        }
        _ => Ok(Vec::new()),
    }
}

async fn handle_callback(
    store: &dyn HubStore,
    state: &mut BotState,
    cb: &TgCallbackQuery,
    msg: &TgMessage,
    config: &Config,
) -> Result<Vec<BotAction>, HubError> {
    let data = cb.data.as_deref().unwrap_or("");
    let parts: Vec<&str> = data.split(':').collect();
    let project = &config.default_project;

    match parts.as_slice() {
        ["vote", seq_str, voter] | ["vote", seq_str, voter, _] => {
            let Ok(seq) = seq_str.parse::<i64>() else {
                return Ok(vec![ack(&cb.id, Some("ID de idea inválido"))]);
            };
            let value = match parts.get(3).copied() {
                None | Some("1") => 1,
                Some("-1") => -1,
                Some(_) => return Ok(vec![ack(&cb.id, Some("Voto inválido"))]),
            };
            if telegram_actor(Some(&cb.from), config) != Some(*voter) {
                return Ok(vec![ack(&cb.id, Some("Usa el botón de tu cuenta."))]);
            }
            let (author, body) = resolve_idea_text(store, project, seq).await?;
            let votes = store.toggle_idea_vote(seq, voter, value).await?;
            let text = format::format_idea_message(seq, &author, &body, &votes);
            Ok(vec![
                BotAction::EditMessageText {
                    message_id: msg.message_id,
                    text,
                    reply_markup: Some(format::idea_keyboard(seq)),
                },
                ack(&cb.id, Some("Voto actualizado")),
            ])
        }
        ["idea", "promote", seq_str] => {
            let Ok(seq) = seq_str.parse::<i64>() else {
                return Ok(vec![ack(&cb.id, Some("ID de idea inválido"))]);
            };
            let (_author, body) = resolve_idea_text(store, project, seq).await?;
            let crear_thread = state
                .topic_id_for(TopicKind::Crear)
                .or(msg.message_thread_id);
            let branch = format::suggested_branch(&body);
            let task = store
                .create_task(
                    project,
                    NewTask {
                        parent_id: None,
                        title: body,
                        status: Some(TaskStatus::Todo),
                        owner: None,
                        branch: Some(branch),
                        pr_url: None,
                        tg_topic_id: crear_thread,
                    },
                )
                .await?;
            Ok(vec![
                BotAction::SendMessage {
                    thread_id: crear_thread,
                    text: format::format_task_created(&task),
                    reply_markup: Some(format::task_keyboard(task.id)),
                    reply_to_message_id: None,
                    track_alert_task_id: None,
                },
                ack(&cb.id, Some("🚀 Idea pasada a Crear")),
            ])
        }
        ["task", "assign", id_str, owner] => {
            let Ok(task_id) = Uuid::parse_str(id_str) else {
                return Ok(vec![ack(&cb.id, Some("ID de tarea inválido"))]);
            };
            let task = store
                .patch_task(
                    task_id,
                    PatchTask {
                        owner: Some(Some((*owner).to_string())),
                        ..Default::default()
                    },
                )
                .await?;
            Ok(vec![
                BotAction::EditMessageText {
                    message_id: msg.message_id,
                    text: format::format_task_updated(&task, None),
                    reply_markup: Some(format::task_keyboard(task.id)),
                },
                ack(&cb.id, Some(&format!("Asignada a {owner}"))),
            ])
        }
        ["task", "status", id_str, status_str] => {
            let Ok(task_id) = Uuid::parse_str(id_str) else {
                return Ok(vec![ack(&cb.id, Some("ID de tarea inválido"))]);
            };
            let Ok(status) = TaskStatus::from_db(status_str) else {
                return Ok(vec![ack(&cb.id, Some("Estado inválido"))]);
            };
            let task = store
                .patch_task(
                    task_id,
                    PatchTask {
                        status: Some(status),
                        ..Default::default()
                    },
                )
                .await?;
            Ok(vec![
                BotAction::EditMessageText {
                    message_id: msg.message_id,
                    text: format::format_task_updated(&task, None),
                    reply_markup: Some(format::task_keyboard(task.id)),
                },
                ack(&cb.id, Some("Estado actualizado")),
            ])
        }
        ["task", "cancel", id_str] => {
            let Ok(task_id) = Uuid::parse_str(id_str) else {
                return Ok(vec![ack(&cb.id, Some("ID de tarea inválido"))]);
            };
            let task = store
                .patch_task(
                    task_id,
                    PatchTask {
                        status: Some(TaskStatus::Done),
                        ..Default::default()
                    },
                )
                .await?;
            let _ = store
                .post_message(
                    project,
                    NewMessage {
                        task_id: Some(task.id),
                        author: telegram_actor(Some(&cb.from), config)
                            .ok_or_else(|| HubError::forbidden("unknown sender"))?
                            .to_owned(),
                        client_ai: "telegram".to_string(),
                        kind: MessageKind::Note,
                        body: format!("Tarea cancelada desde Telegram: {}", task.title),
                        mentions: Vec::new(),
                    },
                )
                .await?;
            Ok(vec![
                BotAction::EditMessageText {
                    message_id: msg.message_id,
                    text: format::format_task_updated(&task, Some("❌ Cancelada")),
                    reply_markup: None,
                },
                ack(&cb.id, Some("❌ Tarea cancelada")),
            ])
        }
        ["panel", view] => {
            state.pending.remove(&cb.from.id);
            handle_panel_view(store, state, cb, msg, config, view).await
        }
        ["pt", "view", id_str] => {
            let Ok(task_id) = Uuid::parse_str(id_str) else {
                return Ok(vec![ack(&cb.id, Some("ID inválido"))]);
            };
            let task = store.get_task(task_id).await?;
            Ok(vec![
                BotAction::EditMessageText {
                    message_id: msg.message_id,
                    text: format::format_task_updated(&task, None),
                    reply_markup: Some(format::panel_task_detail_keyboard(task.id)),
                },
                ack(&cb.id, None),
            ])
        }
        ["pt", "assign", id_str, owner] => {
            let Ok(task_id) = Uuid::parse_str(id_str) else {
                return Ok(vec![ack(&cb.id, Some("ID inválido"))]);
            };
            let task = store
                .patch_task(
                    task_id,
                    PatchTask {
                        owner: Some(Some((*owner).to_string())),
                        ..Default::default()
                    },
                )
                .await?;
            Ok(vec![
                BotAction::EditMessageText {
                    message_id: msg.message_id,
                    text: format::format_task_updated(&task, None),
                    reply_markup: Some(format::panel_task_detail_keyboard(task.id)),
                },
                ack(&cb.id, Some(&format!("Asignada a {owner}"))),
            ])
        }
        ["pt", "st", id_str, status_str] => {
            let Ok(task_id) = Uuid::parse_str(id_str) else {
                return Ok(vec![ack(&cb.id, Some("ID inválido"))]);
            };
            let Ok(status) = TaskStatus::from_db(status_str) else {
                return Ok(vec![ack(&cb.id, Some("Estado inválido"))]);
            };
            let task = store
                .patch_task(
                    task_id,
                    PatchTask {
                        status: Some(status),
                        ..Default::default()
                    },
                )
                .await?;
            Ok(vec![
                BotAction::EditMessageText {
                    message_id: msg.message_id,
                    text: format::format_task_updated(&task, None),
                    reply_markup: Some(format::panel_task_detail_keyboard(task.id)),
                },
                ack(&cb.id, Some("Estado actualizado")),
            ])
        }
        ["pt", "edit", id_str] => {
            let Ok(task_id) = Uuid::parse_str(id_str) else {
                return Ok(vec![ack(&cb.id, Some("ID inválido"))]);
            };
            state.pending.insert(
                cb.from.id,
                PendingInput {
                    panel_message_id: msg.message_id,
                    action: PendingAction::EditTaskTitle(task_id),
                },
            );
            Ok(vec![
                BotAction::EditMessageText {
                    message_id: msg.message_id,
                    text: "✏️ Escribe el nuevo título de la tarea en tu siguiente mensaje:"
                        .to_string(),
                    reply_markup: Some(format::panel_cancel_keyboard(&format!(
                        "pt:view:{task_id}"
                    ))),
                },
                ack(&cb.id, Some("Escribe el nuevo título")),
            ])
        }
        ["pt", "del", id_str] => {
            let Ok(task_id) = Uuid::parse_str(id_str) else {
                return Ok(vec![ack(&cb.id, Some("ID inválido"))]);
            };
            store.delete_task(task_id).await?;
            let tasks = store.list_tasks(project, None).await?;
            Ok(vec![
                BotAction::EditMessageText {
                    message_id: msg.message_id,
                    text: format::format_panel_tasks(&tasks),
                    reply_markup: Some(format::panel_tasks_keyboard(&tasks)),
                },
                ack(&cb.id, Some("🗑 Tarea eliminada")),
            ])
        }
        ["pi", "view", seq_str] => {
            let Ok(seq) = seq_str.parse::<i64>() else {
                return Ok(vec![ack(&cb.id, Some("ID inválido"))]);
            };
            let votes = store.list_idea_votes(seq).await?;
            let (author, body) = resolve_idea_text(store, project, seq).await?;
            Ok(vec![
                BotAction::EditMessageText {
                    message_id: msg.message_id,
                    text: format::format_idea_message(seq, &author, &body, &votes),
                    reply_markup: Some(format::panel_idea_detail_keyboard(seq)),
                },
                ack(&cb.id, None),
            ])
        }
        ["pi", "vote", seq_str, voter] | ["pi", "vote", seq_str, voter, _] => {
            let Ok(seq) = seq_str.parse::<i64>() else {
                return Ok(vec![ack(&cb.id, Some("ID inválido"))]);
            };
            let value = match parts.get(4).copied() {
                None | Some("1") => 1,
                Some("-1") => -1,
                Some(_) => return Ok(vec![ack(&cb.id, Some("Voto inválido"))]),
            };
            if telegram_actor(Some(&cb.from), config) != Some(*voter) {
                return Ok(vec![ack(&cb.id, Some("Usa el botón de tu cuenta."))]);
            }
            let (author, body) = resolve_idea_text(store, project, seq).await?;
            let votes = store.toggle_idea_vote(seq, voter, value).await?;
            Ok(vec![
                BotAction::EditMessageText {
                    message_id: msg.message_id,
                    text: format::format_idea_message(seq, &author, &body, &votes),
                    reply_markup: Some(format::panel_idea_detail_keyboard(seq)),
                },
                ack(&cb.id, Some("Voto actualizado")),
            ])
        }
        ["pi", "edit", seq_str] => {
            let Ok(seq) = seq_str.parse::<i64>() else {
                return Ok(vec![ack(&cb.id, Some("ID inválido"))]);
            };
            state.pending.insert(
                cb.from.id,
                PendingInput {
                    panel_message_id: msg.message_id,
                    action: PendingAction::EditIdeaBody(seq),
                },
            );
            Ok(vec![
                BotAction::EditMessageText {
                    message_id: msg.message_id,
                    text: format!(
                        "✏️ Escribe el nuevo texto para la Idea #{seq} en tu siguiente mensaje:"
                    ),
                    reply_markup: Some(format::panel_cancel_keyboard(&format!("pi:view:{seq}"))),
                },
                ack(&cb.id, Some("Escribe el nuevo texto")),
            ])
        }
        ["pi", "prom", seq_str] => {
            let Ok(seq) = seq_str.parse::<i64>() else {
                return Ok(vec![ack(&cb.id, Some("ID inválido"))]);
            };
            let (_author, body) = resolve_idea_text(store, project, seq).await?;
            let crear_thread = state.topic_id_for(TopicKind::Crear);
            let branch = format::suggested_branch(&body);
            let task = store
                .create_task(
                    project,
                    NewTask {
                        parent_id: None,
                        title: body,
                        status: Some(TaskStatus::Todo),
                        owner: None,
                        branch: Some(branch),
                        pr_url: None,
                        tg_topic_id: crear_thread,
                    },
                )
                .await?;
            Ok(vec![
                BotAction::EditMessageText {
                    message_id: msg.message_id,
                    text: format::format_task_created(&task),
                    reply_markup: Some(format::panel_task_detail_keyboard(task.id)),
                },
                ack(&cb.id, Some("🚀 Idea convertida en tarea")),
            ])
        }
        ["pi", "del", seq_str] => {
            let Ok(seq) = seq_str.parse::<i64>() else {
                return Ok(vec![ack(&cb.id, Some("ID inválido"))]);
            };
            store.delete_message(seq).await?;
            let msgs = store.list_messages(project, None, 50).await?;
            Ok(vec![
                BotAction::EditMessageText {
                    message_id: msg.message_id,
                    text: format::format_panel_ideas(&msgs),
                    reply_markup: Some(format::panel_ideas_keyboard(&msgs)),
                },
                ack(&cb.id, Some("🗑 Idea eliminada")),
            ])
        }
        ["pl", "rel", id_str] => {
            let Ok(claim_id) = Uuid::parse_str(id_str) else {
                return Ok(vec![ack(&cb.id, Some("ID inválido"))]);
            };
            let actor = telegram_actor(Some(&cb.from), config)
                .ok_or_else(|| HubError::forbidden("unknown sender"))?
                .to_owned();
            let _ = store
                .release_claim(claim_id, &actor, Role::Admin, None)
                .await?;
            let claims = store.list_claims(project).await?;
            Ok(vec![
                BotAction::EditMessageText {
                    message_id: msg.message_id,
                    text: format::format_panel_locks(&claims),
                    reply_markup: Some(format::panel_locks_keyboard(&claims)),
                },
                ack(&cb.id, Some("🔓 Lock liberado")),
            ])
        }
        _ => Ok(vec![ack(&cb.id, None)]),
    }
}

async fn handle_panel_view(
    store: &dyn HubStore,
    state: &mut BotState,
    cb: &TgCallbackQuery,
    msg: &TgMessage,
    config: &Config,
    view: &str,
) -> Result<Vec<BotAction>, HubError> {
    let project = &config.default_project;
    let (text, markup) = match view {
        "tasks" => {
            let tasks = store.list_tasks(project, None).await?;
            (
                format::format_panel_tasks(&tasks),
                format::panel_tasks_keyboard(&tasks),
            )
        }
        "ideas" => {
            let msgs = store.list_messages(project, None, 50).await?;
            (
                format::format_panel_ideas(&msgs),
                format::panel_ideas_keyboard(&msgs),
            )
        }
        "board" => {
            let msgs = store.list_messages(project, None, 15).await?;
            (
                format::format_panel_board(&msgs),
                format::panel_board_keyboard(),
            )
        }
        "locks" => {
            let claims = store.list_claims(project).await?;
            (
                format::format_panel_locks(&claims),
                format::panel_locks_keyboard(&claims),
            )
        }
        "handoff" => {
            let handoff = store.latest_handoff(project).await?;
            (
                format::format_panel_handoff(handoff.as_ref()),
                format::panel_handoff_keyboard(),
            )
        }
        "new_task" => {
            state.pending.insert(
                cb.from.id,
                PendingInput {
                    panel_message_id: msg.message_id,
                    action: PendingAction::NewTask,
                },
            );
            (
                format::format_panel_new_task_hint(),
                format::panel_cancel_keyboard("panel:tasks"),
            )
        }
        "new_idea" => {
            state.pending.insert(
                cb.from.id,
                PendingInput {
                    panel_message_id: msg.message_id,
                    action: PendingAction::NewIdea,
                },
            );
            (
                "💡 Nueva idea\nEscribe el texto de la idea en tu siguiente mensaje:".to_string(),
                format::panel_cancel_keyboard("panel:ideas"),
            )
        }
        "new_note" => {
            state.pending.insert(
                cb.from.id,
                PendingInput {
                    panel_message_id: msg.message_id,
                    action: PendingAction::NewNote,
                },
            );
            (
                "💬 Nueva nota\nEscribe el mensaje para el Swarm Board:".to_string(),
                format::panel_cancel_keyboard("panel:board"),
            )
        }
        "new_lock" => {
            state.pending.insert(
                cb.from.id,
                PendingInput {
                    panel_message_id: msg.message_id,
                    action: PendingAction::NewLock,
                },
            );
            (
                "🔒 Nuevo lock\nEscribe la ruta a bloquear (ej. CHANGELOG.md o src/games/lumen/):"
                    .to_string(),
                format::panel_cancel_keyboard("panel:locks"),
            )
        }
        _ => (format::format_panel_overview(), format::panel_keyboard()),
    };
    Ok(vec![
        BotAction::EditMessageText {
            message_id: msg.message_id,
            text,
            reply_markup: Some(markup),
        },
        ack(&cb.id, None),
    ])
}

async fn handle_pending_input(
    store: &dyn HubStore,
    state: &mut BotState,
    msg: &TgMessage,
    config: &Config,
    pending: PendingInput,
    text: &str,
) -> Result<Vec<BotAction>, HubError> {
    let project = &config.default_project;
    let author = telegram_actor(msg.from.as_ref(), config)
        .ok_or_else(|| HubError::forbidden("unknown sender"))?
        .to_owned();
    let (panel_text, panel_markup, confirm) = match pending.action {
        PendingAction::NewTask => {
            let task = store
                .create_task(
                    project,
                    NewTask {
                        parent_id: None,
                        title: text.to_string(),
                        status: Some(TaskStatus::Todo),
                        owner: None,
                        branch: Some(format::suggested_branch(text)),
                        pr_url: None,
                        tg_topic_id: state.topic_id_for(TopicKind::Crear),
                    },
                )
                .await?;
            (
                format::format_task_created(&task),
                format::panel_task_detail_keyboard(task.id),
                "✅ Tarea añadida",
            )
        }
        PendingAction::NewIdea => {
            let saved = store
                .post_message(
                    project,
                    NewMessage {
                        task_id: None,
                        author,
                        client_ai: "telegram".to_string(),
                        kind: MessageKind::Idea,
                        body: text.to_string(),
                        mentions: extract_mentions(text),
                    },
                )
                .await?;
            (
                format::format_idea_message(saved.seq, &saved.author, &saved.body, &[]),
                format::panel_idea_detail_keyboard(saved.seq),
                "💡 Idea añadida",
            )
        }
        PendingAction::NewNote => {
            let _ = store
                .post_message(
                    project,
                    NewMessage {
                        task_id: None,
                        author,
                        client_ai: "telegram".to_string(),
                        kind: MessageKind::Note,
                        body: text.to_string(),
                        mentions: extract_mentions(text),
                    },
                )
                .await?;
            let msgs = store.list_messages(project, None, 15).await?;
            (
                format::format_panel_board(&msgs),
                format::panel_board_keyboard(),
                "💬 Nota publicada",
            )
        }
        PendingAction::NewLock => {
            let claim = store
                .acquire_claim(
                    project,
                    NewClaim {
                        session_id: None,
                        renew_id: None,
                        path_pattern: text.to_string(),
                        owner: author,
                        task_id: None,
                        reason: "telegram-panel".to_string(),
                        ttl_secs: config.claim_default_ttl_secs as i64,
                    },
                )
                .await;
            match claim {
                Ok(_) => {
                    let claims = store.list_claims(project).await?;
                    (
                        format::format_panel_locks(&claims),
                        format::panel_locks_keyboard(&claims),
                        "🔒 Lock adquirido",
                    )
                }
                Err(err) => {
                    let claims = store.list_claims(project).await?;
                    (
                        format!(
                            "⚠️ No se pudo bloquear: {err}\n\n{}",
                            format::format_panel_locks(&claims)
                        ),
                        format::panel_locks_keyboard(&claims),
                        "⚠️ Lock no creado",
                    )
                }
            }
        }
        PendingAction::EditTaskTitle(task_id) => {
            let task = store
                .patch_task(
                    task_id,
                    PatchTask {
                        title: Some(text.to_string()),
                        ..Default::default()
                    },
                )
                .await?;
            (
                format::format_task_updated(&task, Some("✏️ Título actualizado")),
                format::panel_task_detail_keyboard(task.id),
                "✏️ Título actualizado",
            )
        }
        PendingAction::EditIdeaBody(seq) => {
            let updated = store.update_message_body(seq, text).await?;
            let votes = store.list_idea_votes(seq).await?;
            (
                format::format_idea_message(seq, &updated.author, &updated.body, &votes),
                format::panel_idea_detail_keyboard(seq),
                "✏️ Idea actualizada",
            )
        }
    };
    Ok(vec![
        BotAction::EditMessageText {
            message_id: pending.panel_message_id,
            text: panel_text,
            reply_markup: Some(panel_markup),
        },
        BotAction::SendMessage {
            thread_id: msg.message_thread_id,
            text: confirm.to_string(),
            reply_markup: None,
            reply_to_message_id: Some(msg.message_id),
            track_alert_task_id: None,
        },
    ])
}

async fn resolve_idea_text(
    store: &dyn HubStore,
    project: &str,
    seq: i64,
) -> Result<(String, String), HubError> {
    let row = store
        .list_messages(project, Some(seq.saturating_sub(1)), 1)
        .await?
        .into_iter()
        .find(|m| m.seq == seq && m.kind == MessageKind::Idea)
        .ok_or_else(|| HubError::not_found("idea not found"))?;
    Ok((row.author, row.body))
}

fn ack(callback_query_id: &str, text: Option<&str>) -> BotAction {
    BotAction::AnswerCallbackQuery {
        callback_query_id: callback_query_id.to_string(),
        text: text.map(ToString::to_string),
    }
}

fn discover_topic(state: &mut BotState, msg: &TgMessage) {
    let Some(tid) = msg.message_thread_id else {
        return;
    };
    let topic_name = msg
        .forum_topic_created
        .as_ref()
        .map(|f| f.name.as_str())
        .or_else(|| {
            msg.reply_to_message
                .as_ref()
                .and_then(|r| r.forum_topic_created.as_ref())
                .map(|f| f.name.as_str())
        });

    if let Some(name) = topic_name {
        if let Some(kind) = TopicKind::from_name(name) {
            state.topic_map.insert(tid, kind);
        }
    }
}

fn parse_command(text: &str) -> Option<(&str, &str)> {
    if !text.starts_with('/') {
        return None;
    }
    let mut split = text.splitn(2, char::is_whitespace);
    let raw_cmd = split.next()?;
    let cmd = raw_cmd.split('@').next().unwrap_or(raw_cmd);
    let args = split.next().unwrap_or("").trim();
    match cmd {
        "/panel" | "/ahora" | "/nota" | "/handoff" => Some((cmd, args)),
        _ => None,
    }
}

fn extract_mentions(text: &str) -> Vec<String> {
    text.split_whitespace()
        .filter_map(|tok| tok.strip_prefix('@'))
        .map(|m| {
            m.trim_end_matches(|c: char| !c.is_ascii_alphanumeric() && c != '_' && c != '-')
                .to_ascii_lowercase()
        })
        .filter(|m| !m.is_empty())
        .collect()
}
