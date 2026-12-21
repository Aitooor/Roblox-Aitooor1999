pub mod auth;
pub mod board;
pub mod claims;
pub mod handoffs;
pub mod providers;
pub mod tasks;

use async_trait::async_trait;
use sqlx::postgres::PgPoolOptions;
use sqlx::PgPool;
use uuid::Uuid;

use crate::domain::models::{
    AuditRecord, AuthIdentity, Claim, Handoff, HubError, IdeaVote, Message, NewClaim, NewHandoff,
    NewMessage, NewProviderProfile, NewTask, Overview, PatchProviderProfile, PatchTask, Project,
    ProviderProfile, Role, SearchResult, Task, TaskStatus, TokenRecord,
};
use crate::events::HubEvent;
use crate::store::HubStore;

#[derive(Clone)]
pub struct PgStore {
    pub(crate) pool: PgPool,
}

impl PgStore {
    pub fn from_pool(pool: PgPool) -> Self {
        Self { pool }
    }

    pub async fn connect_and_migrate(database_url: &str) -> Result<Self, HubError> {
        let pool = PgPoolOptions::new()
            .max_connections(10)
            .connect(database_url)
            .await
            .map_err(map_sqlx_err)?;

        sqlx::migrate!("./migrations")
            .run(&pool)
            .await
            .map_err(|e| HubError::internal(format!("migration failed: {e}")))?;

        Ok(Self { pool })
    }

    pub(crate) async fn notify_event(&self, event: &HubEvent) -> Result<(), HubError> {
        let payload = serde_json::to_string(event)
            .map_err(|e| HubError::internal(format!("failed to serialize event: {e}")))?;
        sqlx::query("SELECT pg_notify('hub_events', $1)")
            .bind(payload)
            .execute(&self.pool)
            .await
            .map_err(map_sqlx_err)?;
        Ok(())
    }
}

pub(crate) fn map_sqlx_err(err: sqlx::Error) -> HubError {
    match err {
        sqlx::Error::RowNotFound => HubError::not_found("record not found"),
        sqlx::Error::Database(db_err) => {
            if matches!(db_err.code().as_deref(), Some("23505" | "23503")) {
                HubError::conflict(db_err.message().to_string())
            } else {
                HubError::internal(db_err.message().to_string())
            }
        }
        other => HubError::internal(other.to_string()),
    }
}

#[async_trait]
impl HubStore for PgStore {
    async fn ensure_project(&self, slug: &str) -> Result<Project, HubError> {
        board::ensure_project(&self.pool, slug).await
    }

    async fn overview(&self, project_slug: &str) -> Result<Overview, HubError> {
        board::overview(&self.pool, project_slug).await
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
        board::messages_for(&self.pool, project_slug, since, task_id, mention, kind, limit).await
    }

    async fn post_message(&self, project_slug: &str, msg: NewMessage) -> Result<Message, HubError> {
        let created = board::post_message(&self.pool, project_slug, msg).await?;
        let _ = self
            .notify_event(&HubEvent::MessagePosted(created.clone()))
            .await;
        Ok(created)
    }

    async fn update_message_body(&self, seq: i64, body: &str) -> Result<Message, HubError> {
        board::update_message_body(&self.pool, seq, body).await
    }

    async fn delete_message(&self, seq: i64) -> Result<(), HubError> {
        board::delete_message(&self.pool, seq).await
    }

    async fn list_tasks(
        &self,
        project_slug: &str,
        status: Option<TaskStatus>,
    ) -> Result<Vec<Task>, HubError> {
        tasks::list_tasks(&self.pool, project_slug, status).await
    }

    async fn get_task(&self, id: Uuid) -> Result<Task, HubError> {
        tasks::get_task(&self.pool, id).await
    }

    async fn create_task(&self, project_slug: &str, input: NewTask) -> Result<Task, HubError> {
        let created = tasks::create_task(&self.pool, project_slug, input).await?;
        let _ = self
            .notify_event(&HubEvent::TaskChanged(created.clone()))
            .await;
        Ok(created)
    }

    async fn patch_task(&self, id: Uuid, patch: PatchTask) -> Result<Task, HubError> {
        let updated = tasks::patch_task(&self.pool, id, patch).await?;
        let _ = self
            .notify_event(&HubEvent::TaskChanged(updated.clone()))
            .await;
        Ok(updated)
    }

    async fn delete_task(&self, id: Uuid) -> Result<(), HubError> {
        tasks::delete_task(&self.pool, id).await
    }

    async fn list_claims(&self, project_slug: &str) -> Result<Vec<Claim>, HubError> {
        claims::list_claims(&self.pool, project_slug).await
    }

    async fn acquire_claim(&self, project_slug: &str, input: NewClaim) -> Result<Claim, HubError> {
        let claim = claims::acquire_claim(&self.pool, project_slug, input).await?;
        let _ = self
            .notify_event(&HubEvent::ClaimAcquired(claim.clone()))
            .await;
        Ok(claim)
    }

    async fn release_claim(
        &self,
        id: Uuid,
        actor: &str,
        role: Role,
        session_id: Option<Uuid>,
    ) -> Result<Claim, HubError> {
        let claim = claims::release_claim(&self.pool, id, actor, role, session_id).await?;
        let _ = self
            .notify_event(&HubEvent::ClaimReleased {
                id: claim.id,
                actor: actor.to_string(),
            })
            .await;
        Ok(claim)
    }

    async fn find_handoff(
        &self,
        project_slug: &str,
        task_id: Option<Uuid>,
    ) -> Result<Option<Handoff>, HubError> {
        handoffs::latest_handoff(&self.pool, project_slug, task_id).await
    }

    async fn save_handoff(
        &self,
        project_slug: &str,
        input: NewHandoff,
    ) -> Result<Handoff, HubError> {
        let handoff = handoffs::save_handoff(&self.pool, project_slug, input).await?;
        let _ = self
            .notify_event(&HubEvent::HandoffSaved(handoff.clone()))
            .await;
        Ok(handoff)
    }

    async fn list_providers(&self, owner: Option<&str>) -> Result<Vec<ProviderProfile>, HubError> {
        providers::list_providers(&self.pool, owner).await
    }

    async fn upsert_provider(
        &self,
        input: NewProviderProfile,
    ) -> Result<ProviderProfile, HubError> {
        providers::upsert_provider(&self.pool, input).await
    }

    async fn patch_provider(
        &self,
        id: Uuid,
        actor: &str,
        role: Role,
        patch: PatchProviderProfile,
    ) -> Result<ProviderProfile, HubError> {
        providers::patch_provider(&self.pool, id, actor, role, patch).await
    }

    async fn create_token(
        &self,
        actor: &str,
        role: Role,
        label: &str,
    ) -> Result<(TokenRecord, String), HubError> {
        auth::create_token(&self.pool, actor, role, label).await
    }

    async fn revoke_actor_tokens(&self, actor: &str) -> Result<u64, HubError> {
        auth::revoke_actor_tokens(&self.pool, actor).await
    }

    async fn authenticate_token(&self, raw: &str) -> Result<AuthIdentity, HubError> {
        auth::authenticate_token(&self.pool, raw).await
    }

    async fn audit(
        &self,
        actor: &str,
        client_ai: &str,
        action: &str,
        target: &str,
    ) -> Result<(), HubError> {
        auth::audit(&self.pool, actor, client_ai, action, target).await
    }

    async fn list_audit(&self, limit: i64) -> Result<Vec<AuditRecord>, HubError> {
        auth::list_audit(&self.pool, limit).await
    }

    async fn search(
        &self,
        project_slug: &str,
        query: &str,
        limit: i64,
    ) -> Result<SearchResult, HubError> {
        board::search(&self.pool, project_slug, query, limit).await
    }

    async fn toggle_idea_vote(
        &self,
        message_seq: i64,
        voter: &str,
        value: i16,
    ) -> Result<Vec<IdeaVote>, HubError> {
        board::toggle_idea_vote(&self.pool, message_seq, voter, value).await
    }

    async fn votes_for(&self, ids: &[i64]) -> Result<Vec<IdeaVote>, HubError> {
        board::votes_for(&self.pool, ids).await
    }
}
