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
use crate::telegram::client::{TelegramClient, TgUpdate};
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

    loop {
        tokio::select! {
            maybe_update = update_rx.recv() => {
                let Some(update) = maybe_update else {
                    break;
                };
                match handler::handle_update(store.as_ref(), &mut state, &update, config.as_ref()).await {
                    Ok(actions) => {
                        execute_actions(&client, &chat_id, &mut state, &mut pacer, actions).await;
                    }
                    Err(err) => {
                        error!(error = %err, "telegram update handler error");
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
                    warn!(error = %err, "telegram editMessageText failed");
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

fn map_hub_event(state: &BotState, event: &HubEvent) -> Vec<BotAction> {
    let general_thread = state.topic_id_for(TopicKind::General);
    let logs_thread = state.topic_id_for(TopicKind::Logs);

    match event {
        HubEvent::MessagePosted(msg) => {
            if msg.client_ai == "telegram" {
                return Vec::new();
            }

            if msg.kind == MessageKind::Ci {
                return vec![BotAction::SendMessage {
                    thread_id: logs_thread,
                    text: format!("🧪 CI #{}: {}", msg.seq, msg.body),
                    reply_markup: None,
                    reply_to_message_id: None,
                    track_alert_task_id: None,
                }];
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
                vec![BotAction::SendMessage {
                    thread_id: general_thread,
                    text: format::format_alert_message(msg),
                    reply_markup: None,
                    reply_to_message_id: None,
                    track_alert_task_id: msg.task_id,
                }]
            } else {
                Vec::new()
            }
        }
        HubEvent::TaskChanged(task) => {
            let mut out = Vec::new();
            if matches!(task.status, TaskStatus::Blocked | TaskStatus::Done) {
                out.push(BotAction::SendMessage {
                    thread_id: general_thread,
                    text: format::format_task_event(task),
                    reply_markup: None,
                    reply_to_message_id: None,
                    track_alert_task_id: Some(task.id),
                });
            }
            if task.pr_url.is_some() {
                out.push(BotAction::SendMessage {
                    thread_id: logs_thread,
                    text: format::format_task_event(task),
                    reply_markup: None,
                    reply_to_message_id: None,
                    track_alert_task_id: None,
                });
            }
            out
        }
        HubEvent::ClaimAcquired(claim) => vec![BotAction::SendMessage {
            thread_id: logs_thread,
            text: format::format_claim_acquired(claim),
            reply_markup: None,
            reply_to_message_id: None,
            track_alert_task_id: None,
        }],
        HubEvent::ClaimReleased { id, actor } => vec![BotAction::SendMessage {
            thread_id: logs_thread,
            text: format::format_claim_released(*id, actor),
            reply_markup: None,
            reply_to_message_id: None,
            track_alert_task_id: None,
        }],
        HubEvent::HandoffSaved(handoff) => vec![BotAction::SendMessage {
            thread_id: general_thread,
            text: format::format_handoff_event(handoff),
            reply_markup: None,
            reply_to_message_id: None,
            track_alert_task_id: handoff.task_id,
        }],
    }
}
