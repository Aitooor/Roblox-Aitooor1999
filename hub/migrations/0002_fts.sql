CREATE INDEX IF NOT EXISTS idx_messages_body_fts
    ON messages USING GIN (to_tsvector('simple', body));

CREATE INDEX IF NOT EXISTS idx_tasks_title_fts
    ON tasks USING GIN (to_tsvector('simple', title));
