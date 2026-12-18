use clap::{Parser, Subcommand};

#[derive(Debug, Parser)]
#[command(name = "swarm-hub", about = "AldoAitor Roblox Swarm Hub")]
pub struct Cli {
    #[command(subcommand)]
    pub command: Option<Command>,
}

#[derive(Debug, Subcommand)]
pub enum Command {
    /// Start the HTTP server (REST + MCP + Web UI + optional Telegram worker).
    Serve,
    /// Apply embedded PostgreSQL migrations and exit.
    Migrate,
    /// Manage hashed Bearer tokens.
    Token {
        #[command(subcommand)]
        action: TokenCommand,
    },
}

#[derive(Debug, Subcommand)]
pub enum TokenCommand {
    /// Create a new Bearer token and print the raw token ONCE.
    Create {
        #[arg(long)]
        actor: String,
        #[arg(long, default_value = "member")]
        role: String,
        #[arg(long, default_value = "")]
        label: String,
    },
    /// Revoke all active tokens belonging to an actor.
    Revoke {
        #[arg(long)]
        actor: String,
    },
}
