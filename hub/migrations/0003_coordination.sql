-- This service has exactly one repository. Fail closed on unexpected legacy data.
ALTER TABLE projects ADD CONSTRAINT roblox_only
    CHECK (slug = 'roblox' AND repo = 'Aitooor/Roblox');
ALTER TABLE claims ADD COLUMN session_id UUID;
ALTER TABLE tasks ADD COLUMN parent_id UUID REFERENCES tasks(id) ON DELETE RESTRICT;
CREATE UNIQUE INDEX tasks_active_branch ON tasks (project_id, btrim(branch))
    WHERE status <> 'done' AND btrim(branch) <> '';
CREATE INDEX handoffs_by_task ON handoffs (project_id, task_id, created_at DESC);
