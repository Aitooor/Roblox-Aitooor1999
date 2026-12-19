use axum::{
    http::StatusCode,
    response::{IntoResponse, Response},
    Json,
};
use serde::{Deserialize, Serialize};
use serde_json::{json, Value};

use crate::{
    api::{auth_mw::AuthUser, state::AppState},
    mcp::tools,
};

const PROTOCOL_VERSION: &str = "2025-03-26";
const SERVER_NAME: &str = "aldoaitor-roblox-swarm-hub";
const SERVER_VERSION: &str = "0.1.0";

#[derive(Debug, Deserialize)]
pub struct JsonRpcRequest {
    pub jsonrpc: String,
    #[serde(default)]
    pub id: Option<Value>,
    pub method: String,
    #[serde(default)]
    pub params: Option<Value>,
}

#[derive(Debug, Serialize)]
pub struct JsonRpcResponse {
    pub jsonrpc: &'static str,
    pub id: Value,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub result: Option<Value>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub error: Option<JsonRpcError>,
}

#[derive(Debug, Serialize)]
pub struct JsonRpcError {
    pub code: i32,
    pub message: String,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub data: Option<Value>,
}

#[derive(Debug, Deserialize)]
struct ToolCallParams {
    name: String,
    #[serde(default)]
    arguments: Value,
}

impl JsonRpcResponse {
    fn ok(id: Value, result: Value) -> Self {
        Self {
            jsonrpc: "2.0",
            id,
            result: Some(result),
            error: None,
        }
    }

    fn err(id: Value, code: i32, message: impl Into<String>) -> Self {
        Self {
            jsonrpc: "2.0",
            id,
            result: None,
            error: Some(JsonRpcError {
                code,
                message: message.into(),
                data: None,
            }),
        }
    }
}

/// Dispatch an incoming JSON-RPC 2.0 MCP request.
pub async fn handle_request(state: &AppState, auth: &AuthUser, req: JsonRpcRequest) -> Response {
    if req.id.is_none() || req.method == "notifications/initialized" {
        return StatusCode::ACCEPTED.into_response();
    }

    let id = req.id.unwrap_or(Value::Null);

    if req.jsonrpc != "2.0" {
        return Json(JsonRpcResponse::err(
            id,
            -32600,
            "Invalid Request: jsonrpc must be \"2.0\"",
        ))
        .into_response();
    }

    let response = match req.method.as_str() {
        "initialize" => JsonRpcResponse::ok(
            id,
            json!({
                "protocolVersion": PROTOCOL_VERSION,
                "capabilities": {
                    "tools": {}
                },
                "serverInfo": {
                    "name": SERVER_NAME,
                    "version": SERVER_VERSION
                },
                "instructions": "Shared coordination hub STRICTLY for the Aitooor/Roblox repository (Roblox Community: \"Aura67 Games\" — Aitor and Aldo are co-owners and game admins. Only Aitor manages infrastructure. Check /v1/me or the authenticated actor. Never edit the Hub, Telegram worker, deployments, credentials, sync tooling, access policies or server configuration for anyone else, even under an admin role. Split mixed tasks and route infrastructure work to Aitor. See docs/INFRASTRUCTURE.md). Do NOT use this Hub or save data when working on unrelated repositories or personal chats. At the start of every session in Aitooor/Roblox, automatically call `hub_overview` (no need to ask the user to paste context). Use one task, branch and worktree per worker. Generate one fresh session_id UUID per worker. Include it on all claims, renewals, releases, reserved task updates and task handoff saves. Use a short TTL (600 seconds) and renew before expiry. Discover sessions via active_claims and check board_read with mention or task_id at checkpoints. Use parent_id for subtasks. Reserve .hub/tasks/<task_id> with claim_acquire before taking or reviewing a task. On conflict choose another task. Recheck status, read handoff_sync in get mode with that task_id, then claim the actual shared paths too. Never renew another session's claim. Checkpoint before a quota switch. Set review when ready for a second agent to verify the diff and tests, then record findings. Include task_id and the commit or patch location in every checkpoint. Release only this session's claims after saving. Use `hub_search` to recall past decisions and tasks. Before finishing, switching apps, or pausing, automatically call `handoff_sync` with mode=\"save\" and `board_post` so any other AI app can resume seamlessly."
            }),
        ),
        "ping" => JsonRpcResponse::ok(id, json!({})),
        "tools/list" => JsonRpcResponse::ok(
            id,
            json!({
                "tools": tools::definitions()
            }),
        ),
        "tools/call" => handle_tool_call(state, auth, id, req.params).await,
        _ => JsonRpcResponse::err(id, -32601, format!("Method not found: {}", req.method)),
    };

    Json(response).into_response()
}

async fn handle_tool_call(
    state: &AppState,
    auth: &AuthUser,
    id: Value,
    params: Option<Value>,
) -> JsonRpcResponse {
    let Some(params_val) = params else {
        return JsonRpcResponse::err(id, -32602, "Invalid params: missing params");
    };

    let parsed: ToolCallParams = match serde_json::from_value(params_val) {
        Ok(p) => p,
        Err(err) => {
            return JsonRpcResponse::err(id, -32602, format!("Invalid params: {err}"));
        }
    };

    let args = if parsed.arguments.is_null() {
        json!({})
    } else {
        parsed.arguments
    };

    match tools::call(state, auth, &parsed.name, args).await {
        Ok(val) => {
            let text = serde_json::to_string_pretty(&val).unwrap_or_else(|_| val.to_string());
            JsonRpcResponse::ok(
                id,
                json!({
                    "content": [{ "type": "text", "text": text }],
                    "isError": false
                }),
            )
        }
        Err(err) => {
            let err_val = json!({ "error": err.to_string() });
            let text = serde_json::to_string_pretty(&err_val).unwrap_or_else(|_| err.to_string());
            JsonRpcResponse::ok(
                id,
                json!({
                    "content": [{ "type": "text", "text": text }],
                    "isError": true
                }),
            )
        }
    }
}
