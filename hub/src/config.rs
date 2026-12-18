use std::env;

#[derive(Debug, Clone)]
pub struct Config {
    pub database_url: Option<String>,
    pub hub_bind: String,
    pub hub_public_url: String,
    pub default_project: String,
    pub rate_limit_per_min: u32,
    pub max_body_bytes: usize,
    pub claim_default_ttl_secs: u64,
    pub github_webhook_secret: Option<String>,
    pub telegram_bot_token: Option<String>,
    pub telegram_chat_id: Option<String>,
    pub telegram_owner_id: Option<String>,
}

impl Config {
    /// Load hub configuration from environment variables with safe defaults.
    pub fn from_env() -> Self {
        Self {
            database_url: non_empty_env("DATABASE_URL"),
            hub_bind: env_or("HUB_BIND", "0.0.0.0:8787"),
            hub_public_url: env_or("HUB_PUBLIC_URL", "https://aldoaitor.casaarias.eu"),
            default_project: env_or("DEFAULT_PROJECT", "roblox"),
            rate_limit_per_min: parse_env("RATE_LIMIT_PER_MIN", 60),
            max_body_bytes: parse_env("MAX_BODY_BYTES", 32_768),
            claim_default_ttl_secs: parse_env("CLAIM_DEFAULT_TTL_SECS", 7_200),
            github_webhook_secret: non_empty_env("GITHUB_WEBHOOK_SECRET"),
            telegram_bot_token: non_empty_env("TELEGRAM_BOT_TOKEN"),
            telegram_chat_id: non_empty_env("TELEGRAM_CHAT_ID"),
            telegram_owner_id: non_empty_env("TELEGRAM_OWNER_ID"),
        }
    }
}

fn non_empty_env(key: &str) -> Option<String> {
    env::var(key).ok().filter(|v| !v.trim().is_empty())
}

fn env_or(key: &str, default: &str) -> String {
    non_empty_env(key).unwrap_or_else(|| default.to_string())
}

fn parse_env<T: std::str::FromStr>(key: &str, default: T) -> T {
    non_empty_env(key)
        .and_then(|v| v.parse::<T>().ok())
        .unwrap_or(default)
}
