use chrono::{Duration, Utc};
use sqlx::{PgPool, Row};
use uuid::Uuid;

use crate::auth::tokens::can_release_claim;
use crate::domain::models::{Claim, HubError, NewClaim, Role};
use crate::domain::paths::{check_claim, normalize_path};
use crate::store::pg::{board, map_sqlx_err};

pub async fn list_claims(pool: &PgPool, project_slug: &str) -> Result<Vec<Claim>, HubError> {
    let project = board::ensure_project(pool, project_slug).await?;

    let rows = sqlx::query(
        "SELECT id, project_id, session_id, path_pattern, owner, task_id, reason, expires_at, created_at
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
    if !(1..=86400).contains(&input.ttl_secs) {
        return Err(HubError::bad_request("ttl_secs must be positive"));
    }
    let norm = normalize_path(&input.path_pattern)?;
    let project = board::ensure_project(pool, project_slug).await?;
    let (mut tx, active) = locked_claims(pool).await?;
    let expires_at = Utc::now() + Duration::seconds(input.ttl_secs);
    check_claim(active.iter(), &norm, &input)?;

    let claim = if let Some(id) = input.renew_id {
        let row = sqlx::query(
            "UPDATE claims
             SET expires_at = $2, reason = $3, task_id = $4
             WHERE id = $1
             RETURNING id, project_id, session_id, path_pattern, owner, task_id, reason, expires_at, created_at",
        )
        .bind(id)
        .bind(expires_at)
        .bind(&input.reason)
        .bind(input.task_id)
        .fetch_one(&mut *tx)
        .await
        .map_err(map_sqlx_err)?;
        row_to_claim(row)
    } else {
        let row = sqlx::query(
            "INSERT INTO claims (id, project_id, session_id, path_pattern, owner, task_id, reason, expires_at)
             VALUES ($1, $2, $8, $3, $4, $5, $6, $7)
             RETURNING id, project_id, session_id, path_pattern, owner, task_id, reason, expires_at, created_at",
        )
        .bind(Uuid::new_v4())
        .bind(project.id)
        .bind(&norm)
        .bind(&input.owner)
        .bind(input.task_id)
        .bind(&input.reason)
        .bind(expires_at).bind(input.session_id)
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
    session_id: Option<Uuid>,
) -> Result<Claim, HubError> {
    let (mut tx, _) = locked_claims(pool).await?;
    let row = sqlx::query(
        "SELECT id, project_id, session_id, path_pattern, owner, task_id, reason, expires_at, created_at
         FROM claims
         WHERE id = $1",
    )
    .bind(id)
    .fetch_one(&mut *tx)
    .await
    .map_err(map_sqlx_err)?;

    let claim = row_to_claim(row);
    crate::domain::paths::authorize_path(actor, &claim.path_pattern)?;
    if claim.session_id != session_id || !can_release_claim(role, actor, &claim.owner) {
        return Err(HubError::forbidden("cannot release another actor's claim"));
    }

    sqlx::query("DELETE FROM claims WHERE id = $1")
        .bind(id)
        .execute(&mut *tx)
        .await
        .map_err(map_sqlx_err)?;

    tx.commit().await.map_err(map_sqlx_err)?;
    Ok(claim)
}

// A single repository shares a short transaction lock across reservations and task writes.
pub(super) async fn locked_claims(
    pool: &PgPool,
) -> Result<(sqlx::Transaction<'_, sqlx::Postgres>, Vec<Claim>), HubError> {
    let mut tx = pool.begin().await.map_err(map_sqlx_err)?;
    sqlx::query("SELECT pg_advisory_xact_lock(0::bigint)")
        .execute(&mut *tx)
        .await
        .map_err(map_sqlx_err)?;
    sqlx::query("DELETE FROM claims WHERE expires_at <= clock_timestamp()")
        .execute(&mut *tx)
        .await
        .map_err(map_sqlx_err)?;
    let rows = sqlx::query("SELECT * FROM claims")
        .fetch_all(&mut *tx)
        .await
        .map_err(map_sqlx_err)?;
    Ok((tx, rows.into_iter().map(row_to_claim).collect()))
}

fn row_to_claim(row: sqlx::postgres::PgRow) -> Claim {
    Claim {
        session_id: row.get("session_id"),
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
