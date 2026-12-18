CREATE TABLE IF NOT EXISTS projects (
    id UUID PRIMARY KEY,
    slug TEXT UNIQUE NOT NULL,
    repo TEXT NOT NULL,
    default_branch TEXT NOT NULL DEFAULT 'main',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

INSERT INTO projects (id, slug, repo, default_branch)
VALUES ('00000000-0000-4000-8000-000000000001', 'roblox', 'Aitooor/Roblox', 'main')
ON CONFLICT (slug) DO NOTHING;

CREATE TABLE IF NOT EXISTS tasks (
    id UUID PRIMARY KEY,
    project_id UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'todo' CHECK (status IN ('todo','doing','review','blocked','done')),
    owner TEXT,
    branch TEXT,
    pr_url TEXT,
    tg_topic_id BIGINT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS messages (
    seq BIGSERIAL PRIMARY KEY,
    project_id UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    task_id UUID REFERENCES tasks(id) ON DELETE SET NULL,
    author TEXT NOT NULL,
    client_ai TEXT NOT NULL DEFAULT 'unknown',
    kind TEXT NOT NULL DEFAULT 'note' CHECK (kind IN ('note','idea','done','blocked','decision','ci')),
    body TEXT NOT NULL,
    mentions TEXT[] NOT NULL DEFAULT '{}',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS claims (
    id UUID PRIMARY KEY,
    project_id UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    path_pattern TEXT NOT NULL,
    owner TEXT NOT NULL,
    task_id UUID REFERENCES tasks(id) ON DELETE SET NULL,
    reason TEXT NOT NULL DEFAULT '',
    expires_at TIMESTAMPTZ NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS handoffs (
    id UUID PRIMARY KEY,
    project_id UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    task_id UUID REFERENCES tasks(id) ON DELETE SET NULL,
    author TEXT NOT NULL,
    client_ai TEXT NOT NULL DEFAULT 'unknown',
    branch TEXT,
    worktree TEXT,
    summary TEXT NOT NULL,
    next_steps TEXT NOT NULL DEFAULT '',
    touched_files TEXT[] NOT NULL DEFAULT '{}',
    open_risks TEXT NOT NULL DEFAULT '',
    resume_prompt TEXT NOT NULL DEFAULT '',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS provider_profiles (
    id UUID PRIMARY KEY,
    owner TEXT NOT NULL,
    provider TEXT NOT NULL,
    label TEXT NOT NULL,
    env_key_name TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active','cooldown','disabled')),
    cooldown_until TIMESTAMPTZ,
    priority INT NOT NULL DEFAULT 100,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (owner, provider, label)
);

CREATE TABLE IF NOT EXISTS tokens (
    id UUID PRIMARY KEY,
    token_hash TEXT UNIQUE NOT NULL,
    actor TEXT NOT NULL,
    role TEXT NOT NULL CHECK (role IN ('admin','member')),
    label TEXT NOT NULL DEFAULT '',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    revoked_at TIMESTAMPTZ
);

CREATE TABLE IF NOT EXISTS audit_log (
    id BIGSERIAL PRIMARY KEY,
    actor TEXT NOT NULL,
    client_ai TEXT NOT NULL DEFAULT 'unknown',
    action TEXT NOT NULL,
    target TEXT NOT NULL DEFAULT '',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS idea_votes (
    message_seq BIGINT NOT NULL REFERENCES messages(seq) ON DELETE CASCADE,
    voter TEXT NOT NULL,
    vote SMALLINT NOT NULL DEFAULT 1,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (message_seq, voter)
);

CREATE INDEX IF NOT EXISTS idx_messages_project_seq ON messages (project_id, seq);
CREATE INDEX IF NOT EXISTS idx_tasks_project_status ON tasks (project_id, status);
CREATE INDEX IF NOT EXISTS idx_claims_project_expires ON claims (project_id, expires_at);
CREATE INDEX IF NOT EXISTS idx_handoffs_project_created ON handoffs (project_id, created_at DESC);
