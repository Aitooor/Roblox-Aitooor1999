use std::sync::Arc;
use tokio::sync::broadcast;

use crate::auth::rate_limit::RateLimiter;
use crate::config::Config;
use crate::events::HubEvent;
use crate::store::HubStore;

/// Shared application state passed to all Axum handlers and extractors.
#[derive(Clone)]
pub struct AppState {
    pub store: Arc<dyn HubStore>,
    pub limiter: Arc<RateLimiter>,
    pub events: broadcast::Sender<HubEvent>,
    pub config: Arc<Config>,
}

impl AppState {
    /// Construct a new [`AppState`] from its constituent services.
    pub fn new(
        store: Arc<dyn HubStore>,
        limiter: Arc<RateLimiter>,
        events: broadcast::Sender<HubEvent>,
        config: Arc<Config>,
    ) -> Self {
        Self {
            store,
            limiter,
            events,
            config,
        }
    }
}
