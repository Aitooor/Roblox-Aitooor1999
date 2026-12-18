pub mod protocol;
pub mod tools;

use axum::{
    extract::{DefaultBodyLimit, State},
    response::Response,
    routing::post,
    Json, Router,
};

use crate::api::{auth_mw::AuthUser, state::AppState};

/// Mount the MCP Streamable HTTP JSON-RPC endpoint at `POST /mcp`.
pub fn router(state: AppState) -> Router {
    let max_body_bytes = state.config.max_body_bytes;
    Router::new()
        .route("/mcp", post(mcp_handler))
        .layer(DefaultBodyLimit::max(max_body_bytes))
        .with_state(state)
}

async fn mcp_handler(
    State(state): State<AppState>,
    auth: AuthUser,
    Json(req): Json<protocol::JsonRpcRequest>,
) -> Response {
    protocol::handle_request(&state, &auth, req).await
}
