use sqlx::{PgPool, Row};
use uuid::Uuid;

use crate::domain::models::{Handoff, HubError, NewHandoff};
use crate::store::pg::{board, map_sqlx_err};

pub async fn latest_handoff(
    pool: &PgPool,
    project_slug: &str,
    task_id: Option<Uuid>,
) -> Result<Option<Handoff>, HubError> {
    let project = board::ensure_project(pool, project_slug).await?;

    let row = sqlx::query(
        "SELECT id, project_id, task_id, author, client_ai, branch, worktree, summary,
                next_steps, touched_files, open_risks, resume_prompt, created_at
         FROM handoffs
         WHERE project_id = $1 AND ($2::uuid IS NULL OR task_id = $2)
         ORDER BY created_at DESC
         LIMIT 1",
    )
    .bind(project.id)
    .bind(task_id)
    .fetch_optional(pool)
    .await
    .map_err(map_sqlx_err)?;

    Ok(row.map(row_to_handoff))
}

pub async fn save_handoff(
    pool: &PgPool,
    project_slug: &str,
    input: NewHandoff,
) -> Result<Handoff, HubError> {
    if input.summary.trim().is_empty() {
        return Err(HubError::bad_request("handoff summary cannot be empty"));
    }
    let project = board::ensure_project(pool, project_slug).await?;

    let (mut tx, claims) = super::claims::locked_claims(pool).await?;
    if let Some(id) = input.task_id {
        crate::domain::paths::check_reservation(
            claims.iter(),
            id,
            Some(&input.author),
            input.session_id,
        )?;
    }
    let row = sqlx::query(
        "INSERT INTO handoffs (
             id, project_id, task_id, author, client_ai, branch, worktree,
             summary, next_steps, touched_files, open_risks, resume_prompt
         )
         VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12)
         RETURNING id, project_id, task_id, author, client_ai, branch, worktree,
                   summary, next_steps, touched_files, open_risks, resume_prompt, created_at",
    )
    .bind(Uuid::new_v4())
    .bind(project.id)
    .bind(input.task_id)
    .bind(input.author)
    .bind(input.client_ai)
    .bind(input.branch)
    .bind(input.worktree)
    .bind(input.summary)
    .bind(input.next_steps)
    .bind(&input.touched_files)
    .bind(input.open_risks)
    .bind(input.resume_prompt)
    .fetch_one(&mut *tx)
    .await
    .map_err(map_sqlx_err)?;

    tx.commit().await.map_err(map_sqlx_err)?;
    Ok(row_to_handoff(row))
}

fn row_to_handoff(row: sqlx::postgres::PgRow) -> Handoff {
    Handoff {
        id: row.get("id"),
        project_id: row.get("project_id"),
        task_id: row.get("task_id"),
        author: row.get("author"),
        client_ai: row.get("client_ai"),
        branch: row.get("branch"),
        worktree: row.get("worktree"),
        summary: row.get("summary"),
        next_steps: row.get("next_steps"),
        touched_files: row.get("touched_files"),
        open_risks: row.get("open_risks"),
        resume_prompt: row.get("resume_prompt"),
        created_at: row.get("created_at"),
    }
}
