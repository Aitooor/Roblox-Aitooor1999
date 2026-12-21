use serde::Deserialize;
use serde_json::{json, Value};
use uuid::Uuid;

use crate::{
    api::{auth_mw::AuthUser, scrub::scrub_secrets, state::AppState},
    domain::models::{
        HubError, MessageKind, NewClaim, NewHandoff, NewMessage, NewTask, PatchTask, TaskStatus,
    },
    events::HubEvent,
};

/// Return the MCP tool definitions for `tools/list`.
pub fn definitions() -> Vec<Value> {
    vec![
        json!({
            "name": "hub_overview",
            "description": "Get project overview including tasks, active claims, recent messages, and latest handoff.",
            "inputSchema": {
                "type": "object",
                "properties": {
                    "project": { "type": "string", "description": "Project slug (defaults to hub default project)." }
                },
                "additionalProperties": false
            }
        }),
        json!({
            "name": "board_read",
            "description": "Read board messages since an optional sequence number.",
            "inputSchema": {
                "type": "object",
                "properties": {
                    "mention": {"type": "string"},
                    "task_id": {"type": "string", "format": "uuid"},
                    "project": { "type": "string", "description": "Project slug." },
                    "since": { "type": "integer", "description": "Return messages with seq > since." },
                    "limit": { "type": "integer", "minimum": 1, "maximum": 200, "description": "Maximum number of messages to return." }
                },
                "additionalProperties": false
            }
        }),
        json!({
            "name": "board_post",
            "description": "Post a message to the project board (secrets are scrubbed automatically).",
            "inputSchema": {
                "type": "object",
                "required": ["body"],
                "properties": {
                    "project": { "type": "string", "description": "Project slug." },
                    "body": { "type": "string", "description": "Message body." },
                    "kind": {
                        "type": "string",
                        "enum": ["note", "idea", "done", "blocked", "decision", "ci"],
                        "description": "Message category."
                    },
                    "task_id": { "type": "string", "description": "Optional associated task UUID." },
                    "mentions": {
                        "type": "array",
                        "items": { "type": "string" },
                        "description": "Optional list of mentioned actor names."
                    }
                },
                "additionalProperties": false
            }
        }),
        json!({
            "name": "task_list",
            "description": "List tasks for a project, optionally filtered by status.",
            "inputSchema": {
                "type": "object",
                "properties": {
                    "project": { "type": "string", "description": "Project slug." },
                    "status": {
                        "type": "string",
                        "enum": ["todo", "doing", "review", "blocked", "done"],
                        "description": "Filter by task status."
                    }
                },
                "additionalProperties": false
            }
        }),
        json!({
            "name": "task_upsert",
            "description": "Create a new task (when id is omitted) or patch an existing task (when id is provided).",
            "inputSchema": {
                "type": "object",
                "properties": {
                    "session_id": {"type": "string", "format": "uuid", "description": "Unique UUID per agent session. Reuse for its reserved task writes, renewals and releases."},
                    "parent_id": {"type": "string", "format": "uuid"},
                    "id": { "type": "string", "description": "Task UUID to update; omit to create a new task." },
                    "project": { "type": "string", "description": "Project slug (used when creating)." },
                    "title": { "type": "string", "description": "Task title (required when creating)." },
                    "status": {
                        "type": "string",
                        "enum": ["todo", "doing", "review", "blocked", "done"],
                        "description": "Task status."
                    },
                    "owner": { "type": "string", "description": "Task owner actor." },
                    "branch": { "type": "string", "description": "Git branch name." },
                    "pr_url": { "type": "string", "description": "Pull request URL." }
                },
                "additionalProperties": false
            }
        }),
        json!({
            "name": "claim_acquire",
            "description": "Acquire an exclusive file/path claim lock as the authenticated actor.",
            "inputSchema": {
                "type": "object",
                "required": ["path_pattern"],
                "properties": {
                    "session_id": {"type": "string", "format": "uuid", "description": "Unique UUID per agent session. Reuse for its reserved task writes, renewals and releases."},
                    "project": { "type": "string", "description": "Project slug." },
                    "path_pattern": { "type": "string", "description": "File or glob pattern to claim." },
                    "task_id": { "type": "string", "description": "Optional associated task UUID." },
                    "reason": { "type": "string", "description": "Reason for acquiring the claim." },
                    "renew_id": { "type": "string", "format": "uuid", "description": "Only to extend your own active claim from this session for the same task and path." },
                    "ttl_secs": { "type": "integer", "minimum": 60, "maximum": 86400, "description": "Claim TTL in seconds." }
                },
                "additionalProperties": false
            }
        }),
        json!({
            "name": "claim_release",
            "description": "Release an active claim lock by ID.",
            "inputSchema": {
                "type": "object",
                "required": ["id"],
                "properties": {
                    "session_id": {"type": "string", "format": "uuid", "description": "Unique UUID per agent session. Reuse for its reserved task writes, renewals and releases."},
                    "id": { "type": "string", "description": "Claim UUID to release." }
                },
                "additionalProperties": false
            }
        }),
        json!({
            "name": "handoff_sync",
            "description": "Read the latest handoff for task_id (omit for project-wide latest, mode='get') or save a new scrubbed handoff (mode='save').",
            "inputSchema": {
                "type": "object",
                "required": ["mode"],
                "properties": {
                    "session_id": {"type": "string", "format": "uuid", "description": "Unique UUID per agent session. Reuse for its reserved task writes, renewals and releases."},
                    "mode": { "type": "string", "enum": ["get", "save"], "description": "Operation mode." },
                    "project": { "type": "string", "description": "Project slug." },
                    "task_id": { "type": "string", "description": "Optional associated task UUID." },
                    "branch": { "type": "string", "description": "Current git branch." },
                    "worktree": { "type": "string", "description": "Current git worktree." },
                    "summary": { "type": "string", "description": "Summary of work done (required for mode='save')." },
                    "next_steps": { "type": "string", "description": "Next steps to continue." },
                    "touched_files": {
                        "type": "array",
                        "items": { "type": "string" },
                        "description": "List of modified file paths."
                    },
                    "open_risks": { "type": "string", "description": "Known risks or open questions." },
                    "resume_prompt": { "type": "string", "description": "Prompt for the next agent to resume." }
                },
                "additionalProperties": false
            }
        }),
        json!({
            "name": "hub_search",
            "description": "Search tasks and board messages using PostgreSQL full-text search.",
            "inputSchema": {
                "type": "object",
                "required": ["query"],
                "properties": {
                    "project": { "type": "string", "description": "Project slug." },
                    "query": { "type": "string", "description": "Search terms." },
                    "limit": { "type": "integer", "minimum": 1, "maximum": 50, "description": "Max results per category." }
                },
                "additionalProperties": false
            }
        }),
    ]
}

/// Dispatch an MCP `tools/call` invocation to the corresponding hub store operation.
pub async fn call(
    state: &AppState,
    auth: &AuthUser,
    name: &str,
    args: Value,
) -> Result<Value, HubError> {
    if let Some(project) = args.get("project").and_then(Value::as_str) {
        if project.trim() != "roblox" {
            return Err(HubError::forbidden("only Aitooor/Roblox is supported"));
        }
    }
    match name {
        "hub_overview" => hub_overview(state, args).await,
        "board_read" => board_read(state, args).await,
        "board_post" => board_post(state, auth, args).await,
        "task_list" => task_list(state, args).await,
        "task_upsert" => task_upsert(state, auth, args).await,
        "claim_acquire" => claim_acquire(state, auth, args).await,
        "claim_release" => claim_release(state, auth, args).await,
        "handoff_sync" => handoff_sync(state, auth, args).await,
        "hub_search" => hub_search(state, args).await,
        _ => Err(HubError::bad_request(format!("unknown tool: {name}"))),
    }
}

fn parse_args<T: for<'de> Deserialize<'de>>(args: Value) -> Result<T, HubError> {
    serde_json::from_value(args)
        .map_err(|e| HubError::bad_request(format!("invalid arguments: {e}")))
}

fn resolve_project(state: &AppState, project: Option<String>) -> String {
    project
        .map(|p| p.trim().to_string())
        .filter(|p| !p.is_empty())
        .unwrap_or_else(|| state.config.default_project.clone())
}

fn parse_optional_uuid(raw: Option<String>, field: &str) -> Result<Option<Uuid>, HubError> {
    match raw {
        Some(s) if !s.trim().is_empty() => Uuid::parse_str(s.trim())
            .map(Some)
            .map_err(|e| HubError::bad_request(format!("invalid {field} UUID: {e}"))),
        _ => Ok(None),
    }
}

fn parse_task_status(raw: &str) -> Result<TaskStatus, HubError> {
    TaskStatus::from_db(raw.trim())
        .map_err(|_| HubError::bad_request(format!("invalid status: {raw}")))
}

fn parse_message_kind(raw: &str) -> Result<MessageKind, HubError> {
    MessageKind::from_db(raw.trim())
        .map_err(|_| HubError::bad_request(format!("invalid kind: {raw}")))
}

fn to_json<T: serde::Serialize>(val: T) -> Result<Value, HubError> {
    serde_json::to_value(val).map_err(|e| HubError::internal(format!("serialization error: {e}")))
}

#[derive(Deserialize)]
struct OverviewArgs {
    project: Option<String>,
}

async fn hub_overview(state: &AppState, args: Value) -> Result<Value, HubError> {
    let input: OverviewArgs = parse_args(args)?;
    let project = resolve_project(state, input.project);
    let overview = state.store.overview(&project).await?;
    to_json(overview)
}

#[derive(Deserialize)]
struct SearchArgs {
    project: Option<String>,
    query: String,
    limit: Option<i64>,
}

async fn hub_search(state: &AppState, args: Value) -> Result<Value, HubError> {
    let input: SearchArgs = parse_args(args)?;
    let project = resolve_project(state, input.project);
    let limit = input.limit.unwrap_or(20).clamp(1, 50);
    let result = state.store.search(&project, &input.query, limit).await?;
    to_json(result)
}

#[derive(Deserialize)]
struct BoardReadArgs {
    task_id: Option<Uuid>,
    mention: Option<String>,
    project: Option<String>,
    since: Option<i64>,
    limit: Option<i64>,
}

async fn board_read(state: &AppState, args: Value) -> Result<Value, HubError> {
    let input: BoardReadArgs = parse_args(args)?;
    let project = resolve_project(state, input.project);
    let limit = input.limit.unwrap_or(50).clamp(1, 200);
    let messages = state
        .store
        .messages_for(
            &project,
            input.since,
            input.task_id,
            input.mention.as_deref(),
            None,
            limit,
        )
        .await?;
    Ok(json!({ "project": project, "messages": messages }))
}

#[derive(Deserialize)]
struct BoardPostArgs {
    project: Option<String>,
    body: String,
    kind: Option<String>,
    task_id: Option<String>,
    mentions: Option<Vec<String>>,
}

async fn board_post(state: &AppState, auth: &AuthUser, args: Value) -> Result<Value, HubError> {
    let input: BoardPostArgs = parse_args(args)?;
    let project = resolve_project(state, input.project);
    if input.body.trim().is_empty() {
        return Err(HubError::bad_request("body must not be empty"));
    }

    let kind = match input.kind {
        Some(ref k) => parse_message_kind(k)?,
        None => MessageKind::Note,
    };
    let task_id = parse_optional_uuid(input.task_id, "task_id")?;
    let body = scrub_secrets(&input.body);

    let msg = state
        .store
        .post_message(
            &project,
            NewMessage {
                task_id,
                author: auth.actor.clone(),
                client_ai: auth.client_ai.clone(),
                kind,
                body,
                mentions: input.mentions.unwrap_or_default(),
            },
        )
        .await?;

    let _ = state.events.send(HubEvent::MessagePosted(msg.clone()));
    state
        .store
        .audit(
            &auth.actor,
            &auth.client_ai,
            "board_post",
            &format!("{project}:{}", msg.seq),
        )
        .await?;

    to_json(msg)
}

#[derive(Deserialize)]
struct TaskListArgs {
    project: Option<String>,
    status: Option<String>,
}

async fn task_list(state: &AppState, args: Value) -> Result<Value, HubError> {
    let input: TaskListArgs = parse_args(args)?;
    let project = resolve_project(state, input.project);
    let status = match input.status {
        Some(ref s) => Some(parse_task_status(s)?),
        None => None,
    };
    let tasks = state.store.list_tasks(&project, status).await?;
    Ok(json!({ "project": project, "tasks": tasks }))
}

#[derive(Deserialize)]
struct TaskUpsertArgs {
    session_id: Option<Uuid>,
    parent_id: Option<Uuid>,
    id: Option<String>,
    project: Option<String>,
    title: Option<String>,
    status: Option<String>,
    owner: Option<String>,
    branch: Option<String>,
    pr_url: Option<String>,
}

async fn task_upsert(state: &AppState, auth: &AuthUser, args: Value) -> Result<Value, HubError> {
    let input: TaskUpsertArgs = parse_args(args)?;
    let status = match input.status {
        Some(ref s) => Some(parse_task_status(s)?),
        None => None,
    };

    if let Some(id_raw) = input.id {
        let id = Uuid::parse_str(id_raw.trim())
            .map_err(|e| HubError::bad_request(format!("invalid id UUID: {e}")))?;
        let patch = PatchTask {
            actor: Some(auth.actor.clone()),
            session_id: input.session_id,
            title: input.title.map(|v| scrub_secrets(&v)),
            status,
            owner: input.owner.map(|s| (!s.trim().is_empty()).then_some(s)),
            branch: input.branch.map(|s| (!s.trim().is_empty()).then_some(s)),
            pr_url: input.pr_url.map(|s| (!s.trim().is_empty()).then_some(s)),
            tg_topic_id: None,
        };
        let task = state.store.patch_task(id, patch).await?;
        let _ = state.events.send(HubEvent::TaskChanged(task.clone()));
        state
            .store
            .audit(
                &auth.actor,
                &auth.client_ai,
                "task_update",
                &task.id.to_string(),
            )
            .await?;
        return to_json(task);
    }

    let project = resolve_project(state, input.project);
    let title = input
        .title
        .map(|t| t.trim().to_string())
        .filter(|t| !t.is_empty())
        .ok_or_else(|| HubError::bad_request("title is required when creating a task"))?;

    let branch = input
        .branch
        .map(|b| b.trim().to_string())
        .filter(|b| !b.is_empty());

    if let Some(ref b) = branch {
        let existing = state.store.list_tasks(&project, None).await?;
        if let Some(conflict) = existing
            .into_iter()
            .find(|t| t.status != TaskStatus::Done && t.branch.as_deref() == Some(b.as_str()))
        {
            return Err(HubError::conflict(format!(
                "active task '{}' already uses branch '{}'",
                conflict.id, b
            )));
        }
    }

    let task = state
        .store
        .create_task(
            &project,
            NewTask {
                parent_id: input.parent_id,
                title: scrub_secrets(&title),
                status,
                owner: input.owner.filter(|s| !s.trim().is_empty()),
                branch,
                pr_url: input.pr_url.filter(|s| !s.trim().is_empty()),
                tg_topic_id: None,
            },
        )
        .await?;

    let _ = state.events.send(HubEvent::TaskChanged(task.clone()));
    state
        .store
        .audit(
            &auth.actor,
            &auth.client_ai,
            "task_create",
            &task.id.to_string(),
        )
        .await?;
    to_json(task)
}

#[derive(Deserialize)]
struct ClaimAcquireArgs {
    session_id: Option<Uuid>,
    renew_id: Option<Uuid>,
    project: Option<String>,
    path_pattern: String,
    task_id: Option<String>,
    reason: Option<String>,
    ttl_secs: Option<i64>,
}

async fn claim_acquire(state: &AppState, auth: &AuthUser, args: Value) -> Result<Value, HubError> {
    let input: ClaimAcquireArgs = parse_args(args)?;
    let project = resolve_project(state, input.project);
    let path_pattern = input.path_pattern.trim().to_string();
    if path_pattern.is_empty() {
        return Err(HubError::bad_request("path_pattern must not be empty"));
    }

    let task_id = parse_optional_uuid(input.task_id, "task_id")?;
    let ttl_secs = input
        .ttl_secs
        .unwrap_or(if input.session_id.is_some() {
            600
        } else {
            state.config.claim_default_ttl_secs as i64
        })
        .clamp(60, 86_400);

    let claim = state
        .store
        .acquire_claim(
            &project,
            NewClaim {
                session_id: input.session_id,
                renew_id: input.renew_id,
                path_pattern,
                owner: auth.actor.clone(),
                task_id,
                reason: scrub_secrets(&input.reason.unwrap_or_default()),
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
            "claim_acquire",
            &claim.id.to_string(),
        )
        .await?;
    to_json(claim)
}

#[derive(Deserialize)]
struct ClaimReleaseArgs {
    session_id: Option<Uuid>,
    id: String,
}

async fn claim_release(state: &AppState, auth: &AuthUser, args: Value) -> Result<Value, HubError> {
    let input: ClaimReleaseArgs = parse_args(args)?;
    let id = Uuid::parse_str(input.id.trim())
        .map_err(|e| HubError::bad_request(format!("invalid id UUID: {e}")))?;

    let claim = state
        .store
        .release_claim(id, &auth.actor, auth.role, input.session_id)
        .await?;

    let _ = state.events.send(HubEvent::ClaimReleased {
        id: claim.id,
        actor: auth.actor.clone(),
    });
    state
        .store
        .audit(
            &auth.actor,
            &auth.client_ai,
            "claim_release",
            &claim.id.to_string(),
        )
        .await?;
    to_json(claim)
}

#[derive(Deserialize)]
struct HandoffSyncArgs {
    session_id: Option<Uuid>,
    mode: String,
    project: Option<String>,
    task_id: Option<String>,
    branch: Option<String>,
    worktree: Option<String>,
    summary: Option<String>,
    next_steps: Option<String>,
    touched_files: Option<Vec<String>>,
    open_risks: Option<String>,
    resume_prompt: Option<String>,
}

async fn handoff_sync(state: &AppState, auth: &AuthUser, args: Value) -> Result<Value, HubError> {
    let input: HandoffSyncArgs = parse_args(args)?;
    let project = resolve_project(state, input.project);

    match input.mode.trim() {
        "get" => {
            let task_id = parse_optional_uuid(input.task_id, "task_id")?;
            let handoff = state.store.find_handoff(&project, task_id).await?;
            Ok(json!({ "project": project, "handoff": handoff }))
        }
        "save" => {
            let summary_raw = input
                .summary
                .filter(|s| !s.trim().is_empty())
                .ok_or_else(|| HubError::bad_request("summary is required when mode is 'save'"))?;
            let task_id = parse_optional_uuid(input.task_id, "task_id")?;

            let handoff = state
                .store
                .save_handoff(
                    &project,
                    NewHandoff {
                        session_id: input.session_id,
                        task_id,
                        author: auth.actor.clone(),
                        client_ai: auth.client_ai.clone(),
                        branch: input.branch.filter(|s| !s.trim().is_empty()),
                        worktree: input.worktree.filter(|s| !s.trim().is_empty()),
                        summary: scrub_secrets(&summary_raw),
                        next_steps: scrub_secrets(&input.next_steps.unwrap_or_default()),
                        touched_files: input.touched_files.unwrap_or_default(),
                        open_risks: scrub_secrets(&input.open_risks.unwrap_or_default()),
                        resume_prompt: scrub_secrets(&input.resume_prompt.unwrap_or_default()),
                    },
                )
                .await?;

            let _ = state.events.send(HubEvent::HandoffSaved(handoff.clone()));
            state
                .store
                .audit(
                    &auth.actor,
                    &auth.client_ai,
                    "handoff_save",
                    &handoff.id.to_string(),
                )
                .await?;
            to_json(handoff)
        }
        other => Err(HubError::bad_request(format!(
            "invalid mode '{other}': expected 'get' or 'save'"
        ))),
    }
}
