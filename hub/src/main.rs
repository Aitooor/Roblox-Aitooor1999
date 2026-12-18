mod cli;

use std::sync::Arc;

use axum::Router;
use clap::Parser;
use tokio::net::TcpListener;
use tracing::{info, warn};

use swarm_hub::api::state::AppState;
use swarm_hub::auth::rate_limit::RateLimiter;
use swarm_hub::config::Config;
use swarm_hub::domain::models::Role;
use swarm_hub::events::event_bus;
use swarm_hub::store::memory::MemoryStore;
use swarm_hub::store::pg::PgStore;
use swarm_hub::store::HubStore;
use swarm_hub::{api, mcp, telegram, ui};

use cli::{Cli, Command, TokenCommand};

#[tokio::main]
async fn main() {
    tracing_subscriber::fmt()
        .with_env_filter(
            tracing_subscriber::EnvFilter::try_from_default_env()
                .unwrap_or_else(|_| tracing_subscriber::EnvFilter::new("info")),
        )
        .init();

    let args = Cli::parse();
    let config = Arc::new(Config::from_env());

    if let Err(err) = run(args, config).await {
        eprintln!("error: {err}");
        std::process::exit(1);
    }
}

async fn run(args: Cli, config: Arc<Config>) -> Result<(), String> {
    let command = args.command.unwrap_or(Command::Serve);
    match command {
        Command::Migrate => {
            let url = config
                .database_url
                .as_deref()
                .ok_or("DATABASE_URL is required for migrate")?;
            let _ = PgStore::connect_and_migrate(url)
                .await
                .map_err(|e| e.to_string())?;
            info!("migrations applied");
            Ok(())
        }
        Command::Token { action } => {
            let url = config
                .database_url
                .as_deref()
                .ok_or("DATABASE_URL is required for token management")?;
            let store = PgStore::connect_and_migrate(url)
                .await
                .map_err(|e| e.to_string())?;
            match action {
                TokenCommand::Create { actor, role, label } => {
                    let parsed_role =
                        Role::from_db(&role.to_lowercase()).map_err(|e| e.to_string())?;
                    let (rec, raw) = store
                        .create_token(&actor, parsed_role, &label)
                        .await
                        .map_err(|e| e.to_string())?;
                    println!(
                        "token created for {} ({}) [id={}]\nSAVE NOW (shown once): {}",
                        rec.actor,
                        rec.role.as_str(),
                        rec.id,
                        raw
                    );
                    Ok(())
                }
                TokenCommand::Revoke { actor } => {
                    let count = store
                        .revoke_actor_tokens(&actor)
                        .await
                        .map_err(|e| e.to_string())?;
                    println!("revoked {count} token(s) for {actor}");
                    Ok(())
                }
            }
        }
        Command::Serve => serve(config).await,
    }
}

async fn serve(config: Arc<Config>) -> Result<(), String> {
    let store: Arc<dyn HubStore> = match &config.database_url {
        Some(url) => {
            info!("connecting to PostgreSQL and applying migrations");
            Arc::new(
                PgStore::connect_and_migrate(url)
                    .await
                    .map_err(|e| e.to_string())?,
            )
        }
        None => {
            warn!("DATABASE_URL not set; running with ephemeral MemoryStore");
            Arc::new(MemoryStore::new())
        }
    };

    let events = event_bus(256);
    let limiter = Arc::new(RateLimiter::new(config.rate_limit_per_min));
    let state = AppState::new(store.clone(), limiter, events.clone(), config.clone());

    if config.telegram_bot_token.is_some() && config.telegram_chat_id.is_some() {
        let tg_store = store.clone();
        let tg_events = events.clone();
        let tg_cfg = config.clone();
        tokio::spawn(async move {
            telegram::worker::run(tg_store, tg_events, tg_cfg).await;
        });
    } else {
        info!("Telegram worker disabled (set TELEGRAM_BOT_TOKEN and TELEGRAM_CHAT_ID to enable)");
    }

    let app = Router::new()
        .merge(api::router(state.clone()))
        .merge(mcp::router(state))
        .merge(ui::router());

    let listener = TcpListener::bind(&config.hub_bind)
        .await
        .map_err(|e| format!("bind {}: {e}", config.hub_bind))?;
    info!(bind = %config.hub_bind, public_url = %config.hub_public_url, "swarm-hub listening");

    axum::serve(listener, app)
        .await
        .map_err(|e| format!("server error: {e}"))
}
