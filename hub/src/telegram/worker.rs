use std::collections::HashMap;
use std::sync::Arc;
use std::time::Duration;

use tokio::sync::{broadcast, mpsc};
use tokio::time::Instant;
use tracing::{error, info, warn};

use crate::config::Config;
use crate::domain::models::{MessageKind, TaskStatus};
use crate::events::HubEvent;
use crate::store::HubStore;
use crate::telegram::client::{redact_token, TelegramClient, TgUpdate};
use crate::telegram::format;
use crate::telegram::handler::{self, AlertLink, BotAction, BotState, TopicKind};

const TOPIC_PACE_MS: u64 = 1200;

struct TopicPacer {
    last_sent: HashMap<i64, Instant>,
}

impl TopicPacer {
    fn new() -> Self {
        Self {
            last_sent: HashMap::new(),
        }
    }

    async fn wait_for_topic(&mut self, thread_id: Option<i64>) {
        let key = thread_id.unwrap_or(0);
        let min_gap = Duration::from_millis(TOPIC_PACE_MS);
        if let Some(prev) = self.last_sent.get(&key) {
            let elapsed = prev.elapsed();
            if elapsed < min_gap {
                tokio::time::sleep(min_gap - elapsed).await;
            }
        }
        self.last_sent.insert(key, Instant::now());
    }
}

pub async fn run(
    store: Arc<dyn HubStore>,
    events: broadcast::Sender<HubEvent>,
    config: Arc<Config>,
) {
    let (Some(token), Some(chat_id)) = (
        config.telegram_bot_token.as_deref(),
        config.telegram_chat_id.as_deref(),
    ) else {
        warn!("telegram worker disabled: missing TELEGRAM_BOT_TOKEN or TELEGRAM_CHAT_ID");
        return;
    };

    let client = TelegramClient::new(token);
    let chat_id = chat_id.to_string();
    let mut state = BotState::from_env();
    let mut pacer = TopicPacer::new();
    let mut event_rx = events.subscribe();

    let (update_tx, mut update_rx) = mpsc::channel::<TgUpdate>(64);
    let poll_client = client.clone();
    tokio::spawn(async move {
        let mut offset: Option<i64> = None;
        loop {
            match poll_client.get_updates(offset, 25).await {
                Ok(updates) => {
                    for upd in updates {
                        let next_off = upd.update_id + 1;
                        offset = Some(offset.map_or(next_off, |cur| cur.max(next_off)));
                        if update_tx.send(upd).await.is_err() {
                            return;
                        }
                    }
                }
                Err(err) => {
                    warn!(error = %err, "telegram getUpdates failed");
                    tokio::time::sleep(Duration::from_secs(3)).await;
                }
            }
        }
    });

    info!(chat_id = %chat_id, "telegram worker started");
    if let Some(logs_tid) = state.topic_id_for(TopicKind::Logs) {
        let start_msg = format!(
            "🟢 swarm-hub online ({} · project: {})",
            config.hub_public_url, config.default_project
        );
        send_log(&client, &chat_id, logs_tid, &mut pacer, &start_msg, token).await;
    }

    loop {
        tokio::select! {
            maybe_update = update_rx.recv() => {
                let Some(update) = maybe_update else {
                    break;
                };
                let summary = summarize_update(&update);
                if let Some(ref msg) = update.message {
                    info!(
                        thread_id = ?msg.message_thread_id,
                        topic = ?msg.forum_topic_created.as_ref().map(|t| t.name.as_str()),
                        "telegram incoming message"
                    );
                }
                match handler::handle_update(store.as_ref(), &mut state, &update, config.as_ref()).await {
                    Ok(actions) => {
                        let count = actions.len();
                        execute_actions(&client, &chat_id, &mut state, &mut pacer, actions).await;
                        if count > 0 {
                            if let Some(logs_tid) = state.topic_id_for(TopicKind::Logs) {
                                let line = format!("🤖 [bot] {summary} ({count} acción(es))");
                                send_log(&client, &chat_id, logs_tid, &mut pacer, &line, token).await;
                            }
                        }
                    }
                    Err(err) => {
                        error!(error = %err, "telegram update handler error");
                        if let Some(logs_tid) = state.topic_id_for(TopicKind::Logs) {
                            let line = format!("⚠️ [bot] error en {summary}: {err}");
                            send_log(&client, &chat_id, logs_tid, &mut pacer, &line, token).await;
                        }
                    }
                }
            }
            event_res = event_rx.recv() => {
                match event_res {
                    Ok(event) => {
                        let actions = map_hub_event(&state, &event);
                        execute_actions(&client, &chat_id, &mut state, &mut pacer, actions).await;
                    }
                    Err(broadcast::error::RecvError::Lagged(skipped)) => {
                        warn!(skipped, "telegram event subscriber lagged");
                    }
                    Err(broadcast::error::RecvError::Closed) => break,
                }
            }
        }
    }
}

async fn send_log(
    client: &TelegramClient,
    chat_id: &str,
    logs_tid: i64,
    pacer: &mut TopicPacer,
    text: &str,
    token: &str,
) {
    let safe = truncate_line(&redact_token(text, token), 300);
    pacer.wait_for_topic(Some(logs_tid)).await;
    if let Err(err) = client
        .send_message(chat_id, Some(logs_tid), &safe, None, None)
        .await
    {
        warn!(error = %err, "telegram log sendMessage failed");
    }
}

fn summarize_update(update: &TgUpdate) -> String {
    if let Some(ref msg) = update.message {
        let who = msg
            .from
            .as_ref()
            .map(|u| u.username.as_deref().unwrap_or(&u.first_name))
            .unwrap_or("unknown");
        let text = msg.text.as_deref().unwrap_or("<no-text>");
        return format!("{who}: {}", truncate_line(text, 80));
    }
    if let Some(ref cb) = update.callback_query {
        let who = cb.from.username.as_deref().unwrap_or(&cb.from.first_name);
        let data = cb.data.as_deref().unwrap_or("<no-data>");
        return format!("{who} cb={}", truncate_line(data, 60));
    }
    format!("update#{}", update.update_id)
}

fn truncate_line(s: &str, max_chars: usize) -> String {
    let single = s.replace(['\r', '\n'], " ");
    if single.chars().count() <= max_chars {
        single
    } else {
        let mut out: String = single.chars().take(max_chars.saturating_sub(1)).collect();
        out.push('…');
        out
    }
}

async fn execute_actions(
    client: &TelegramClient,
    chat_id: &str,
    state: &mut BotState,
    pacer: &mut TopicPacer,
    actions: Vec<BotAction>,
) {
    for action in actions {
        match action {
            BotAction::SendMessage {
                thread_id,
                text,
                reply_markup,
                reply_to_message_id,
                track_alert_task_id,
            } => {
                pacer.wait_for_topic(thread_id).await;
                match client
                    .send_message(
                        chat_id,
                        thread_id,
                        &text,
                        reply_markup.as_ref(),
                        reply_to_message_id,
                    )
                    .await
                {
                    Ok(sent) => {
                        if let Some(task_id) = track_alert_task_id {
                            state.alert_links.insert(
                                sent.message_id,
                                AlertLink {
                                    task_id: Some(task_id),
                                    message_seq: None,
                                },
                            );
                        }
                    }
                    Err(err) => warn!(error = %err, "telegram sendMessage failed"),
                }
            }
            BotAction::EditMessageText {
                message_id,
                text,
                reply_markup,
            } => {
                if let Err(err) = client
                    .edit_message_text(chat_id, message_id, &text, reply_markup.as_ref())
                    .await
                {
                    if !err.contains("message is not modified") {
                        warn!(error = %err, "telegram editMessageText failed");
                    }
                }
            }
            BotAction::AnswerCallbackQuery {
                callback_query_id,
                text,
            } => {
                if let Err(err) = client
                    .answer_callback_query(&callback_query_id, text.as_deref())
                    .await
                {
                    warn!(error = %err, "telegram answerCallbackQuery failed");
                }
            }
        }
    }
}

fn push_log(out: &mut Vec<BotAction>, logs_thread: Option<i64>, text: String) {
    let Some(tid) = logs_thread else {
        return;
    };
    out.push(BotAction::SendMessage {
        thread_id: Some(tid),
        text: truncate_line(&text, 300),
        reply_markup: None,
        reply_to_message_id: None,
        track_alert_task_id: None,
    });
}

pub fn map_hub_event(state: &BotState, event: &HubEvent) -> Vec<BotAction> {
    let general_thread = state.topic_id_for(TopicKind::General);
    let logs_thread = state.topic_id_for(TopicKind::Logs);
    let mut out = Vec::new();

    match event {
        HubEvent::MessagePosted(msg) => {
            if msg.kind == MessageKind::Ci {
                push_log(
                    &mut out,
                    logs_thread,
                    format!("🧪 CI #{}: {}", msg.seq, msg.body),
                );
                return out;
            }

            push_log(
                &mut out,
                logs_thread,
                format!(
                    "📝 [{}] #{} {} ({}): {}",
                    msg.kind.as_str(),
                    msg.seq,
                    msg.author,
                    msg.client_ai,
                    msg.body
                ),
            );

            if msg.client_ai == "telegram" {
                return out;
            }

            let body_lower = msg.body.to_ascii_lowercase();
            let is_alert = matches!(msg.kind, MessageKind::Blocked | MessageKind::Done)
                || body_lower.contains("[blocked]")
                || body_lower.contains("[done]")
                || body_lower.contains("@aitor")
                || body_lower.contains("@aldo")
                || msg
                    .mentions
                    .iter()
                    .any(|m| m.eq_ignore_ascii_case("aitor") || m.eq_ignore_ascii_case("aldo"));

            if is_alert {
                out.push(BotAction::SendMessage {
                    thread_id: general_thread,
                    text: format::format_alert_message(msg),
                    reply_markup: None,
                    reply_to_message_id: None,
                    track_alert_task_id: msg.task_id,
                });
            }
        }
        HubEvent::TaskChanged(task) => {
            push_log(&mut out, logs_thread, format::format_task_event(task));
            if matches!(task.status, TaskStatus::Blocked | TaskStatus::Done) {
                out.push(BotAction::SendMessage {
                    thread_id: general_thread,
                    text: format::format_task_event(task),
                    reply_markup: None,
                    reply_to_message_id: None,
                    track_alert_task_id: Some(task.id),
                });
            }
        }
        HubEvent::ClaimAcquired(claim) => {
            push_log(&mut out, logs_thread, format::format_claim_acquired(claim));
        }
        HubEvent::ClaimReleased { id, actor } => {
            push_log(
                &mut out,
                logs_thread,
                format::format_claim_released(*id, actor),
            );
        }
        HubEvent::HandoffSaved(handoff) => {
            push_log(
                &mut out,
                logs_thread,
                format!(
                    "🧠 [handoff] {} ({}): {}",
                    handoff.author, handoff.client_ai, handoff.summary
                ),
            );
            out.push(BotAction::SendMessage {
                thread_id: general_thread,
                text: format::format_handoff_event(handoff),
                reply_markup: None,
                reply_to_message_id: None,
                track_alert_task_id: handoff.task_id,
            });
        }
        HubEvent::Presence { .. } => {}
    }

    out
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::domain::models::{Claim, Handoff, Message, Task};
    use chrono::Utc;
    use uuid::Uuid;

    fn has_logs_action(actions: &[BotAction], logs_tid: i64) -> bool {
        actions.iter().any(|a| match a {
            BotAction::SendMessage { thread_id, .. } => *thread_id == Some(logs_tid),
            _ => false,
        })
    }

    #[test]
    fn map_hub_event_mirrors_every_variant_to_logs() {
        let mut state = BotState::new();
        state.topic_map.insert(1, TopicKind::General);
        state.topic_map.insert(4, TopicKind::Logs);
        let now = Utc::now();
        let pid = Uuid::new_v4();

        let msg = HubEvent::MessagePosted(Message {
            seq: 1,
            project_id: pid,
            task_id: None,
            author: "aitor".into(),
            client_ai: "claude".into(),
            kind: MessageKind::Note,
            body: "Updated inventory".into(),
            mentions: vec![],
            created_at: now,
        });
        assert!(has_logs_action(&map_hub_event(&state, &msg), 4));

        let task = HubEvent::TaskChanged(Task {
            id: Uuid::new_v4(),
            project_id: pid,
            title: "Build Arena".into(),
            status: TaskStatus::Doing,
            owner: Some("aitor".into()),
            branch: Some("feat/arena".into()),
            pr_url: None,
            tg_topic_id: None,
            created_at: now,
            updated_at: now,
        });
        assert!(has_logs_action(&map_hub_event(&state, &task), 4));

        let claim = HubEvent::ClaimAcquired(Claim {
            id: Uuid::new_v4(),
            project_id: pid,
            path_pattern: "CHANGELOG.md".into(),
            owner: "aldo".into(),
            task_id: None,
            reason: "release".into(),
            expires_at: now,
            created_at: now,
        });
        assert!(has_logs_action(&map_hub_event(&state, &claim), 4));

        let released = HubEvent::ClaimReleased {
            id: Uuid::new_v4(),
            actor: "aldo".into(),
        };
        assert!(has_logs_action(&map_hub_event(&state, &released), 4));

        let handoff = HubEvent::HandoffSaved(Handoff {
            id: Uuid::new_v4(),
            project_id: pid,
            task_id: None,
            author: "aitor".into(),
            client_ai: "antigravity".into(),
            branch: None,
            worktree: None,
            summary: "Done step 1".into(),
            next_steps: "Step 2".into(),
            touched_files: vec![],
            open_risks: String::new(),
            resume_prompt: "Continue".into(),
            created_at: now,
        });
        assert!(has_logs_action(&map_hub_event(&state, &handoff), 4));

        // Never leak Logs/CI messages into General when Logs topic ID is unknown
        let empty_state = BotState::new();
        let ci = HubEvent::MessagePosted(Message {
            seq: 2,
            project_id: pid,
            task_id: None,
            author: "github-ci".into(),
            client_ai: "github".into(),
            kind: MessageKind::Ci,
            body: "workflow ok".into(),
            mentions: vec![],
            created_at: now,
        });
        assert!(map_hub_event(&empty_state, &ci).is_empty());
    }
}
