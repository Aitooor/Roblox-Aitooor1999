use chrono::{DateTime, Utc};
use sqlx::{PgPool, Row};
use uuid::Uuid;

use crate::domain::models::{
    HubError, IdeaVote, Message, MessageKind, NewMessage, Overview, Project, SearchResult, Task,
    TaskStatus,
};
use crate::store::pg::{claims, handoffs, map_sqlx_err, tasks};

pub async fn ensure_project(pool: &PgPool, slug: &str) -> Result<Project, HubError> {
    if slug != "roblox" {
        return Err(HubError::forbidden("only Aitooor/Roblox is supported"));
    }

    let row = sqlx::query(
        "SELECT id, slug, repo, default_branch, created_at FROM projects WHERE slug = $1",
    )
    .bind(slug)
    .fetch_one(pool)
    .await
    .map_err(map_sqlx_err)?;

    Ok(Project {
        id: row.get("id"),
        slug: row.get("slug"),
        repo: row.get("repo"),
        default_branch: row.get("default_branch"),
        created_at: row.get("created_at"),
    })
}

pub async fn overview(pool: &PgPool, project_slug: &str) -> Result<Overview, HubError> {
    let project = ensure_project(pool, project_slug).await?;
    let task_list = tasks::list_tasks(pool, project_slug, None).await?;
    let active_claims = claims::list_claims(pool, project_slug).await?;
    let mut recent_messages = list_recent_messages(pool, project.id, 20).await?;
    recent_messages.reverse();
    let latest_handoff = handoffs::latest_handoff(pool, project_slug, None).await?;

    Ok(Overview {
        project,
        tasks: task_list,
        active_claims,
        recent_messages,
        latest_handoff,
    })
}

async fn list_recent_messages(
    pool: &PgPool,
    project_id: Uuid,
    limit: i64,
) -> Result<Vec<Message>, HubError> {
    let rows = sqlx::query(
        "SELECT seq, project_id, task_id, author, client_ai, kind, body, mentions, created_at
         FROM messages
         WHERE project_id = $1
         ORDER BY seq DESC
         LIMIT $2",
    )
    .bind(project_id)
    .bind(limit)
    .fetch_all(pool)
    .await
    .map_err(map_sqlx_err)?;

    rows.into_iter().map(row_to_message).collect()
}

pub async fn messages_for(
    pool: &PgPool,
    project_slug: &str,
    since: Option<i64>,
    task_id: Option<Uuid>,
    mention: Option<&str>,
    kind: Option<&str>,
    limit: i64,
) -> Result<Vec<Message>, HubError> {
    let project = ensure_project(pool, project_slug).await?;
    let since_seq = since.unwrap_or(0);
    let max_cap = if kind.is_some() { 500 } else { 200 };
    let cap = limit.clamp(1, max_cap);

    let rows = sqlx::query(
        "SELECT seq, project_id, task_id, author, client_ai, kind, body, mentions, created_at
         FROM messages
         WHERE project_id = $1 AND seq > $2 AND ($4::uuid IS NULL OR task_id=$4) AND ($5::text IS NULL OR $5=ANY(mentions)) AND ($7::text IS NULL OR kind=$7)
         ORDER BY CASE WHEN $6 THEN seq END DESC, seq ASC
         LIMIT $3",
    )
    .bind(project.id)
    .bind(since_seq)
    .bind(cap)
    .bind(task_id)
    .bind(mention)
    .bind(since.is_none())
    .bind(kind)
    .fetch_all(pool)
    .await
    .map_err(map_sqlx_err)?;

    let mut rows = rows;
    if since.is_none() {
        rows.reverse();
    }
    rows.into_iter().map(row_to_message).collect()
}

pub async fn post_message(
    pool: &PgPool,
    project_slug: &str,
    msg: NewMessage,
) -> Result<Message, HubError> {
    if msg.body.trim().is_empty() {
        return Err(HubError::bad_request("message body cannot be empty"));
    }
    let project = ensure_project(pool, project_slug).await?;

    let row = sqlx::query(
        "INSERT INTO messages (project_id, task_id, author, client_ai, kind, body, mentions)
         VALUES ($1, $2, $3, $4, $5, $6, $7)
         RETURNING seq, project_id, task_id, author, client_ai, kind, body, mentions, created_at",
    )
    .bind(project.id)
    .bind(msg.task_id)
    .bind(msg.author)
    .bind(msg.client_ai)
    .bind(msg.kind.as_str())
    .bind(msg.body)
    .bind(&msg.mentions)
    .fetch_one(pool)
    .await
    .map_err(map_sqlx_err)?;

    row_to_message(row)
}

fn row_to_message(row: sqlx::postgres::PgRow) -> Result<Message, HubError> {
    let kind_str: String = row.get("kind");
    let created_at: DateTime<Utc> = row.get("created_at");
    Ok(Message {
        seq: row.get("seq"),
        project_id: row.get("project_id"),
        task_id: row.get("task_id"),
        author: row.get("author"),
        client_ai: row.get("client_ai"),
        kind: MessageKind::from_db(&kind_str)?,
        body: row.get("body"),
        mentions: row.get("mentions"),
        created_at,
    })
}

pub async fn update_message_body(pool: &PgPool, seq: i64, body: &str) -> Result<Message, HubError> {
    if body.trim().is_empty() {
        return Err(HubError::bad_request("message body cannot be empty"));
    }
    let row = sqlx::query(
        "UPDATE messages SET body = $2 WHERE seq = $1
         RETURNING seq, project_id, task_id, author, client_ai, kind, body, mentions, created_at",
    )
    .bind(seq)
    .bind(body)
    .fetch_one(pool)
    .await
    .map_err(map_sqlx_err)?;
    row_to_message(row)
}

pub async fn delete_message(pool: &PgPool, seq: i64) -> Result<(), HubError> {
    let res = sqlx::query("DELETE FROM messages WHERE seq = $1")
        .bind(seq)
        .execute(pool)
        .await
        .map_err(map_sqlx_err)?;
    if res.rows_affected() == 0 {
        return Err(HubError::not_found("message not found"));
    }
    Ok(())
}

pub async fn toggle_idea_vote(
    pool: &PgPool,
    message_seq: i64,
    voter: &str,
    value: i16,
) -> Result<Vec<IdeaVote>, HubError> {
    let deleted =
        sqlx::query("DELETE FROM idea_votes WHERE message_seq = $1 AND voter = $2 AND vote = $3")
            .bind(message_seq)
            .bind(voter)
            .bind(value)
            .execute(pool)
            .await
            .map_err(map_sqlx_err)?;

    if deleted.rows_affected() == 0 {
        sqlx::query(
            "INSERT INTO idea_votes (message_seq, voter, vote, updated_at)
             VALUES ($1, $2, $3, NOW())
             ON CONFLICT (message_seq, voter)
             DO UPDATE SET vote = EXCLUDED.vote, updated_at = NOW()",
        )
        .bind(message_seq)
        .bind(voter)
        .bind(value)
        .execute(pool)
        .await
        .map_err(|e| match e {
            sqlx::Error::Database(ref db) if db.code().as_deref() == Some("23503") => {
                HubError::not_found("message not found")
            }
            other => map_sqlx_err(other),
        })?;
    }

    votes_for(pool, &[message_seq]).await
}

pub async fn votes_for(pool: &PgPool, ids: &[i64]) -> Result<Vec<IdeaVote>, HubError> {
    let rows = sqlx::query(
        "SELECT message_seq, voter, vote, updated_at
         FROM idea_votes
         WHERE message_seq = ANY($1)
         ORDER BY voter ASC",
    )
    .bind(ids)
    .fetch_all(pool)
    .await
    .map_err(map_sqlx_err)?;

    Ok(rows
        .into_iter()
        .map(|row| IdeaVote {
            message_seq: row.get("message_seq"),
            voter: row.get("voter"),
            vote: row.get("vote"),
            updated_at: row.get("updated_at"),
        })
        .collect())
}

pub async fn search(
    pool: &PgPool,
    project_slug: &str,
    query: &str,
    limit: i64,
) -> Result<SearchResult, HubError> {
    let project = ensure_project(pool, project_slug).await?;
    let trimmed = query.trim();
    if trimmed.is_empty() {
        return Ok(SearchResult {
            tasks: Vec::new(),
            messages: Vec::new(),
        });
    }
    let cap = limit.clamp(1, 50);

    let task_rows = sqlx::query(
        "SELECT id, project_id, parent_id, title, status, owner, branch, pr_url, tg_topic_id, created_at, updated_at
         FROM tasks
         WHERE project_id = $1
           AND to_tsvector('simple', title) @@ plainto_tsquery('simple', $2)
         ORDER BY updated_at DESC
         LIMIT $3",
    )
    .bind(project.id)
    .bind(trimmed)
    .bind(cap)
    .fetch_all(pool)
    .await
    .map_err(map_sqlx_err)?;

    let mut found_tasks = Vec::with_capacity(task_rows.len());
    for row in task_rows {
        let status_str: String = row.get("status");
        found_tasks.push(Task {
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
        });
    }

    let msg_rows = sqlx::query(
        "SELECT seq, project_id, task_id, author, client_ai, kind, body, mentions, created_at
         FROM messages
         WHERE project_id = $1
           AND to_tsvector('simple', body) @@ plainto_tsquery('simple', $2)
         ORDER BY seq DESC
         LIMIT $3",
    )
    .bind(project.id)
    .bind(trimmed)
    .bind(cap)
    .fetch_all(pool)
    .await
    .map_err(map_sqlx_err)?;

    let mut found_messages = Vec::with_capacity(msg_rows.len());
    for row in msg_rows {
        found_messages.push(row_to_message(row)?);
    }

    Ok(SearchResult {
        tasks: found_tasks,
        messages: found_messages,
    })
}
