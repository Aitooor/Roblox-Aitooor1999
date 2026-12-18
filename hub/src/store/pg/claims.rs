use chrono::{Duration, Utc};
use sqlx::{PgPool, Row};
use uuid::Uuid;

use crate::auth::tokens::can_release_claim;
use crate::domain::models::{Claim, HubError, NewClaim, Role};
use crate::domain::paths::{normalize_path, paths_overlap};
use crate::store::pg::{board, map_sqlx_err};

pub async fn list_claims(pool: &PgPool, project_slug: &str) -> Result<Vec<Claim>, HubError> {
    let project = board::ensure_project(pool, project_slug).await?;

    let rows = sqlx::query(
        "SELECT id, project_id, path_pattern, owner, task_id, reason, expires_at, created_at
         FROM claims
         WHERE project_id = $1 AND expires_at > NOW()
         ORDER BY created_at ASC",
    )
    .bind(project.id)
    .fetch_all(pool)
    .await
    .map_err(map_sqlx_err)?;

    Ok(rows.into_iter().map(row_to_claim).collect())
}

pub async fn acquire_claim(
    pool: &PgPool,
    project_slug: &str,
    input: NewClaim,
) -> Result<Claim, HubError> {
    if input.ttl_secs <= 0 {
        return Err(HubError::bad_request("ttl_secs must be positive"));
    }
    let norm = normalize_path(&input.path_pattern)?;
    let project = board::ensure_project(pool, project_slug).await?;
    let lock_key = advisory_lock_key(project.id);
    let expires_at = Utc::now() + Duration::seconds(input.ttl_secs);

    let mut tx = pool.begin().await.map_err(map_sqlx_err)?;
    sqlx::query("SELECT pg_advisory_xact_lock($1)")
        .bind(lock_key)
        .execute(&mut *tx)
        .await
        .map_err(map_sqlx_err)?;

    let rows = sqlx::query(
        "SELECT id, project_id, path_pattern, owner, task_id, reason, expires_at, created_at
         FROM claims
         WHERE project_id = $1 AND expires_at > NOW()",
    )
    .bind(project.id)
    .fetch_all(&mut *tx)
    .await
    .map_err(map_sqlx_err)?;

    let active: Vec<Claim> = rows.into_iter().map(row_to_claim).collect();
    for existing in &active {
        if paths_overlap(&existing.path_pattern, &norm) && existing.owner != input.owner {
            return Err(HubError::conflict(format!(
                "path '{}' overlaps active claim '{}' owned by '{}'",
                norm, existing.path_pattern, existing.owner
            )));
        }
    }

    let claim = if let Some(same) = active
        .iter()
        .find(|c| c.path_pattern == norm && c.owner == input.owner)
    {
        let row = sqlx::query(
            "UPDATE claims
             SET expires_at = $2, reason = $3, task_id = $4
             WHERE id = $1
             RETURNING id, project_id, path_pattern, owner, task_id, reason, expires_at, created_at",
        )
        .bind(same.id)
        .bind(expires_at)
        .bind(&input.reason)
        .bind(input.task_id)
        .fetch_one(&mut *tx)
        .await
        .map_err(map_sqlx_err)?;
        row_to_claim(row)
    } else {
        let row = sqlx::query(
            "INSERT INTO claims (id, project_id, path_pattern, owner, task_id, reason, expires_at)
             VALUES ($1, $2, $3, $4, $5, $6, $7)
             RETURNING id, project_id, path_pattern, owner, task_id, reason, expires_at, created_at",
        )
        .bind(Uuid::new_v4())
        .bind(project.id)
        .bind(&norm)
        .bind(&input.owner)
        .bind(input.task_id)
        .bind(&input.reason)
        .bind(expires_at)
        .fetch_one(&mut *tx)
        .await
        .map_err(map_sqlx_err)?;
        row_to_claim(row)
    };

    tx.commit().await.map_err(map_sqlx_err)?;
    Ok(claim)
}

pub async fn release_claim(
    pool: &PgPool,
    id: Uuid,
    actor: &str,
    role: Role,
) -> Result<Claim, HubError> {
    let row = sqlx::query(
        "SELECT id, project_id, path_pattern, owner, task_id, reason, expires_at, created_at
         FROM claims
         WHERE id = $1",
    )
    .bind(id)
    .fetch_one(pool)
    .await
    .map_err(map_sqlx_err)?;

    let claim = row_to_claim(row);
    if !can_release_claim(role, actor, &claim.owner) {
        return Err(HubError::forbidden("cannot release another actor's claim"));
    }

    sqlx::query("DELETE FROM claims WHERE id = $1")
        .bind(id)
        .execute(pool)
        .await
        .map_err(map_sqlx_err)?;

    Ok(claim)
}

fn advisory_lock_key(project_id: Uuid) -> i64 {
    let bytes = project_id.as_bytes();
    i64::from_be_bytes([
        bytes[0], bytes[1], bytes[2], bytes[3], bytes[4], bytes[5], bytes[6], bytes[7],
    ])
}

fn row_to_claim(row: sqlx::postgres::PgRow) -> Claim {
    Claim {
        id: row.get("id"),
        project_id: row.get("project_id"),
        path_pattern: row.get("path_pattern"),
        owner: row.get("owner"),
        task_id: row.get("task_id"),
        reason: row.get("reason"),
        expires_at: row.get("expires_at"),
        created_at: row.get("created_at"),
    }
}
