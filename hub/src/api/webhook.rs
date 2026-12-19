use axum::body::Bytes;
use axum::extract::State;
use axum::http::{HeaderMap, StatusCode};
use axum::response::{IntoResponse, Response};
use axum::Json;
use hmac::{Hmac, Mac};
use serde_json::{json, Value};
use sha2::Sha256;
use subtle::ConstantTimeEq;

use crate::api::auth_mw::{error_response, ApiError};
use crate::api::scrub::scrub_secrets;
use crate::api::state::AppState;
use crate::domain::models::{HubError, MessageKind, NewMessage};
use crate::events::HubEvent;

type HmacSha256 = Hmac<Sha256>;

/// Handle `POST /webhooks/github`, verifying HMAC-SHA256 and posting CI events to the hub board.
pub async fn github_webhook(
    State(state): State<AppState>,
    headers: HeaderMap,
    body: Bytes,
) -> Result<Response, ApiError> {
    let Some(secret) = state
        .config
        .github_webhook_secret
        .as_deref()
        .filter(|s| !s.is_empty())
    else {
        return Ok((
            StatusCode::SERVICE_UNAVAILABLE,
            Json(json!({ "error": "github webhook secret not configured" })),
        )
            .into_response());
    };

    let sig_header = headers
        .get("x-hub-signature-256")
        .and_then(|v| v.to_str().ok())
        .ok_or_else(|| HubError::unauthorized("missing X-Hub-Signature-256 header"))?;

    if !verify_signature(secret, &body, sig_header) {
        return Err(ApiError(HubError::unauthorized(
            "invalid webhook signature",
        )));
    }

    let event = headers
        .get("x-github-event")
        .and_then(|v| v.to_str().ok())
        .unwrap_or("unknown");

    let payload: Value = serde_json::from_slice(&body)
        .map_err(|e| HubError::bad_request(format!("invalid json payload: {e}")))?;

    if event != "ping"
        && !payload["repository"]["full_name"]
            .as_str()
            .is_some_and(|r| r.eq_ignore_ascii_case("Aitooor/Roblox"))
    {
        return Err(ApiError(HubError::forbidden("unexpected repository")));
    }
    let summary = match event {
        "pull_request" => format_pr_event(&payload),
        "workflow_run" => format_workflow_event(&payload),
        "check_suite" => format_check_suite_event(&payload),
        _ => {
            return Ok(Json(json!({ "ok": true, "ignored": true, "event": event })).into_response());
        }
    };

    let project = &state.config.default_project;
    let saved = state
        .store
        .post_message(
            project,
            NewMessage {
                task_id: None,
                author: "github".to_string(),
                client_ai: "github-webhook".to_string(),
                kind: MessageKind::Ci,
                body: scrub_secrets(&summary),
                mentions: Vec::new(),
            },
        )
        .await?;

    let _ = state.events.send(HubEvent::MessagePosted(saved.clone()));
    if let Err(err) = state
        .store
        .audit("github", "github-webhook", "webhook_github", event)
        .await
    {
        return Err(ApiError(err));
    }

    Ok(Json(json!({ "ok": true, "seq": saved.seq })).into_response())
}

fn verify_signature(secret: &str, body: &[u8], header: &str) -> bool {
    let Some(hex_sig) = header.strip_prefix("sha256=") else {
        return false;
    };
    let Ok(provided) = hex::decode(hex_sig.trim()) else {
        return false;
    };
    let Ok(mut mac) = HmacSha256::new_from_slice(secret.as_bytes()) else {
        return false;
    };
    mac.update(body);
    let expected = mac.finalize().into_bytes();
    if expected.len() != provided.len() {
        return false;
    }
    expected.as_slice().ct_eq(&provided).into()
}

fn format_pr_event(payload: &Value) -> String {
    let repo = str_field(payload, &["repository", "full_name"]).unwrap_or("repo");
    let action = str_field(payload, &["action"]).unwrap_or("updated");
    let number = payload
        .pointer("/pull_request/number")
        .and_then(|v| v.as_i64())
        .unwrap_or(0);
    let title = str_field(payload, &["pull_request", "title"]).unwrap_or("");
    let url = str_field(payload, &["pull_request", "html_url"]).unwrap_or("");
    format!("[GitHub PR] {repo} #{number} {action}: {title} {url}")
        .trim()
        .to_string()
}

fn format_workflow_event(payload: &Value) -> String {
    let repo = str_field(payload, &["repository", "full_name"]).unwrap_or("repo");
    let action = str_field(payload, &["action"]).unwrap_or("updated");
    let name = str_field(payload, &["workflow_run", "name"]).unwrap_or("workflow");
    let conclusion = str_field(payload, &["workflow_run", "conclusion"]).unwrap_or("pending");
    let url = str_field(payload, &["workflow_run", "html_url"]).unwrap_or("");
    format!("[GitHub Workflow] {repo} '{name}' {action} ({conclusion}) {url}")
        .trim()
        .to_string()
}

fn format_check_suite_event(payload: &Value) -> String {
    let repo = str_field(payload, &["repository", "full_name"]).unwrap_or("repo");
    let action = str_field(payload, &["action"]).unwrap_or("updated");
    let conclusion = str_field(payload, &["check_suite", "conclusion"]).unwrap_or("pending");
    let branch = str_field(payload, &["check_suite", "head_branch"]).unwrap_or("");
    format!("[GitHub CheckSuite] {repo} ({branch}) {action}: {conclusion}")
        .trim()
        .to_string()
}

fn str_field<'a>(val: &'a Value, path: &[&str]) -> Option<&'a str> {
    let mut cur = val;
    for key in path {
        cur = cur.get(*key)?;
    }
    cur.as_str()
}

#[allow(dead_code)]
fn _keep_error_response_imported() -> Response {
    error_response(HubError::internal("unused"))
}
