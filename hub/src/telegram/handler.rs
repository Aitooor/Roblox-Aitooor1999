use std::collections::HashMap;
use std::env;

use chrono::{DateTime, Utc};
use serde_json::Value;
use uuid::Uuid;

use crate::config::Config;
use crate::domain::models::{HubError, MessageKind, NewMessage, NewTask, PatchTask, TaskStatus};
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

#[derive(Debug, Default)]
pub struct BotState {
    pub topic_map: HashMap<i64, TopicKind>,
    pub alert_links: HashMap<i64, AlertLink>,
    pub idea_messages: HashMap<i64, (String, String)>,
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
        return handle_callback(store, state, cb, msg, config).await;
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

    if let Some(ref owner_filter) = config.telegram_owner_id {
        let Some(u) = user else {
            return false;
        };
        let uid = u.id.to_string();
        let allowed = owner_filter
            .split(',')
            .map(str::trim)
            .filter(|s| !s.is_empty())
            .any(|id| id == uid);
        if !allowed {
            return false;
        }
    }

    true
}

async fn handle_message(
    store: &dyn HubStore,
    state: &mut BotState,
    msg: &TgMessage,
    config: &Config,
) -> Result<Vec<BotAction>, HubError> {
    discover_topic(state, msg);

    let raw_text = msg.text.as_deref().unwrap_or("").trim();
    if raw_text.is_empty() {
        return Ok(Vec::new());
    }

    if let Some((cmd, args)) = parse_command(raw_text) {
        return handle_command(store, msg, config, cmd, args).await;
    }

    let topic = state.resolve_topic(msg.message_thread_id);
    let author = actor_from_tg(msg.from.as_ref());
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
            state
                .idea_messages
                .insert(saved.seq, (saved.author.clone(), saved.body.clone()));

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
            let branch = format::suggested_branch(raw_text);
            let task = store
                .create_task(
                    project,
                    NewTask {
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
                        author: actor_from_tg(msg.from.as_ref()),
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
            let handoff = store.latest_handoff(project).await?;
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
        ["vote", seq_str, voter] => {
            let Ok(seq) = seq_str.parse::<i64>() else {
                return Ok(vec![ack(&cb.id, Some("ID de idea inválido"))]);
            };
            let votes = store.toggle_idea_vote(seq, voter).await?;
            let (author, body) = resolve_idea_text(store, state, project, seq).await?;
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
            let (_author, body) = resolve_idea_text(store, state, project, seq).await?;
            let crear_thread = state
                .topic_id_for(TopicKind::Crear)
                .or(msg.message_thread_id);
            let branch = format::suggested_branch(&body);
            let task = store
                .create_task(
                    project,
                    NewTask {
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
                        author: actor_from_tg(Some(&cb.from)),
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
            let text = match *view {
                "tasks" => {
                    let tasks = store.list_tasks(project, None).await?;
                    format::format_panel_tasks(&tasks)
                }
                "ideas" => {
                    let msgs = store.list_messages(project, None, 50).await?;
                    format::format_panel_ideas(&msgs)
                }
                "board" => {
                    let msgs = store.list_messages(project, None, 15).await?;
                    format::format_panel_board(&msgs)
                }
                "locks" => {
                    let claims = store.list_claims(project).await?;
                    format::format_panel_locks(&claims)
                }
                "handoff" => {
                    let handoff = store.latest_handoff(project).await?;
                    format::format_panel_handoff(handoff.as_ref())
                }
                "new_task" => format::format_panel_new_task_hint(),
                _ => format::format_panel_overview(),
            };
            Ok(vec![
                BotAction::EditMessageText {
                    message_id: msg.message_id,
                    text,
                    reply_markup: Some(format::panel_keyboard()),
                },
                ack(&cb.id, None),
            ])
        }
        _ => Ok(vec![ack(&cb.id, None)]),
    }
}

async fn resolve_idea_text(
    store: &dyn HubStore,
    state: &mut BotState,
    project: &str,
    seq: i64,
) -> Result<(String, String), HubError> {
    if let Some(cached) = state.idea_messages.get(&seq) {
        return Ok(cached.clone());
    }
    let msgs = store.list_messages(project, None, 100).await?;
    if let Some(found) = msgs.into_iter().find(|m| m.seq == seq) {
        let pair = (found.author, found.body);
        state.idea_messages.insert(seq, pair.clone());
        return Ok(pair);
    }
    Ok(("telegram".to_string(), format!("Idea #{seq}")))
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

fn actor_from_tg(user: Option<&TgUser>) -> String {
    let Some(u) = user else {
        return "telegram".to_string();
    };
    if let Some(ref uname) = u.username {
        if !uname.trim().is_empty() {
            return uname.trim().to_ascii_lowercase();
        }
    }
    let first = u.first_name.trim().to_ascii_lowercase();
    if first.is_empty() {
        "telegram".to_string()
    } else {
        first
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
