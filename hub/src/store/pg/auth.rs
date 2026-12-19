use sqlx::{PgPool, Row};
use uuid::Uuid;

use crate::auth::tokens::{generate_token, hash_token};
use crate::domain::models::{AuditRecord, AuthIdentity, HubError, Role, TokenRecord};
use crate::store::pg::map_sqlx_err;

pub async fn create_token(
    pool: &PgPool,
    actor: &str,
    role: Role,
    label: &str,
) -> Result<(TokenRecord, String), HubError> {
    let raw = generate_token();
    let token_hash = hash_token(&raw);

    let row = sqlx::query(
        "INSERT INTO tokens (id, token_hash, actor, role, label)
         VALUES ($1, $2, $3, $4, $5)
         RETURNING id, actor, role, label, created_at, revoked_at",
    )
    .bind(Uuid::new_v4())
    .bind(token_hash)
    .bind(actor)
    .bind(role.as_str())
    .bind(label)
    .fetch_one(pool)
    .await
    .map_err(map_sqlx_err)?;

    let role_str: String = row.get("role");
    let record = TokenRecord {
        id: row.get("id"),
        actor: row.get("actor"),
        role: Role::from_db(&role_str)?,
        label: row.get("label"),
        created_at: row.get("created_at"),
        revoked_at: row.get("revoked_at"),
    };
    Ok((record, raw))
}

pub async fn revoke_actor_tokens(pool: &PgPool, actor: &str) -> Result<u64, HubError> {
    let res =
        sqlx::query("UPDATE tokens SET revoked_at = NOW() WHERE actor = $1 AND revoked_at IS NULL")
            .bind(actor)
            .execute(pool)
            .await
            .map_err(map_sqlx_err)?;
    Ok(res.rows_affected())
}

pub async fn authenticate_token(pool: &PgPool, raw: &str) -> Result<AuthIdentity, HubError> {
    let token_hash = hash_token(raw);
    let row = sqlx::query(
        "SELECT id, actor, role
         FROM tokens
         WHERE token_hash = $1 AND revoked_at IS NULL",
    )
    .bind(token_hash)
    .fetch_optional(pool)
    .await
    .map_err(map_sqlx_err)?;

    let row = row.ok_or_else(|| HubError::unauthorized("invalid or revoked token"))?;
    let role_str: String = row.get("role");
    Ok(AuthIdentity {
        token_id: row.get("id"),
        actor: row.get("actor"),
        role: Role::from_db(&role_str)?,
    })
}

pub async fn audit(
    pool: &PgPool,
    actor: &str,
    client_ai: &str,
    action: &str,
    target: &str,
) -> Result<(), HubError> {
    sqlx::query(
        "INSERT INTO audit_log (actor, client_ai, action, target)
         VALUES ($1, $2, $3, $4)",
    )
    .bind(actor)
    .bind(client_ai)
    .bind(action)
    .bind(target)
    .execute(pool)
    .await
    .map_err(map_sqlx_err)?;
    Ok(())
}

pub async fn list_audit(pool: &PgPool, limit: i64) -> Result<Vec<AuditRecord>, HubError> {
    let cap = limit.clamp(1, 200);
    let rows = sqlx::query(
        "SELECT id, actor, client_ai, action, target, created_at
         FROM audit_log
         ORDER BY id DESC
         LIMIT $1",
    )
    .bind(cap)
    .fetch_all(pool)
    .await
    .map_err(map_sqlx_err)?;

    Ok(rows
        .into_iter()
        .map(|row| AuditRecord {
            id: row.get("id"),
            actor: row.get("actor"),
            client_ai: row.get("client_ai"),
            action: row.get("action"),
            target: row.get("target"),
            created_at: row.get("created_at"),
        })
        .collect())
}
