use std::collections::HashMap;

use async_trait::async_trait;
use chrono::{Duration, Utc};
use tokio::sync::RwLock;
use uuid::Uuid;

use crate::auth::tokens::{can_release_claim, generate_token, hash_token};
use crate::domain::models::{
    AuditRecord, AuthIdentity, Claim, Handoff, HubError, IdeaVote, Message, NewClaim, NewHandoff,
    NewMessage, NewProviderProfile, NewTask, Overview, PatchProviderProfile, PatchTask, Project,
    ProviderProfile, ProviderStatus, Role, SearchResult, Task, TaskStatus, TokenRecord,
};
use crate::domain::paths::{check_claim, normalize_path};
use crate::store::HubStore;

#[derive(Debug, Clone)]
struct StoredToken {
    record: TokenRecord,
    token_hash: String,
}

#[derive(Debug, Clone)]
struct AuditEntry {
    id: i64,
    actor: String,
    client_ai: String,
    action: String,
    target: String,
    created_at: chrono::DateTime<Utc>,
}

#[derive(Debug, Default)]
struct MemoryState {
    projects: HashMap<String, Project>,
    tasks: Vec<Task>,
    messages: Vec<Message>,
    next_seq: i64,
    claims: Vec<Claim>,
    handoffs: Vec<Handoff>,
    providers: Vec<ProviderProfile>,
    tokens: Vec<StoredToken>,
    audits: Vec<AuditEntry>,
    idea_votes: Vec<IdeaVote>,
}

pub struct MemoryStore {
    state: RwLock<MemoryState>,
}

impl Default for MemoryStore {
    fn default() -> Self {
        Self::new()
    }
}

impl MemoryStore {
    pub fn new() -> Self {
        let mut projects = HashMap::new();
        let default_project = Project {
            id: Uuid::parse_str("00000000-0000-4000-8000-000000000001").unwrap(),
            slug: "roblox".to_string(),
            repo: "Aitooor/Roblox".to_string(),
            default_branch: "main".to_string(),
            created_at: Utc::now(),
        };
        projects.insert(default_project.slug.clone(), default_project);

        Self {
            state: RwLock::new(MemoryState {
                projects,
                next_seq: 1,
                ..Default::default()
            }),
        }
    }

    fn ensure_project_locked(state: &MemoryState, slug: &str) -> Result<Project, HubError> {
        state
            .projects
            .get(slug)
            .cloned()
            .ok_or_else(|| HubError::forbidden("only Aitooor/Roblox is supported"))
    }
}

#[async_trait]
impl HubStore for MemoryStore {
    async fn ensure_project(&self, slug: &str) -> Result<Project, HubError> {
        let state = self.state.read().await;
        Self::ensure_project_locked(&state, slug)
    }

    async fn overview(&self, project_slug: &str) -> Result<Overview, HubError> {
        let state = self.state.read().await;
        let project = Self::ensure_project_locked(&state, project_slug)?;
        let now = Utc::now();

        let tasks = state
            .tasks
            .iter()
            .filter(|t| t.project_id == project.id)
            .cloned()
            .collect();
        let active_claims = state
            .claims
            .iter()
            .filter(|c| c.project_id == project.id && c.expires_at > now)
            .cloned()
            .collect();
        let mut recent_messages: Vec<Message> = state
            .messages
            .iter()
            .filter(|m| m.project_id == project.id)
            .cloned()
            .collect();
        if recent_messages.len() > 20 {
            recent_messages = recent_messages.split_off(recent_messages.len() - 20);
        }
        let latest_handoff = state
            .handoffs
            .iter()
            .rev()
            .find(|h| h.project_id == project.id)
            .cloned();

        Ok(Overview {
            project,
            tasks,
            active_claims,
            recent_messages,
            latest_handoff,
        })
    }

    async fn messages_for(
        &self,
        project_slug: &str,
        since: Option<i64>,
        task_id: Option<Uuid>,
        mention: Option<&str>,
        kind: Option<&str>,
        limit: i64,
    ) -> Result<Vec<Message>, HubError> {
        let state = self.state.read().await;
        let project = Self::ensure_project_locked(&state, project_slug)?;
        let since_seq = since.unwrap_or(0);
        let max_cap = if kind.is_some() { 500 } else { 200 };
        let cap = limit.clamp(1, max_cap) as usize;

        let matching = state.messages.iter().filter(|m| {
            m.project_id == project.id
                && m.seq > since_seq
                && task_id.is_none_or(|id| m.task_id == Some(id))
                && mention.is_none_or(|a| m.mentions.iter().any(|v| v == a))
                && kind.is_none_or(|k| m.kind.as_str() == k)
        });
        if since.is_none() {
            let mut msgs: Vec<_> = matching.rev().take(cap).cloned().collect();
            msgs.reverse();
            Ok(msgs)
        } else {
            Ok(matching.take(cap).cloned().collect())
        }
    }

    async fn post_message(&self, project_slug: &str, msg: NewMessage) -> Result<Message, HubError> {
        if msg.body.trim().is_empty() {
            return Err(HubError::bad_request("message body cannot be empty"));
        }
        let mut state = self.state.write().await;
        let project = Self::ensure_project_locked(&state, project_slug)?;
        let seq = state.next_seq;
        state.next_seq += 1;

        let item = Message {
            seq,
            project_id: project.id,
            task_id: msg.task_id,
            author: msg.author,
            client_ai: msg.client_ai,
            kind: msg.kind,
            body: msg.body,
            mentions: msg.mentions,
            created_at: Utc::now(),
        };
        state.messages.push(item.clone());
        Ok(item)
    }

    async fn update_message_body(&self, seq: i64, body: &str) -> Result<Message, HubError> {
        if body.trim().is_empty() {
            return Err(HubError::bad_request("message body cannot be empty"));
        }
        let mut state = self.state.write().await;
        let msg = state
            .messages
            .iter_mut()
            .find(|m| m.seq == seq)
            .ok_or_else(|| HubError::not_found("message not found"))?;
        msg.body = body.to_string();
        Ok(msg.clone())
    }

    async fn delete_message(&self, seq: i64) -> Result<(), HubError> {
        let mut state = self.state.write().await;
        let before = state.messages.len();
        state.messages.retain(|m| m.seq != seq);
        if state.messages.len() == before {
            return Err(HubError::not_found("message not found"));
        }
        state.idea_votes.retain(|v| v.message_seq != seq);
        Ok(())
    }

    async fn list_tasks(
        &self,
        project_slug: &str,
        status: Option<TaskStatus>,
    ) -> Result<Vec<Task>, HubError> {
        let state = self.state.read().await;
        let project = Self::ensure_project_locked(&state, project_slug)?;
        let tasks = state
            .tasks
            .iter()
            .filter(|t| t.project_id == project.id && status.is_none_or(|s| t.status == s))
            .cloned()
            .collect();
        Ok(tasks)
    }

    async fn get_task(&self, id: Uuid) -> Result<Task, HubError> {
        let state = self.state.read().await;
        state
            .tasks
            .iter()
            .find(|t| t.id == id)
            .cloned()
            .ok_or_else(|| HubError::not_found("task not found"))
    }

    async fn create_task(&self, project_slug: &str, input: NewTask) -> Result<Task, HubError> {
        if input.title.trim().is_empty() {
            return Err(HubError::bad_request("task title cannot be empty"));
        }
        let mut state = self.state.write().await;
        let project = Self::ensure_project_locked(&state, project_slug)?;
        let now = Utc::now();
        if input
            .parent_id
            .is_some_and(|id| !state.tasks.iter().any(|t| t.id == id))
        {
            return Err(HubError::not_found("parent not found"));
        }
        let task = Task {
            parent_id: input.parent_id,
            id: Uuid::new_v4(),
            project_id: project.id,
            title: input.title,
            status: input.status.unwrap_or(TaskStatus::Todo),
            owner: input.owner,
            branch: input.branch,
            pr_url: input.pr_url,
            tg_topic_id: input.tg_topic_id,
            created_at: now,
            updated_at: now,
        };
        check_branch(&state.tasks, &task)?;
        state.tasks.push(task.clone());
        Ok(task)
    }

    async fn patch_task(&self, id: Uuid, patch: PatchTask) -> Result<Task, HubError> {
        let mut state = self.state.write().await;
        crate::domain::paths::check_reservation(
            state.claims.iter().filter(|c| c.expires_at > Utc::now()),
            id,
            patch.actor.as_deref(),
            patch.session_id,
        )?;
        let mut task = state
            .tasks
            .iter()
            .find(|t| t.id == id)
            .cloned()
            .ok_or_else(|| HubError::not_found("task not found"))?;

        if let Some(title) = patch.title {
            if title.trim().is_empty() {
                return Err(HubError::bad_request("task title cannot be empty"));
            }
            task.title = title;
        }
        if let Some(status) = patch.status {
            task.status = status;
        }
        if let Some(owner) = patch.owner {
            task.owner = owner;
        }
        if let Some(branch) = patch.branch {
            task.branch = branch;
        }
        if let Some(pr_url) = patch.pr_url {
            task.pr_url = pr_url;
        }
        if let Some(tg_topic_id) = patch.tg_topic_id {
            task.tg_topic_id = tg_topic_id;
        }
        check_branch(&state.tasks, &task)?;
        task.updated_at = Utc::now();
        *state.tasks.iter_mut().find(|t| t.id == id).unwrap() = task.clone();
        Ok(task.clone())
    }

    async fn delete_task(&self, id: Uuid) -> Result<(), HubError> {
        let mut state = self.state.write().await;
        if state.tasks.iter().any(|t| t.parent_id == Some(id))
            || state
                .claims
                .iter()
                .any(|c| c.task_id == Some(id) && c.expires_at > Utc::now())
        {
            return Err(HubError::conflict("task has children or active claims"));
        }
        let before = state.tasks.len();
        state.tasks.retain(|t| t.id != id);
        for m in &mut state.messages {
            if m.task_id == Some(id) {
                m.task_id = None;
            }
        }
        for h in &mut state.handoffs {
            if h.task_id == Some(id) {
                h.task_id = None;
            }
        }
        if state.tasks.len() == before {
            return Err(HubError::not_found("task not found"));
        }
        Ok(())
    }

    async fn list_claims(&self, project_slug: &str) -> Result<Vec<Claim>, HubError> {
        let state = self.state.read().await;
        let project = Self::ensure_project_locked(&state, project_slug)?;
        let now = Utc::now();
        Ok(state
            .claims
            .iter()
            .filter(|c| c.project_id == project.id && c.expires_at > now)
            .cloned()
            .collect())
    }

    async fn acquire_claim(&self, project_slug: &str, input: NewClaim) -> Result<Claim, HubError> {
        if !(1..=86400).contains(&input.ttl_secs) {
            return Err(HubError::bad_request("ttl_secs must be positive"));
        }
        let norm = normalize_path(&input.path_pattern)?;
        let now = Utc::now();
        let expires_at = now + Duration::seconds(input.ttl_secs);

        let mut state = self.state.write().await;
        let project = Self::ensure_project_locked(&state, project_slug)?;
        state.claims.retain(|c| c.expires_at > now);

        check_claim(
            state.claims.iter().filter(|c| c.project_id == project.id),
            &norm,
            &input,
        )?;

        if let Some(existing) = state
            .claims
            .iter_mut()
            .find(|c| Some(c.id) == input.renew_id)
        {
            existing.expires_at = expires_at;
            existing.reason = input.reason;
            existing.task_id = input.task_id;
            return Ok(existing.clone());
        }

        if input
            .task_id
            .is_some_and(|id| !state.tasks.iter().any(|t| t.id == id))
        {
            return Err(HubError::not_found("task not found"));
        }
        let claim = Claim {
            session_id: input.session_id,
            id: Uuid::new_v4(),
            project_id: project.id,
            path_pattern: norm,
            owner: input.owner,
            task_id: input.task_id,
            reason: input.reason,
            expires_at,
            created_at: now,
        };
        state.claims.push(claim.clone());
        Ok(claim)
    }

    async fn release_claim(
        &self,
        id: Uuid,
        actor: &str,
        role: Role,
        session_id: Option<Uuid>,
    ) -> Result<Claim, HubError> {
        let mut state = self.state.write().await;
        let pos = state
            .claims
            .iter()
            .position(|c| c.id == id)
            .ok_or_else(|| HubError::not_found("claim not found"))?;
        crate::domain::paths::authorize_path(actor, &state.claims[pos].path_pattern)?;
        if state.claims[pos].session_id != session_id
            || !can_release_claim(role, actor, &state.claims[pos].owner)
        {
            return Err(HubError::forbidden("cannot release another actor's claim"));
        }
        Ok(state.claims.remove(pos))
    }

    async fn find_handoff(
        &self,
        project_slug: &str,
        task_id: Option<Uuid>,
    ) -> Result<Option<Handoff>, HubError> {
        let state = self.state.read().await;
        let project = Self::ensure_project_locked(&state, project_slug)?;
        Ok(state
            .handoffs
            .iter()
            .rev()
            .find(|h| h.project_id == project.id && task_id.is_none_or(|id| h.task_id == Some(id)))
            .cloned())
    }

    async fn save_handoff(
        &self,
        project_slug: &str,
        input: NewHandoff,
    ) -> Result<Handoff, HubError> {
        if input.summary.trim().is_empty() {
            return Err(HubError::bad_request("handoff summary cannot be empty"));
        }
        let mut state = self.state.write().await;
        let project = Self::ensure_project_locked(&state, project_slug)?;
        if let Some(id) = input.task_id {
            crate::domain::paths::check_reservation(
                state.claims.iter().filter(|c| c.expires_at > Utc::now()),
                id,
                Some(&input.author),
                input.session_id,
            )?;
        }
        let handoff = Handoff {
            id: Uuid::new_v4(),
            project_id: project.id,
            task_id: input.task_id,
            author: input.author,
            client_ai: input.client_ai,
            branch: input.branch,
            worktree: input.worktree,
            summary: input.summary,
            next_steps: input.next_steps,
            touched_files: input.touched_files,
            open_risks: input.open_risks,
            resume_prompt: input.resume_prompt,
            created_at: Utc::now(),
        };
        state.handoffs.push(handoff.clone());
        Ok(handoff)
    }

    async fn list_providers(&self, owner: Option<&str>) -> Result<Vec<ProviderProfile>, HubError> {
        let state = self.state.read().await;
        let mut out: Vec<ProviderProfile> = state
            .providers
            .iter()
            .filter(|p| owner.is_none_or(|o| p.owner == o))
            .cloned()
            .collect();
        out.sort_by_key(|p| p.priority);
        Ok(out)
    }

    async fn upsert_provider(
        &self,
        input: NewProviderProfile,
    ) -> Result<ProviderProfile, HubError> {
        let mut state = self.state.write().await;
        let now = Utc::now();
        if let Some(existing) = state.providers.iter_mut().find(|p| {
            p.owner == input.owner && p.provider == input.provider && p.label == input.label
        }) {
            existing.env_key_name = input.env_key_name;
            existing.status = input.status.unwrap_or(existing.status);
            existing.cooldown_until = input.cooldown_until;
            if let Some(prio) = input.priority {
                existing.priority = prio;
            }
            existing.updated_at = now;
            return Ok(existing.clone());
        }

        let profile = ProviderProfile {
            id: Uuid::new_v4(),
            owner: input.owner,
            provider: input.provider,
            label: input.label,
            env_key_name: input.env_key_name,
            status: input.status.unwrap_or(ProviderStatus::Active),
            cooldown_until: input.cooldown_until,
            priority: input.priority.unwrap_or(100),
            updated_at: now,
        };
        state.providers.push(profile.clone());
        Ok(profile)
    }

    async fn patch_provider(
        &self,
        id: Uuid,
        actor: &str,
        role: Role,
        patch: PatchProviderProfile,
    ) -> Result<ProviderProfile, HubError> {
        let mut state = self.state.write().await;
        let profile = state
            .providers
            .iter_mut()
            .find(|p| p.id == id)
            .ok_or_else(|| HubError::not_found("provider profile not found"))?;
        if role != Role::Admin && profile.owner != actor {
            return Err(HubError::forbidden(
                "cannot modify another actor's provider",
            ));
        }
        if let Some(status) = patch.status {
            profile.status = status;
        }
        if let Some(cooldown_until) = patch.cooldown_until {
            profile.cooldown_until = cooldown_until;
        }
        if let Some(priority) = patch.priority {
            profile.priority = priority;
        }
        if let Some(env_key_name) = patch.env_key_name {
            profile.env_key_name = env_key_name;
        }
        profile.updated_at = Utc::now();
        Ok(profile.clone())
    }

    async fn create_token(
        &self,
        actor: &str,
        role: Role,
        label: &str,
    ) -> Result<(TokenRecord, String), HubError> {
        let raw = generate_token();
        let token_hash = hash_token(&raw);
        let record = TokenRecord {
            id: Uuid::new_v4(),
            actor: actor.to_string(),
            role,
            label: label.to_string(),
            created_at: Utc::now(),
            revoked_at: None,
        };
        let mut state = self.state.write().await;
        state.tokens.push(StoredToken {
            record: record.clone(),
            token_hash,
        });
        Ok((record, raw))
    }

    async fn revoke_actor_tokens(&self, actor: &str) -> Result<u64, HubError> {
        let mut state = self.state.write().await;
        let now = Utc::now();
        let mut count = 0;
        for t in &mut state.tokens {
            if t.record.actor == actor && t.record.revoked_at.is_none() {
                t.record.revoked_at = Some(now);
                count += 1;
            }
        }
        Ok(count)
    }

    async fn authenticate_token(&self, raw: &str) -> Result<AuthIdentity, HubError> {
        let hashed = hash_token(raw);
        let state = self.state.read().await;
        let stored = state
            .tokens
            .iter()
            .find(|t| t.record.revoked_at.is_none() && t.token_hash == hashed)
            .ok_or_else(|| HubError::unauthorized("invalid or revoked token"))?;

        Ok(AuthIdentity {
            token_id: stored.record.id,
            actor: stored.record.actor.clone(),
            role: stored.record.role,
        })
    }

    async fn audit(
        &self,
        actor: &str,
        client_ai: &str,
        action: &str,
        target: &str,
    ) -> Result<(), HubError> {
        let mut state = self.state.write().await;
        let id = (state.audits.len() as i64) + 1;
        state.audits.push(AuditEntry {
            id,
            actor: actor.to_string(),
            client_ai: client_ai.to_string(),
            action: action.to_string(),
            target: target.to_string(),
            created_at: Utc::now(),
        });
        Ok(())
    }

    async fn list_audit(&self, limit: i64) -> Result<Vec<AuditRecord>, HubError> {
        let state = self.state.read().await;
        let cap = limit.clamp(1, 200) as usize;
        Ok(state
            .audits
            .iter()
            .rev()
            .take(cap)
            .map(|a| AuditRecord {
                id: a.id,
                actor: a.actor.clone(),
                client_ai: a.client_ai.clone(),
                action: a.action.clone(),
                target: a.target.clone(),
                created_at: a.created_at,
            })
            .collect())
    }

    async fn search(
        &self,
        project_slug: &str,
        query: &str,
        limit: i64,
    ) -> Result<SearchResult, HubError> {
        let q = query.trim().to_ascii_lowercase();
        if q.is_empty() {
            return Ok(SearchResult {
                tasks: Vec::new(),
                messages: Vec::new(),
            });
        }
        let state = self.state.read().await;
        let project = Self::ensure_project_locked(&state, project_slug)?;
        let cap = limit.clamp(1, 50) as usize;
        let tasks = state
            .tasks
            .iter()
            .filter(|t| t.project_id == project.id && t.title.to_ascii_lowercase().contains(&q))
            .take(cap)
            .cloned()
            .collect();
        let messages = state
            .messages
            .iter()
            .rev()
            .filter(|m| m.project_id == project.id && m.body.to_ascii_lowercase().contains(&q))
            .take(cap)
            .cloned()
            .collect();
        Ok(SearchResult { tasks, messages })
    }

    async fn toggle_idea_vote(
        &self,
        message_seq: i64,
        voter: &str,
        value: i16,
    ) -> Result<Vec<IdeaVote>, HubError> {
        let mut state = self.state.write().await;
        if !state.messages.iter().any(|m| m.seq == message_seq) {
            return Err(HubError::not_found("message not found"));
        }
        if let Some(pos) = state
            .idea_votes
            .iter()
            .position(|v| v.message_seq == message_seq && v.voter == voter)
        {
            if state.idea_votes[pos].vote == value {
                state.idea_votes.remove(pos);
            } else {
                state.idea_votes[pos].vote = value;
                state.idea_votes[pos].updated_at = Utc::now();
            }
        } else {
            state.idea_votes.push(IdeaVote {
                message_seq,
                voter: voter.to_string(),
                vote: value,
                updated_at: Utc::now(),
            });
        }
        Ok(state
            .idea_votes
            .iter()
            .filter(|v| v.message_seq == message_seq)
            .cloned()
            .collect())
    }

    async fn votes_for(&self, ids: &[i64]) -> Result<Vec<IdeaVote>, HubError> {
        let state = self.state.read().await;
        Ok(state
            .idea_votes
            .iter()
            .filter(|v| ids.contains(&v.message_seq))
            .cloned()
            .collect())
    }
}

fn check_branch(tasks: &[Task], task: &Task) -> Result<(), HubError> {
    if let Some(branch) = task
        .branch
        .as_deref()
        .map(str::trim)
        .filter(|b| !b.is_empty())
    {
        if task.status != TaskStatus::Done
            && tasks.iter().any(|t| {
                t.id != task.id
                    && t.status != TaskStatus::Done
                    && t.branch.as_deref().map(str::trim) == Some(branch)
            })
        {
            return Err(HubError::conflict("branch already active"));
        }
    }
    Ok(())
}
