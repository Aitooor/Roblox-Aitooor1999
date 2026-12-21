use std::convert::Infallible;

use axum::extract::{DefaultBodyLimit, Path, Query, State};
use axum::http::header::AUTHORIZATION;
use axum::http::{HeaderMap, StatusCode};
use axum::response::sse::{Event, KeepAlive, Sse};
use axum::response::Response;
use axum::routing::{delete, get, patch, post};
use axum::{Json, Router};
use chrono::{DateTime, Utc};
use futures_util::stream;
use serde::Deserialize;
use serde_json::{json, Value};
use tokio::sync::broadcast::error::RecvError;
use uuid::Uuid;

use crate::api::auth_mw::{
    authenticate_raw_token, error_response, extract_bearer_token, ApiError, AuthUser,
};
use crate::api::openapi;
use crate::api::scrub::scrub_secrets;
use crate::api::state::AppState;
use crate::api::webhook;
use crate::domain::models::{
    AuditRecord, Claim, Handoff, HubError, IdeaVote, Message, MessageKind, NewClaim, NewHandoff,
    NewMessage, NewProviderProfile, NewTask, Overview, PatchProviderProfile, PatchTask,
    ProviderProfile, ProviderStatus, SearchResult, Task, TaskStatus,
};
use crate::events::HubEvent;

/// Build the HTTP API router with state and body-size limits attached.
pub fn router(state: AppState) -> Router {
    let max_body = state.config.max_body_bytes;
    Router::new()
        .route("/v1/health", get(health))
        .route("/v1/me", get(identity))
        .route("/v1/openapi.json", get(openapi_spec))
        .route("/v1/events", get(sse_events))
        .route("/v1/presence", post(post_presence))
        .route("/v1/overview", get(get_overview))
        .route("/v1/messages", get(list_messages).post(post_message))
        .route(
            "/v1/messages/{seq}",
            patch(patch_message).delete(delete_message),
        )
        .route("/v1/votes", get(votes_for))
        .route("/v1/messages/{seq}/votes", get(list_idea_votes))
        .route("/v1/messages/{seq}/vote", post(toggle_idea_vote))
        .route("/v1/tasks", get(list_tasks).post(create_task))
        .route("/v1/tasks/{id}", patch(patch_task).delete(delete_task))
        .route("/v1/claims", get(list_claims).post(acquire_claim))
        .route("/v1/claims/{id}", delete(release_claim))
        .route("/v1/handoffs/latest", get(latest_handoff))
        .route("/v1/handoffs", post(save_handoff))
        .route("/v1/providers", get(list_providers).post(upsert_provider))
        .route("/v1/providers/{id}", patch(patch_provider))
        .route("/v1/audit", get(list_audit))
        .route("/v1/search", get(search_hub))
        .route("/webhooks/github", post(webhook::github_webhook))
        .layer(DefaultBodyLimit::max(max_body))
        .with_state(state)
}

fn resolve_project<'a>(requested: Option<&'a str>, state: &'a AppState) -> &'a str {
    requested
        .map(str::trim)
        .filter(|s| !s.is_empty())
        .unwrap_or(&state.config.default_project)
}

#[derive(Deserialize)]
struct ProjectQuery {
    project: Option<String>,
}

#[derive(Deserialize)]
struct MessagesQuery {
    task_id: Option<Uuid>,
    mention: Option<String>,
    kind: Option<MessageKind>,
    project: Option<String>,
    since: Option<i64>,
    limit: Option<i64>,
}

#[derive(Deserialize)]
struct PostMessageBody {
    project: Option<String>,
    task_id: Option<Uuid>,
    kind: Option<MessageKind>,
    body: String,
    mentions: Option<Vec<String>>,
}

#[derive(Deserialize)]
struct TasksQuery {
    project: Option<String>,
    status: Option<TaskStatus>,
}

#[derive(Deserialize)]
struct CreateTaskBody {
    parent_id: Option<Uuid>,
    project: Option<String>,
    title: String,
    status: Option<TaskStatus>,
    owner: Option<String>,
    branch: Option<String>,
    pr_url: Option<String>,
    tg_topic_id: Option<i64>,
}

#[derive(Deserialize)]
struct AcquireClaimBody {
    session_id: Option<Uuid>,
    renew_id: Option<Uuid>,
    project: Option<String>,
    path_pattern: String,
    task_id: Option<Uuid>,
    reason: String,
    ttl_secs: Option<i64>,
}

#[derive(Deserialize)]
struct SaveHandoffBody {
    session_id: Option<Uuid>,
    project: Option<String>,
    task_id: Option<Uuid>,
    branch: Option<String>,
    worktree: Option<String>,
    summary: String,
    next_steps: String,
    touched_files: Option<Vec<String>>,
    open_risks: Option<String>,
    resume_prompt: String,
}

#[derive(Deserialize)]
struct ProvidersQuery {
    owner: Option<String>,
}

#[derive(Deserialize)]
struct UpsertProviderBody {
    provider: String,
    label: String,
    env_key_name: String,
    status: Option<ProviderStatus>,
    cooldown_until: Option<DateTime<Utc>>,
    priority: Option<i32>,
}

async fn identity(auth: AuthUser) -> Json<Value> {
    Json(
        json!({"actor":auth.actor,"role":auth.role,"repo":"Aitooor/Roblox","infrastructure":auth.actor=="aitor" && auth.role==crate::domain::models::Role::Admin}),
    )
}

async fn health(State(state): State<AppState>) -> Json<Value> {
    Json(json!({
        "ok": true,
        "service": "swarm-hub",
        "public_url": state.config.hub_public_url
    }))
}

async fn openapi_spec(State(state): State<AppState>) -> Json<Value> {
    Json(openapi::spec(&state.config.hub_public_url))
}

async fn sse_events(
    State(state): State<AppState>,
    headers: HeaderMap,
) -> Result<Sse<impl futures_util::Stream<Item = Result<Event, Infallible>>>, Response> {
    let bearer = headers
        .get(AUTHORIZATION)
        .and_then(|v| v.to_str().ok())
        .and_then(extract_bearer_token);

    let raw_token =
        bearer.ok_or_else(|| error_response(HubError::unauthorized("missing bearer token")))?;
    let client_header = headers.get("x-hub-client").and_then(|v| v.to_str().ok());

    let _auth = authenticate_raw_token(&state, raw_token, client_header).await?;
    let rx = state.events.subscribe();

    let event_stream = stream::unfold(rx, |mut rx| async move {
        loop {
            match rx.recv().await {
                Ok(ev) => {
                    if let Ok(data) = serde_json::to_string(&ev) {
                        let event = Event::default().event(event_name(&ev)).data(data);
                        return Some((Ok(event), rx));
                    }
                }
                Err(RecvError::Lagged(_)) => {
                    return Some((Ok(Event::default().event("refresh").data("{}")), rx))
                }
                Err(RecvError::Closed) => return None,
            }
        }
    });

    Ok(Sse::new(event_stream).keep_alive(KeepAlive::default()))
}

fn event_name(ev: &HubEvent) -> &'static str {
    match ev {
        HubEvent::MessagePosted(_) => "message_posted",
        HubEvent::TaskChanged(_) => "task_changed",
        HubEvent::ClaimAcquired(_) => "claim_acquired",
        HubEvent::ClaimReleased { .. } => "claim_released",
        HubEvent::HandoffSaved(_) => "handoff_saved",
        HubEvent::Refresh => "refresh",
        HubEvent::Presence { .. } => "presence",
    }
}

#[derive(Deserialize)]
struct PresenceBody {
    client_id: String,
    tab: String,
    x: f32,
    y: f32,
    active: Option<bool>,
    editing: Option<String>,
}

async fn post_presence(
    State(state): State<AppState>,
    headers: HeaderMap,
    Json(req): Json<PresenceBody>,
) -> Result<StatusCode, Response> {
    let raw_token = headers
        .get(AUTHORIZATION)
        .and_then(|v| v.to_str().ok())
        .and_then(extract_bearer_token)
        .ok_or_else(|| error_response(HubError::unauthorized("missing bearer token")))?;

    // Authenticate without consuming the general mutation rate limiter or writing to Postgres.
    let identity = state
        .store
        .authenticate_token(raw_token.trim())
        .await
        .map_err(error_response)?;

    let client_id: String = req
        .client_id
        .chars()
        .filter(|c| c.is_ascii_alphanumeric() || *c == '-' || *c == '_')
        .take(24)
        .collect();
    if client_id.is_empty() {
        return Err(error_response(HubError::bad_request("invalid client_id")));
    }

    let tab: String = req
        .tab
        .chars()
        .filter(|c| c.is_ascii_alphanumeric() || *c == '-' || *c == '_')
        .take(24)
        .collect();

    let x = if req.x.is_finite() {
        req.x.clamp(0.0, 1.0)
    } else {
        0.0
    };
    let y = if req.y.is_finite() {
        req.y.clamp(0.0, 1.0)
    } else {
        0.0
    };

    let editing = req.editing.and_then(|e| {
        let s: String = e
            .chars()
            .filter(|c| c.is_ascii_alphanumeric() || matches!(c, '-' | '_' | ':' | ' '))
            .take(40)
            .collect();
        let trimmed = s.trim().to_string();
        if trimmed.is_empty() {
            None
        } else {
            Some(trimmed)
        }
    });

    let _ = state.events.send(HubEvent::Presence {
        actor: identity.actor,
        client_id,
        tab,
        x,
        y,
        active: req.active.unwrap_or(true),
        editing,
    });

    Ok(StatusCode::NO_CONTENT)
}

#[derive(Deserialize)]
struct AuditQuery {
    limit: Option<i64>,
}

async fn list_audit(
    _auth: AuthUser,
    State(state): State<AppState>,
    Query(query): Query<AuditQuery>,
) -> Result<Json<Vec<AuditRecord>>, ApiError> {
    let limit = query.limit.unwrap_or(60).clamp(1, 200);
    Ok(Json(state.store.list_audit(limit).await?))
}

#[derive(Deserialize)]
struct SearchQuery {
    project: Option<String>,
    q: Option<String>,
    limit: Option<i64>,
}

async fn search_hub(
    _auth: AuthUser,
    State(state): State<AppState>,
    Query(query): Query<SearchQuery>,
) -> Result<Json<SearchResult>, ApiError> {
    let project = resolve_project(query.project.as_deref(), &state);
    let q = query.q.as_deref().unwrap_or("");
    let limit = query.limit.unwrap_or(20).clamp(1, 50);
    Ok(Json(state.store.search(project, q, limit).await?))
}

async fn get_overview(
    _auth: AuthUser,
    State(state): State<AppState>,
    Query(query): Query<ProjectQuery>,
) -> Result<Json<Overview>, ApiError> {
    let project = resolve_project(query.project.as_deref(), &state);
    Ok(Json(state.store.overview(project).await?))
}

async fn list_messages(
    _auth: AuthUser,
    State(state): State<AppState>,
    Query(query): Query<MessagesQuery>,
) -> Result<Json<Vec<Message>>, ApiError> {
    let project = resolve_project(query.project.as_deref(), &state);
    let kind_str = query.kind.map(|k| k.as_str());
    let max_cap = if kind_str.is_some() { 500 } else { 200 };
    let limit = query.limit.unwrap_or(50).clamp(1, max_cap);
    Ok(Json(
        state
            .store
            .messages_for(
                project,
                query.since,
                query.task_id,
                query.mention.as_deref(),
                kind_str,
                limit,
            )
            .await?,
    ))
}

async fn post_message(
    auth: AuthUser,
    State(state): State<AppState>,
    Json(req): Json<PostMessageBody>,
) -> Result<(StatusCode, Json<Message>), ApiError> {
    let project = resolve_project(req.project.as_deref(), &state);
    let saved = state
        .store
        .post_message(
            project,
            NewMessage {
                task_id: req.task_id,
                author: auth.actor.clone(),
                client_ai: auth.client_ai.clone(),
                kind: req.kind.unwrap_or_default(),
                body: scrub_secrets(&req.body),
                mentions: req.mentions.unwrap_or_default(),
            },
        )
        .await?;

    let _ = state.events.send(HubEvent::MessagePosted(saved.clone()));
    state
        .store
        .audit(
            &auth.actor,
            &auth.client_ai,
            "post_message",
            &saved.seq.to_string(),
        )
        .await?;

    Ok((StatusCode::CREATED, Json(saved)))
}

#[derive(Deserialize)]
struct VoteQuery {
    ids: String,
}
async fn votes_for(
    _auth: AuthUser,
    State(state): State<AppState>,
    Query(query): Query<VoteQuery>,
) -> Result<Json<Vec<IdeaVote>>, ApiError> {
    let ids = query
        .ids
        .split(',')
        .map(str::parse)
        .collect::<Result<Vec<i64>, _>>()
        .map_err(|_| HubError::bad_request("expected message numbers"))?;
    if ids.len() > 200 {
        return Err(HubError::bad_request("at most 200 messages").into());
    }
    Ok(Json(state.store.votes_for(&ids).await?))
}
async fn list_idea_votes(
    _auth: AuthUser,
    State(state): State<AppState>,
    Path(seq): Path<i64>,
) -> Result<Json<Vec<IdeaVote>>, ApiError> {
    Ok(Json(state.store.list_idea_votes(seq).await?))
}

#[derive(Deserialize)]
struct VoteIdeaBody {
    vote: Option<i16>,
}

async fn toggle_idea_vote(
    auth: AuthUser,
    State(state): State<AppState>,
    Path(seq): Path<i64>,
    body: Option<Json<VoteIdeaBody>>,
) -> Result<Json<Vec<IdeaVote>>, ApiError> {
    let value = body.and_then(|b| b.0.vote).unwrap_or(1);
    if value != 1 && value != -1 {
        return Err(ApiError::from(HubError::bad_request(
            "vote must be 1 or -1",
        )));
    }
    let votes = state
        .store
        .toggle_idea_vote(seq, &auth.actor, value)
        .await?;
    let _ = state.events.send(HubEvent::Refresh);
    let detail = format!("{seq}:{value}");
    state
        .store
        .audit(&auth.actor, &auth.client_ai, "toggle_idea_vote", &detail)
        .await?;
    Ok(Json(votes))
}

async fn list_tasks(
    _auth: AuthUser,
    State(state): State<AppState>,
    Query(query): Query<TasksQuery>,
) -> Result<Json<Vec<Task>>, ApiError> {
    let project = resolve_project(query.project.as_deref(), &state);
    Ok(Json(state.store.list_tasks(project, query.status).await?))
}

async fn create_task(
    auth: AuthUser,
    State(state): State<AppState>,
    Json(req): Json<CreateTaskBody>,
) -> Result<(StatusCode, Json<Task>), ApiError> {
    let project = resolve_project(req.project.as_deref(), &state);
    let branch = req
        .branch
        .as_deref()
        .map(str::trim)
        .filter(|b| !b.is_empty())
        .map(ToOwned::to_owned);

    if let Some(ref b) = branch {
        let existing = state.store.list_tasks(project, None).await?;
        if existing
            .iter()
            .any(|t| t.status != TaskStatus::Done && t.branch.as_deref() == Some(b.as_str()))
        {
            return Err(ApiError(HubError::conflict(format!(
                "active task already exists on branch '{b}'"
            ))));
        }
    }

    let task = state
        .store
        .create_task(
            project,
            NewTask {
                parent_id: req.parent_id,
                title: scrub_secrets(&req.title),
                status: req.status,
                owner: req.owner,
                branch,
                pr_url: req.pr_url,
                tg_topic_id: req.tg_topic_id,
            },
        )
        .await?;

    let _ = state.events.send(HubEvent::TaskChanged(task.clone()));
    state
        .store
        .audit(
            &auth.actor,
            &auth.client_ai,
            "create_task",
            &task.id.to_string(),
        )
        .await?;

    Ok((StatusCode::CREATED, Json(task)))
}

async fn patch_task(
    auth: AuthUser,
    State(state): State<AppState>,
    Path(id): Path<Uuid>,
    Json(mut patch): Json<PatchTask>,
) -> Result<Json<Task>, ApiError> {
    patch.actor = Some(auth.actor.clone());
    if let Some(title) = patch.title.take() {
        patch.title = Some(scrub_secrets(&title));
    }
    let task = state.store.patch_task(id, patch).await?;
    let _ = state.events.send(HubEvent::TaskChanged(task.clone()));
    state
        .store
        .audit(
            &auth.actor,
            &auth.client_ai,
            "patch_task",
            &task.id.to_string(),
        )
        .await?;
    Ok(Json(task))
}

#[derive(Deserialize)]
struct PatchMessageBody {
    body: String,
}

async fn patch_message(
    auth: AuthUser,
    State(state): State<AppState>,
    Path(seq): Path<i64>,
    Json(req): Json<PatchMessageBody>,
) -> Result<Json<Message>, ApiError> {
    let clean = scrub_secrets(&req.body);
    let msg = state.store.update_message_body(seq, &clean).await?;
    let _ = state.events.send(HubEvent::MessagePosted(msg.clone()));
    state
        .store
        .audit(
            &auth.actor,
            &auth.client_ai,
            "patch_message",
            &seq.to_string(),
        )
        .await?;
    Ok(Json(msg))
}

async fn delete_message(
    auth: AuthUser,
    State(state): State<AppState>,
    Path(seq): Path<i64>,
) -> Result<StatusCode, ApiError> {
    state.store.delete_message(seq).await?;
    let _ = state.events.send(HubEvent::Refresh);
    state
        .store
        .audit(
            &auth.actor,
            &auth.client_ai,
            "delete_message",
            &seq.to_string(),
        )
        .await?;
    Ok(StatusCode::NO_CONTENT)
}

async fn delete_task(
    auth: AuthUser,
    State(state): State<AppState>,
    Path(id): Path<Uuid>,
) -> Result<StatusCode, ApiError> {
    state.store.delete_task(id).await?;
    let _ = state.events.send(HubEvent::Refresh);
    state
        .store
        .audit(&auth.actor, &auth.client_ai, "delete_task", &id.to_string())
        .await?;
    Ok(StatusCode::NO_CONTENT)
}

async fn list_claims(
    _auth: AuthUser,
    State(state): State<AppState>,
    Query(query): Query<ProjectQuery>,
) -> Result<Json<Vec<Claim>>, ApiError> {
    let project = resolve_project(query.project.as_deref(), &state);
    Ok(Json(state.store.list_claims(project).await?))
}

async fn acquire_claim(
    auth: AuthUser,
    State(state): State<AppState>,
    Json(req): Json<AcquireClaimBody>,
) -> Result<(StatusCode, Json<Claim>), ApiError> {
    let project = resolve_project(req.project.as_deref(), &state);
    let ttl_secs = req.ttl_secs.unwrap_or(if req.session_id.is_some() {
        600
    } else {
        state.config.claim_default_ttl_secs as i64
    });

    let claim = state
        .store
        .acquire_claim(
            project,
            NewClaim {
                session_id: req.session_id,
                renew_id: req.renew_id,
                path_pattern: req.path_pattern,
                owner: auth.actor.clone(),
                task_id: req.task_id,
                reason: scrub_secrets(&req.reason),
                ttl_secs,
            },
        )
        .await?;

    let _ = state.events.send(HubEvent::ClaimAcquired(claim.clone()));
    state
        .store
        .audit(
            &auth.actor,
            &auth.client_ai,
            "acquire_claim",
            &claim.id.to_string(),
        )
        .await?;

    Ok((StatusCode::CREATED, Json(claim)))
}

#[derive(Deserialize)]
struct ReleaseQuery {
    session_id: Option<Uuid>,
}

async fn release_claim(
    Query(query): Query<ReleaseQuery>,
    auth: AuthUser,
    State(state): State<AppState>,
    Path(id): Path<Uuid>,
) -> Result<Json<Claim>, ApiError> {
    let claim = state
        .store
        .release_claim(id, &auth.actor, auth.role, query.session_id)
        .await?;
    let _ = state.events.send(HubEvent::ClaimReleased {
        id,
        actor: auth.actor.clone(),
    });
    state
        .store
        .audit(
            &auth.actor,
            &auth.client_ai,
            "release_claim",
            &id.to_string(),
        )
        .await?;
    Ok(Json(claim))
}

#[derive(Deserialize)]
struct HandoffQuery {
    project: Option<String>,
    task_id: Option<Uuid>,
}

async fn latest_handoff(
    _auth: AuthUser,
    State(state): State<AppState>,
    Query(query): Query<HandoffQuery>,
) -> Result<Json<Option<Handoff>>, ApiError> {
    let project = resolve_project(query.project.as_deref(), &state);
    Ok(Json(
        state.store.find_handoff(project, query.task_id).await?,
    ))
}

async fn save_handoff(
    auth: AuthUser,
    State(state): State<AppState>,
    Json(req): Json<SaveHandoffBody>,
) -> Result<(StatusCode, Json<Handoff>), ApiError> {
    let project = resolve_project(req.project.as_deref(), &state);
    let handoff = state
        .store
        .save_handoff(
            project,
            NewHandoff {
                session_id: req.session_id,
                task_id: req.task_id,
                author: auth.actor.clone(),
                client_ai: auth.client_ai.clone(),
                branch: req.branch,
                worktree: req.worktree,
                summary: scrub_secrets(&req.summary),
                next_steps: scrub_secrets(&req.next_steps),
                touched_files: req.touched_files.unwrap_or_default(),
                open_risks: scrub_secrets(req.open_risks.as_deref().unwrap_or("")),
                resume_prompt: scrub_secrets(&req.resume_prompt),
            },
        )
        .await?;

    let _ = state.events.send(HubEvent::HandoffSaved(handoff.clone()));
    state
        .store
        .audit(
            &auth.actor,
            &auth.client_ai,
            "save_handoff",
            &handoff.id.to_string(),
        )
        .await?;

    Ok((StatusCode::CREATED, Json(handoff)))
}

async fn list_providers(
    _auth: AuthUser,
    State(state): State<AppState>,
    Query(query): Query<ProvidersQuery>,
) -> Result<Json<Vec<ProviderProfile>>, ApiError> {
    Ok(Json(
        state.store.list_providers(query.owner.as_deref()).await?,
    ))
}

fn require_operator(auth: &AuthUser) -> Result<(), ApiError> {
    if auth.actor != "aitor" || auth.role != crate::domain::models::Role::Admin {
        return Err(HubError::forbidden("Infrastructure is managed by Aitor only").into());
    }
    Ok(())
}

async fn upsert_provider(
    auth: AuthUser,
    State(state): State<AppState>,
    Json(req): Json<UpsertProviderBody>,
) -> Result<(StatusCode, Json<ProviderProfile>), ApiError> {
    require_operator(&auth)?;
    let profile = state
        .store
        .upsert_provider(NewProviderProfile {
            owner: auth.actor.clone(),
            provider: req.provider,
            label: req.label,
            env_key_name: req.env_key_name,
            status: req.status,
            cooldown_until: req.cooldown_until,
            priority: req.priority,
        })
        .await?;

    state
        .store
        .audit(
            &auth.actor,
            &auth.client_ai,
            "upsert_provider",
            &profile.id.to_string(),
        )
        .await?;

    Ok((StatusCode::CREATED, Json(profile)))
}

async fn patch_provider(
    auth: AuthUser,
    State(state): State<AppState>,
    Path(id): Path<Uuid>,
    Json(patch): Json<PatchProviderProfile>,
) -> Result<Json<ProviderProfile>, ApiError> {
    require_operator(&auth)?;
    let profile = state
        .store
        .patch_provider(id, &auth.actor, auth.role, patch)
        .await?;

    state
        .store
        .audit(
            &auth.actor,
            &auth.client_ai,
            "patch_provider",
            &profile.id.to_string(),
        )
        .await?;

    Ok(Json(profile))
}
