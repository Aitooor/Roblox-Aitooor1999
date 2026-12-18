use sqlx::{PgPool, Row};
use uuid::Uuid;

use crate::domain::models::{
    HubError, NewProviderProfile, PatchProviderProfile, ProviderProfile, ProviderStatus, Role,
};
use crate::store::pg::map_sqlx_err;

pub async fn list_providers(
    pool: &PgPool,
    owner: Option<&str>,
) -> Result<Vec<ProviderProfile>, HubError> {
    let rows = sqlx::query(
        "SELECT id, owner, provider, label, env_key_name, status, cooldown_until, priority, updated_at
         FROM provider_profiles
         WHERE ($1::TEXT IS NULL OR owner = $1)
         ORDER BY priority ASC, updated_at DESC",
    )
    .bind(owner)
    .fetch_all(pool)
    .await
    .map_err(map_sqlx_err)?;

    rows.into_iter().map(row_to_provider).collect()
}

pub async fn upsert_provider(
    pool: &PgPool,
    input: NewProviderProfile,
) -> Result<ProviderProfile, HubError> {
    let status = input.status.unwrap_or(ProviderStatus::Active).as_str();
    let priority = input.priority.unwrap_or(100);

    let row = sqlx::query(
        "INSERT INTO provider_profiles (id, owner, provider, label, env_key_name, status, cooldown_until, priority, updated_at)
         VALUES ($1, $2, $3, $4, $5, $6, $7, $8, NOW())
         ON CONFLICT (owner, provider, label) DO UPDATE
         SET env_key_name = EXCLUDED.env_key_name,
             status = EXCLUDED.status,
             cooldown_until = EXCLUDED.cooldown_until,
             priority = EXCLUDED.priority,
             updated_at = NOW()
         RETURNING id, owner, provider, label, env_key_name, status, cooldown_until, priority, updated_at",
    )
    .bind(Uuid::new_v4())
    .bind(input.owner)
    .bind(input.provider)
    .bind(input.label)
    .bind(input.env_key_name)
    .bind(status)
    .bind(input.cooldown_until)
    .bind(priority)
    .fetch_one(pool)
    .await
    .map_err(map_sqlx_err)?;

    row_to_provider(row)
}

pub async fn patch_provider(
    pool: &PgPool,
    id: Uuid,
    actor: &str,
    role: Role,
    patch: PatchProviderProfile,
) -> Result<ProviderProfile, HubError> {
    let row = sqlx::query(
        "SELECT id, owner, provider, label, env_key_name, status, cooldown_until, priority, updated_at
         FROM provider_profiles
         WHERE id = $1",
    )
    .bind(id)
    .fetch_one(pool)
    .await
    .map_err(map_sqlx_err)?;

    let mut current = row_to_provider(row)?;
    if role != Role::Admin && current.owner != actor {
        return Err(HubError::forbidden(
            "cannot modify another actor's provider",
        ));
    }

    if let Some(status) = patch.status {
        current.status = status;
    }
    if let Some(cooldown_until) = patch.cooldown_until {
        current.cooldown_until = cooldown_until;
    }
    if let Some(priority) = patch.priority {
        current.priority = priority;
    }
    if let Some(env_key_name) = patch.env_key_name {
        current.env_key_name = env_key_name;
    }

    let updated = sqlx::query(
        "UPDATE provider_profiles
         SET status = $2, cooldown_until = $3, priority = $4, env_key_name = $5, updated_at = NOW()
         WHERE id = $1
         RETURNING id, owner, provider, label, env_key_name, status, cooldown_until, priority, updated_at",
    )
    .bind(id)
    .bind(current.status.as_str())
    .bind(current.cooldown_until)
    .bind(current.priority)
    .bind(current.env_key_name)
    .fetch_one(pool)
    .await
    .map_err(map_sqlx_err)?;

    row_to_provider(updated)
}

fn row_to_provider(row: sqlx::postgres::PgRow) -> Result<ProviderProfile, HubError> {
    let status_str: String = row.get("status");
    Ok(ProviderProfile {
        id: row.get("id"),
        owner: row.get("owner"),
        provider: row.get("provider"),
        label: row.get("label"),
        env_key_name: row.get("env_key_name"),
        status: ProviderStatus::from_db(&status_str)?,
        cooldown_until: row.get("cooldown_until"),
        priority: row.get("priority"),
        updated_at: row.get("updated_at"),
    })
}
