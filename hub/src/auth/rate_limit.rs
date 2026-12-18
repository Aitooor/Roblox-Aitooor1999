use std::collections::{HashMap, VecDeque};
use std::sync::Mutex;
use std::time::{Duration, Instant};

use crate::domain::models::HubError;

pub struct RateLimiter {
    limit_per_min: u32,
    windows: Mutex<HashMap<String, VecDeque<Instant>>>,
}

impl RateLimiter {
    pub fn new(limit_per_min: u32) -> Self {
        Self {
            limit_per_min,
            windows: Mutex::new(HashMap::new()),
        }
    }

    /// Check and record a request for `key` within the trailing 60-second window.
    pub fn check(&self, key: &str) -> Result<(), HubError> {
        if self.limit_per_min == 0 {
            return Err(HubError::rate_limited("rate limit is 0"));
        }

        let now = Instant::now();
        let cutoff = now.checked_sub(Duration::from_secs(60)).unwrap_or(now);

        let mut map = self
            .windows
            .lock()
            .map_err(|_| HubError::internal("rate limiter lock poisoned"))?;
        let queue = map.entry(key.to_string()).or_default();

        while let Some(&front) = queue.front() {
            if front <= cutoff {
                queue.pop_front();
            } else {
                break;
            }
        }

        if queue.len() >= self.limit_per_min as usize {
            return Err(HubError::rate_limited("rate limit exceeded"));
        }

        queue.push_back(now);
        Ok(())
    }
}
