use sqlx::{PgPool, Row};
use uuid::Uuid;

use crate::domain::models::{HubError, NewTask, PatchTask, Task, TaskStatus};
use crate::store::pg::{board, map_sqlx_err};

pub async fn list_tasks(
    pool: &PgPool,
    project_slug: &str,
    status: Option<TaskStatus>,
) -> Result<Vec<Task>, HubError> {
    let project = board::ensure_project(pool, project_slug).await?;
    let status_filter = status.map(|s| s.as_str().to_string());

    let rows = sqlx::query(
        "SELECT id, project_id, parent_id, title, status, owner, branch, pr_url, tg_topic_id, created_at, updated_at
         FROM tasks
         WHERE project_id = $1 AND ($2::TEXT IS NULL OR status = $2)
         ORDER BY created_at ASC",
    )
    .bind(project.id)
    .bind(status_filter)
    .fetch_all(pool)
    .await
    .map_err(map_sqlx_err)?;

    rows.into_iter().map(row_to_task).collect()
}

pub async fn get_task(pool: &PgPool, id: Uuid) -> Result<Task, HubError> {
    let row = sqlx::query(
        "SELECT id, project_id, parent_id, title, status, owner, branch, pr_url, tg_topic_id, created_at, updated_at
         FROM tasks
         WHERE id = $1",
    )
    .bind(id)
    .fetch_one(pool)
    .await
    .map_err(map_sqlx_err)?;

    row_to_task(row)
}

pub async fn create_task(
    pool: &PgPool,
    project_slug: &str,
    input: NewTask,
) -> Result<Task, HubError> {
    if input.title.trim().is_empty() {
        return Err(HubError::bad_request("task title cannot be empty"));
    }
    let project = board::ensure_project(pool, project_slug).await?;
    let status = input.status.unwrap_or(TaskStatus::Todo).as_str();

    let row = sqlx::query(
        "INSERT INTO tasks (id, project_id, parent_id, title, status, owner, branch, pr_url, tg_topic_id)
         VALUES ($1, $2, $9, $3, $4, $5, $6, $7, $8)
         RETURNING id, project_id, parent_id, title, status, owner, branch, pr_url, tg_topic_id, created_at, updated_at",
    )
    .bind(Uuid::new_v4())
    .bind(project.id)
    .bind(input.title)
    .bind(status)
    .bind(input.owner)
    .bind(input.branch)
    .bind(input.pr_url)
    .bind(input.tg_topic_id).bind(input.parent_id)
    .fetch_one(pool)
    .await
    .map_err(map_sqlx_err)?;

    row_to_task(row)
}

pub async fn patch_task(pool: &PgPool, id: Uuid, patch: PatchTask) -> Result<Task, HubError> {
    let (mut tx, claims) = super::claims::locked_claims(pool).await?;
    crate::domain::paths::check_reservation(
        claims.iter(),
        id,
        patch.actor.as_deref(),
        patch.session_id,
    )?;
    let mut current = row_to_task(
        sqlx::query("SELECT * FROM tasks WHERE id=$1 FOR UPDATE")
            .bind(id)
            .fetch_one(&mut *tx)
            .await
            .map_err(map_sqlx_err)?,
    )?;

    if let Some(title) = patch.title {
        if title.trim().is_empty() {
            return Err(HubError::bad_request("task title cannot be empty"));
        }
        current.title = title;
    }
    if let Some(status) = patch.status {
        current.status = status;
    }
    if let Some(owner) = patch.owner {
        current.owner = owner;
    }
    if let Some(branch) = patch.branch {
        current.branch = branch;
    }
    if let Some(pr_url) = patch.pr_url {
        current.pr_url = pr_url;
    }
    if let Some(tg_topic_id) = patch.tg_topic_id {
        current.tg_topic_id = tg_topic_id;
    }

    let row = sqlx::query(
        "UPDATE tasks
         SET title = $2, status = $3, owner = $4, branch = $5, pr_url = $6, tg_topic_id = $7, updated_at = NOW()
         WHERE id = $1
         RETURNING id, project_id, parent_id, title, status, owner, branch, pr_url, tg_topic_id, created_at, updated_at",
    )
    .bind(id)
    .bind(current.title)
    .bind(current.status.as_str())
    .bind(current.owner)
    .bind(current.branch)
    .bind(current.pr_url)
    .bind(current.tg_topic_id)
    .fetch_one(&mut *tx)
    .await
    .map_err(map_sqlx_err)?;

    tx.commit().await.map_err(map_sqlx_err)?;
    row_to_task(row)
}

pub async fn delete_task(pool: &PgPool, id: Uuid) -> Result<(), HubError> {
    let (mut tx, claims) = super::claims::locked_claims(pool).await?;
    if claims.iter().any(|c| c.task_id == Some(id)) {
        return Err(HubError::conflict("task has active claims"));
    }
    let res = sqlx::query("DELETE FROM tasks WHERE id = $1")
        .bind(id)
        .execute(&mut *tx)
        .await
        .map_err(map_sqlx_err)?;
    tx.commit().await.map_err(map_sqlx_err)?;
    if res.rows_affected() == 0 {
        return Err(HubError::not_found("task not found"));
    }
    Ok(())
}

fn row_to_task(row: sqlx::postgres::PgRow) -> Result<Task, HubError> {
    let status_str: String = row.get("status");
    Ok(Task {
        parent_id: row.get("parent_id"),
        id: row.get("id"),
        project_id: row.get("project_id"),
        title: row.get("title"),
        status: TaskStatus::from_db(&status_str)?,
        owner: row.get("owner"),
        branch: row.get("branch"),
        pr_url: row.get("pr_url"),
        tg_topic_id: row.get("tg_topic_id"),
        created_at: row.get("created_at"),
        updated_at: row.get("updated_at"),
    })
}
