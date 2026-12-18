use axum::extract::FromRequestParts;
use axum::http::header::{HeaderName, AUTHORIZATION};
use axum::http::request::Parts;
use axum::http::StatusCode;
use axum::response::{IntoResponse, Response};
use axum::Json;
use serde_json::json;

use crate::api::state::AppState;
use crate::domain::models::{HubError, Role};

static X_HUB_CLIENT: HeaderName = HeaderName::from_static("x-hub-client");

/// Authenticated caller identity extracted from a Bearer token and optional `X-Hub-Client` header.
#[derive(Debug, Clone)]
pub struct AuthUser {
    pub actor: String,
    pub role: Role,
    pub client_ai: String,
}

/// Wrapper around [`HubError`] implementing [`IntoResponse`] via [`error_response`].
#[derive(Debug)]
pub struct ApiError(pub HubError);

impl From<HubError> for ApiError {
    fn from(err: HubError) -> Self {
        Self(err)
    }
}

impl IntoResponse for ApiError {
    fn into_response(self) -> Response {
        error_response(self.0)
    }
}

/// Map a [`HubError`] to an HTTP status code and `{"error": "<msg>"}` JSON response.
pub fn error_response(err: HubError) -> Response {
    let (status, msg) = match err {
        HubError::Conflict(m) => (StatusCode::CONFLICT, m),
        HubError::Unauthorized(m) => (StatusCode::UNAUTHORIZED, m),
        HubError::Forbidden(m) => (StatusCode::FORBIDDEN, m),
        HubError::BadRequest(m) => (StatusCode::BAD_REQUEST, m),
        HubError::NotFound(m) => (StatusCode::NOT_FOUND, m),
        HubError::RateLimited(m) => (StatusCode::TOO_MANY_REQUESTS, m),
        HubError::Internal(m) => (StatusCode::INTERNAL_SERVER_ERROR, m),
    };
    (status, Json(json!({ "error": msg }))).into_response()
}

/// Sanitise an optional `X-Hub-Client` header value (max 40 safe ASCII chars, defaults to `"api"`).
pub fn sanitise_client(raw: Option<&str>) -> String {
    let Some(value) = raw else {
        return "api".to_string();
    };
    let cleaned: String = value
        .trim()
        .chars()
        .filter(|c| c.is_ascii_alphanumeric() || matches!(c, '-' | '_' | '.' | '/'))
        .take(40)
        .collect();
    if cleaned.is_empty() {
        "api".to_string()
    } else {
        cleaned
    }
}

/// Authenticate a raw bearer token and enforce the per-actor rate limit.
pub async fn authenticate_raw_token(
    state: &AppState,
    raw: &str,
    client_header: Option<&str>,
) -> Result<AuthUser, Response> {
    let trimmed = raw.trim();
    if trimmed.is_empty() {
        return Err(error_response(HubError::unauthorized("empty bearer token")));
    }

    let identity = state
        .store
        .authenticate_token(trimmed)
        .await
        .map_err(error_response)?;

    state
        .limiter
        .check(&identity.actor)
        .map_err(error_response)?;

    Ok(AuthUser {
        actor: identity.actor,
        role: identity.role,
        client_ai: sanitise_client(client_header),
    })
}

/// Extract a Bearer token from an `Authorization` header value.
pub fn extract_bearer_token(header_val: &str) -> Option<&str> {
    let mut parts = header_val.splitn(2, char::is_whitespace);
    let scheme = parts.next()?.trim();
    let token = parts.next()?.trim();
    if scheme.eq_ignore_ascii_case("bearer") && !token.is_empty() {
        Some(token)
    } else {
        None
    }
}

impl FromRequestParts<AppState> for AuthUser {
    type Rejection = Response;

    async fn from_request_parts(
        parts: &mut Parts,
        state: &AppState,
    ) -> Result<Self, Self::Rejection> {
        let auth_header = parts
            .headers
            .get(AUTHORIZATION)
            .and_then(|v| v.to_str().ok())
            .ok_or_else(|| {
                error_response(HubError::unauthorized("missing Authorization header"))
            })?;

        let raw = extract_bearer_token(auth_header).ok_or_else(|| {
            error_response(HubError::unauthorized(
                "invalid Authorization Bearer header",
            ))
        })?;

        let client_header = parts
            .headers
            .get(&X_HUB_CLIENT)
            .and_then(|v| v.to_str().ok());

        authenticate_raw_token(state, raw, client_header).await
    }
}
