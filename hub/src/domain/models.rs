use chrono::{DateTime, Utc};
use serde::{Deserialize, Serialize};
use std::fmt;
use uuid::Uuid;

#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "lowercase")]
pub enum Role {
    Admin,
    Member,
}

impl Role {
    pub fn as_str(self) -> &'static str {
        match self {
            Self::Admin => "admin",
            Self::Member => "member",
        }
    }

    pub fn from_db(s: &str) -> Result<Self, HubError> {
        match s {
            "admin" => Ok(Self::Admin),
            "member" => Ok(Self::Member),
            _ => Err(HubError::internal(format!("invalid role: {s}"))),
        }
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "lowercase")]
pub enum TaskStatus {
    Todo,
    Doing,
    Review,
    Blocked,
    Done,
}

impl TaskStatus {
    pub fn as_str(self) -> &'static str {
        match self {
            Self::Todo => "todo",
            Self::Doing => "doing",
            Self::Review => "review",
            Self::Blocked => "blocked",
            Self::Done => "done",
        }
    }

    pub fn from_db(s: &str) -> Result<Self, HubError> {
        match s {
            "todo" => Ok(Self::Todo),
            "doing" => Ok(Self::Doing),
            "review" => Ok(Self::Review),
            "blocked" => Ok(Self::Blocked),
            "done" => Ok(Self::Done),
            _ => Err(HubError::internal(format!("invalid task status: {s}"))),
        }
    }
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "lowercase")]
pub enum MessageKind {
    #[default]
    Note,
    Idea,
    Done,
    Blocked,
    Decision,
    Ci,
}

impl MessageKind {
    pub fn as_str(self) -> &'static str {
        match self {
            Self::Note => "note",
            Self::Idea => "idea",
            Self::Done => "done",
            Self::Blocked => "blocked",
            Self::Decision => "decision",
            Self::Ci => "ci",
        }
    }

    pub fn from_db(s: &str) -> Result<Self, HubError> {
        match s {
            "note" => Ok(Self::Note),
            "idea" => Ok(Self::Idea),
            "done" => Ok(Self::Done),
            "blocked" => Ok(Self::Blocked),
            "decision" => Ok(Self::Decision),
            "ci" => Ok(Self::Ci),
            _ => Err(HubError::internal(format!("invalid message kind: {s}"))),
        }
    }
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "lowercase")]
pub enum ProviderStatus {
    #[default]
    Active,
    Cooldown,
    Disabled,
}

impl ProviderStatus {
    pub fn as_str(self) -> &'static str {
        match self {
            Self::Active => "active",
            Self::Cooldown => "cooldown",
            Self::Disabled => "disabled",
        }
    }

    pub fn from_db(s: &str) -> Result<Self, HubError> {
        match s {
            "active" => Ok(Self::Active),
            "cooldown" => Ok(Self::Cooldown),
            "disabled" => Ok(Self::Disabled),
            _ => Err(HubError::internal(format!("invalid provider status: {s}"))),
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct Project {
    pub id: Uuid,
    pub slug: String,
    pub repo: String,
    pub default_branch: String,
    pub created_at: DateTime<Utc>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct Task {
    pub parent_id: Option<Uuid>,
    pub id: Uuid,
    pub project_id: Uuid,
    pub title: String,
    pub status: TaskStatus,
    pub owner: Option<String>,
    pub branch: Option<String>,
    pub pr_url: Option<String>,
    pub tg_topic_id: Option<i64>,
    pub created_at: DateTime<Utc>,
    pub updated_at: DateTime<Utc>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct Message {
    pub seq: i64,
    pub project_id: Uuid,
    pub task_id: Option<Uuid>,
    pub author: String,
    pub client_ai: String,
    pub kind: MessageKind,
    pub body: String,
    pub mentions: Vec<String>,
    pub created_at: DateTime<Utc>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct Claim {
    pub session_id: Option<Uuid>,
    pub id: Uuid,
    pub project_id: Uuid,
    pub path_pattern: String,
    pub owner: String,
    pub task_id: Option<Uuid>,
    pub reason: String,
    pub expires_at: DateTime<Utc>,
    pub created_at: DateTime<Utc>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct Handoff {
    pub id: Uuid,
    pub project_id: Uuid,
    pub task_id: Option<Uuid>,
    pub author: String,
    pub client_ai: String,
    pub branch: Option<String>,
    pub worktree: Option<String>,
    pub summary: String,
    pub next_steps: String,
    pub touched_files: Vec<String>,
    pub open_risks: String,
    pub resume_prompt: String,
    pub created_at: DateTime<Utc>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct ProviderProfile {
    pub id: Uuid,
    pub owner: String,
    pub provider: String,
    pub label: String,
    pub env_key_name: String,
    pub status: ProviderStatus,
    pub cooldown_until: Option<DateTime<Utc>>,
    pub priority: i32,
    pub updated_at: DateTime<Utc>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct TokenRecord {
    pub id: Uuid,
    pub actor: String,
    pub role: Role,
    pub label: String,
    pub created_at: DateTime<Utc>,
    pub revoked_at: Option<DateTime<Utc>>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct AuditRecord {
    pub id: i64,
    pub actor: String,
    pub client_ai: String,
    pub action: String,
    pub target: String,
    pub created_at: DateTime<Utc>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct SearchResult {
    pub tasks: Vec<Task>,
    pub messages: Vec<Message>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct IdeaVote {
    pub message_seq: i64,
    pub voter: String,
    pub vote: i16,
    pub updated_at: DateTime<Utc>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct AuthIdentity {
    pub token_id: Uuid,
    pub actor: String,
    pub role: Role,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct Overview {
    pub project: Project,
    pub tasks: Vec<Task>,
    pub active_claims: Vec<Claim>,
    pub recent_messages: Vec<Message>,
    pub latest_handoff: Option<Handoff>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct NewTask {
    pub parent_id: Option<Uuid>,
    pub title: String,
    pub status: Option<TaskStatus>,
    pub owner: Option<String>,
    pub branch: Option<String>,
    pub pr_url: Option<String>,
    pub tg_topic_id: Option<i64>,
}

#[derive(Debug, Clone, Default, Serialize, Deserialize)]
pub struct PatchTask {
    #[serde(skip)]
    pub actor: Option<String>,
    pub session_id: Option<Uuid>,
    pub title: Option<String>,
    pub status: Option<TaskStatus>,
    #[serde(default, deserialize_with = "nullable_patch")]
    pub owner: Option<Option<String>>,
    #[serde(default, deserialize_with = "nullable_patch")]
    pub branch: Option<Option<String>>,
    #[serde(default, deserialize_with = "nullable_patch")]
    pub pr_url: Option<Option<String>>,
    #[serde(default, deserialize_with = "nullable_patch")]
    pub tg_topic_id: Option<Option<i64>>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct NewMessage {
    pub task_id: Option<Uuid>,
    pub author: String,
    pub client_ai: String,
    pub kind: MessageKind,
    pub body: String,
    pub mentions: Vec<String>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct NewClaim {
    pub session_id: Option<Uuid>,
    pub renew_id: Option<Uuid>,
    pub path_pattern: String,
    pub owner: String,
    pub task_id: Option<Uuid>,
    pub reason: String,
    pub ttl_secs: i64,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct NewHandoff {
    pub session_id: Option<Uuid>,
    pub task_id: Option<Uuid>,
    pub author: String,
    pub client_ai: String,
    pub branch: Option<String>,
    pub worktree: Option<String>,
    pub summary: String,
    pub next_steps: String,
    pub touched_files: Vec<String>,
    pub open_risks: String,
    pub resume_prompt: String,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct NewProviderProfile {
    pub owner: String,
    pub provider: String,
    pub label: String,
    pub env_key_name: String,
    pub status: Option<ProviderStatus>,
    pub cooldown_until: Option<DateTime<Utc>>,
    pub priority: Option<i32>,
}

#[derive(Debug, Clone, Default, Serialize, Deserialize)]
pub struct PatchProviderProfile {
    pub status: Option<ProviderStatus>,
    pub cooldown_until: Option<Option<DateTime<Utc>>>,
    pub priority: Option<i32>,
    pub env_key_name: Option<String>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum HubError {
    Conflict(String),
    Unauthorized(String),
    Forbidden(String),
    BadRequest(String),
    NotFound(String),
    RateLimited(String),
    Internal(String),
}

impl HubError {
    pub fn conflict(msg: impl Into<String>) -> Self {
        Self::Conflict(msg.into())
    }
    pub fn unauthorized(msg: impl Into<String>) -> Self {
        Self::Unauthorized(msg.into())
    }
    pub fn forbidden(msg: impl Into<String>) -> Self {
        Self::Forbidden(msg.into())
    }
    pub fn bad_request(msg: impl Into<String>) -> Self {
        Self::BadRequest(msg.into())
    }
    pub fn not_found(msg: impl Into<String>) -> Self {
        Self::NotFound(msg.into())
    }
    pub fn rate_limited(msg: impl Into<String>) -> Self {
        Self::RateLimited(msg.into())
    }
    pub fn internal(msg: impl Into<String>) -> Self {
        Self::Internal(msg.into())
    }
}

impl fmt::Display for HubError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::Conflict(m)
            | Self::Unauthorized(m)
            | Self::Forbidden(m)
            | Self::BadRequest(m)
            | Self::NotFound(m)
            | Self::RateLimited(m)
            | Self::Internal(m) => write!(f, "{m}"),
        }
    }
}

impl std::error::Error for HubError {}

// On PATCH an absent field is unchanged. An explicit JSON null clears it.
fn nullable_patch<'de, D, T>(d: D) -> Result<Option<Option<T>>, D::Error>
where
    D: serde::Deserializer<'de>,
    T: Deserialize<'de>,
{
    Option::<T>::deserialize(d).map(Some)
}
