pub mod memory;
pub mod pg;

use async_trait::async_trait;
use uuid::Uuid;

use crate::domain::models::{
    AuditRecord, AuthIdentity, Claim, Handoff, HubError, IdeaVote, Message, NewClaim, NewHandoff,
    NewMessage, NewProviderProfile, NewTask, Overview, PatchProviderProfile, PatchTask, Project,
    ProviderProfile, Role, SearchResult, Task, TaskStatus, TokenRecord,
};

#[async_trait]
pub trait HubStore: Send + Sync {
    async fn ensure_project(&self, slug: &str) -> Result<Project, HubError>;
    async fn overview(&self, project_slug: &str) -> Result<Overview, HubError>;

    async fn list_messages(
        &self,
        project_slug: &str,
        since: Option<i64>,
        limit: i64,
    ) -> Result<Vec<Message>, HubError> {
        self.messages_for(project_slug, since, None, None, None, limit)
            .await
    }
    async fn messages_for(
        &self,
        project_slug: &str,
        since: Option<i64>,
        task_id: Option<Uuid>,
        mention: Option<&str>,
        kind: Option<&str>,
        limit: i64,
    ) -> Result<Vec<Message>, HubError>;
    async fn post_message(&self, project_slug: &str, msg: NewMessage) -> Result<Message, HubError>;
    async fn update_message_body(&self, seq: i64, body: &str) -> Result<Message, HubError>;
    async fn delete_message(&self, seq: i64) -> Result<(), HubError>;

    async fn list_tasks(
        &self,
        project_slug: &str,
        status: Option<TaskStatus>,
    ) -> Result<Vec<Task>, HubError>;
    async fn get_task(&self, id: Uuid) -> Result<Task, HubError>;
    async fn create_task(&self, project_slug: &str, input: NewTask) -> Result<Task, HubError>;
    async fn patch_task(&self, id: Uuid, patch: PatchTask) -> Result<Task, HubError>;
    async fn delete_task(&self, id: Uuid) -> Result<(), HubError>;

    async fn list_claims(&self, project_slug: &str) -> Result<Vec<Claim>, HubError>;
    async fn acquire_claim(&self, project_slug: &str, input: NewClaim) -> Result<Claim, HubError>;
    async fn release_claim(
        &self,
        id: Uuid,
        actor: &str,
        role: Role,
        session_id: Option<Uuid>,
    ) -> Result<Claim, HubError>;

    async fn latest_handoff(&self, project_slug: &str) -> Result<Option<Handoff>, HubError> {
        self.find_handoff(project_slug, None).await
    }
    async fn find_handoff(
        &self,
        project_slug: &str,
        task_id: Option<Uuid>,
    ) -> Result<Option<Handoff>, HubError>;
    async fn save_handoff(
        &self,
        project_slug: &str,
        input: NewHandoff,
    ) -> Result<Handoff, HubError>;

    async fn list_providers(&self, owner: Option<&str>) -> Result<Vec<ProviderProfile>, HubError>;
    async fn upsert_provider(&self, input: NewProviderProfile)
        -> Result<ProviderProfile, HubError>;
    async fn patch_provider(
        &self,
        id: Uuid,
        actor: &str,
        role: Role,
        patch: PatchProviderProfile,
    ) -> Result<ProviderProfile, HubError>;

    async fn create_token(
        &self,
        actor: &str,
        role: Role,
        label: &str,
    ) -> Result<(TokenRecord, String), HubError>;
    async fn revoke_actor_tokens(&self, actor: &str) -> Result<u64, HubError>;
    async fn authenticate_token(&self, raw: &str) -> Result<AuthIdentity, HubError>;

    async fn audit(
        &self,
        actor: &str,
        client_ai: &str,
        action: &str,
        target: &str,
    ) -> Result<(), HubError>;
    async fn list_audit(&self, limit: i64) -> Result<Vec<AuditRecord>, HubError>;
    async fn search(
        &self,
        project_slug: &str,
        query: &str,
        limit: i64,
    ) -> Result<SearchResult, HubError>;

    async fn toggle_idea_vote(
        &self,
        message_seq: i64,
        voter: &str,
        value: i16,
    ) -> Result<Vec<IdeaVote>, HubError>;
    async fn list_idea_votes(&self, message_seq: i64) -> Result<Vec<IdeaVote>, HubError> {
        self.votes_for(&[message_seq]).await
    }
    async fn votes_for(&self, ids: &[i64]) -> Result<Vec<IdeaVote>, HubError>;
}
