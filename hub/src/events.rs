use serde::{Deserialize, Serialize};
use tokio::sync::broadcast;
use uuid::Uuid;

use crate::domain::models::{Claim, Handoff, Message, Task};

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(tag = "type", content = "data", rename_all = "snake_case")]
pub enum HubEvent {
    Refresh,
    MessagePosted(Message),
    TaskChanged(Task),
    ClaimAcquired(Claim),
    ClaimReleased {
        id: Uuid,
        actor: String,
    },
    HandoffSaved(Handoff),
    Presence {
        actor: String,
        client_id: String,
        tab: String,
        x: f32,
        y: f32,
        active: bool,
        editing: Option<String>,
    },
}

/// Create a broadcast channel for real-time hub mutation events.
pub fn event_bus(cap: usize) -> broadcast::Sender<HubEvent> {
    let (tx, _rx) = broadcast::channel(cap);
    tx
}
