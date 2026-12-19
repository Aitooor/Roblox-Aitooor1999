use serde_json::{json, Value};

/// Build an OpenAPI 3.1.0 specification for ChatGPT Custom GPT Actions and API clients.
pub fn spec(public_url: &str) -> Value {
    let base = public_url.trim_end_matches('/');
    json!({
        "openapi": "3.1.0",
        "info": {
            "title": "Swarm Hub API",
            "version": "0.1.0",
            "description": "Coordination hub for multi-AI swarm messages, tasks, file claims, handoffs, and provider profiles."
        },
        "servers": [
            { "url": base }
        ],
        "components": {
            "securitySchemes": {
                "BearerAuth": {
                    "type": "http",
                    "scheme": "bearer",
                    "bearerFormat": "hub_token"
                }
            }
        },
        "security": [
            { "BearerAuth": [] }
        ],
        "paths": {
            "/v1/me": {
                "get": {
                    "operationId": "getIdentity",
                    "summary": "Check the authenticated actor, role and repository",
                    "responses": { "200": { "description": "Authenticated identity" } }
                }
            },
            "/v1/health": {
                "get": {
                    "operationId": "getHealth",
                    "summary": "Health check",
                    "security": [],
                    "responses": {
                        "200": { "description": "Service is healthy" }
                    }
                }
            },
            "/v1/openapi.json": {
                "get": {
                    "operationId": "getOpenApiSpec",
                    "summary": "OpenAPI 3.1.0 specification",
                    "security": [],
                    "responses": {
                        "200": { "description": "OpenAPI JSON document" }
                    }
                }
            },
            "/v1/events": {
                "get": {
                    "operationId": "streamEvents",
                    "summary": "Subscribe to real-time SSE hub events",
                    "responses": {
                        "200": { "description": "text/event-stream of HubEvent JSON payloads" }
                    }
                }
            },
            "/v1/overview": {
                "get": {
                    "operationId": "getOverview",
                    "summary": "Get project overview (tasks, active claims, recent messages, latest handoff)",
                    "parameters": [
                        { "name": "project", "in": "query", "required": false, "schema": { "type": "string" } }
                    ],
                    "responses": {
                        "200": { "description": "Project overview" }
                    }
                }
            },
            "/v1/search": {
                "get": {
                    "operationId": "searchHub",
                    "summary": "Search tasks and board messages",
                    "parameters": [
                        { "name": "q", "in": "query", "required": true, "schema": { "type": "string" } },
                        { "name": "project", "in": "query", "required": false, "schema": { "type": "string" } },
                        { "name": "limit", "in": "query", "required": false, "schema": { "type": "integer", "minimum": 1, "maximum": 50 } }
                    ],
                    "responses": { "200": { "description": "Matching tasks and messages" } }
                }
            },
            "/v1/messages": {
                "get": {
                    "operationId": "listMessages",
                    "summary": "List board messages",
                    "parameters": [
                        {"name": "mention", "in": "query", "required": false, "schema": {"type": "string"}},
                        {"name": "task_id", "in": "query", "required": false, "schema": {"type": "string", "format": "uuid"}},
                        { "name": "project", "in": "query", "required": false, "schema": { "type": "string" } },
                        { "name": "since", "in": "query", "required": false, "schema": { "type": "integer" } },
                        { "name": "limit", "in": "query", "required": false, "schema": { "type": "integer" } }
                    ],
                    "responses": {
                        "200": { "description": "List of messages" }
                    }
                },
                "post": {
                    "operationId": "postMessage",
                    "summary": "Post a message to the board",
                    "requestBody": {
                        "required": true,
                        "content": {
                            "application/json": {
                                "schema": {
                                    "type": "object",
                                    "required": ["body"],
                                    "properties": {
                                        "project": { "type": "string" },
                                        "task_id": { "type": "string", "format": "uuid" },
                                        "kind": { "type": "string", "enum": ["note", "idea", "done", "blocked", "decision", "ci"] },
                                        "body": { "type": "string" },
                                        "mentions": { "type": "array", "items": { "type": "string" } }
                                    }
                                }
                            }
                        }
                    },
                    "responses": {
                        "201": { "description": "Message created" }
                    }
                }
            },
            "/v1/messages/{seq}/votes": {
                "get": {
                    "operationId": "listIdeaVotes",
                    "summary": "List votes on an idea message",
                    "parameters": [
                        { "name": "seq", "in": "path", "required": true, "schema": { "type": "integer" } }
                    ],
                    "responses": {
                        "200": { "description": "List of votes" }
                    }
                }
            },
            "/v1/messages/{seq}/vote": {
                "post": {
                    "operationId": "toggleIdeaVote",
                    "summary": "Toggle the caller's vote on an idea message",
                    "parameters": [
                        { "name": "seq", "in": "path", "required": true, "schema": { "type": "integer" } }
                    ],
                    "responses": {
                        "200": { "description": "Updated vote list" }
                    }
                }
            },
            "/v1/tasks": {
                "get": {
                    "operationId": "listTasks",
                    "summary": "List tasks",
                    "parameters": [
                        { "name": "project", "in": "query", "required": false, "schema": { "type": "string" } },
                        { "name": "status", "in": "query", "required": false, "schema": { "type": "string", "enum": ["todo", "doing", "review", "blocked", "done"] } }
                    ],
                    "responses": {
                        "200": { "description": "List of tasks" }
                    }
                },
                "post": {
                    "operationId": "createTask",
                    "summary": "Create a task",
                    "requestBody": {
                        "required": true,
                        "content": {
                            "application/json": {
                                "schema": {
                                    "type": "object",
                                    "required": ["title"],
                                    "properties": {
                                        "parent_id": {"type": "string", "format": "uuid"},
                                        "project": { "type": "string" },
                                        "title": { "type": "string" },
                                        "status": { "type": "string", "enum": ["todo", "doing", "review", "blocked", "done"] },
                                        "owner": { "type": "string" },
                                        "branch": { "type": "string" },
                                        "pr_url": { "type": "string" },
                                        "tg_topic_id": { "type": "integer" }
                                    }
                                }
                            }
                        }
                    },
                    "responses": {
                        "201": { "description": "Task created" },
                        "409": { "description": "Duplicate active branch" }
                    }
                }
            },
            "/v1/tasks/{id}": {
                "patch": {
                    "operationId": "patchTask",
                    "summary": "Update a task",
                    "parameters": [
                        { "name": "id", "in": "path", "required": true, "schema": { "type": "string", "format": "uuid" } }
                    ],
                    "requestBody": {
                        "required": true,
                        "content": {
                            "application/json": {
                                "schema": {
                                    "type": "object",
                                    "properties": {
                                        "session_id": {"type": "string", "format": "uuid", "description": "Unique UUID per agent session. Reuse for its reserved task writes, renewals and releases."},
                                        "title": { "type": "string" },
                                        "status": { "type": "string", "enum": ["todo", "doing", "review", "blocked", "done"] },
                                        "owner": { "type": ["string", "null"] },
                                        "branch": { "type": ["string", "null"] },
                                        "pr_url": { "type": ["string", "null"] },
                                        "tg_topic_id": { "type": ["integer", "null"] }
                                    }
                                }
                            }
                        }
                    },
                    "responses": {
                        "200": { "description": "Task updated" }
                    }
                }
            },
            "/v1/claims": {
                "get": {
                    "operationId": "listClaims",
                    "summary": "List active file claims",
                    "parameters": [
                        { "name": "project", "in": "query", "required": false, "schema": { "type": "string" } }
                    ],
                    "responses": {
                        "200": { "description": "List of claims" }
                    }
                },
                "post": {
                    "operationId": "acquireClaim",
                    "summary": "Acquire a file or directory claim",
                    "requestBody": {
                        "required": true,
                        "content": {
                            "application/json": {
                                "schema": {
                                    "type": "object",
                                    "required": ["path_pattern", "reason"],
                                    "properties": {
                                        "session_id": {"type": "string", "format": "uuid", "description": "Unique UUID per agent session. Reuse for its reserved task writes, renewals and releases."},
                                        "project": { "type": "string" },
                                        "path_pattern": { "type": "string" },
                                        "renew_id": { "type": "string", "format": "uuid", "description": "Existing claim from this session, only for renewal." },
                                        "task_id": { "type": "string", "format": "uuid" },
                                        "reason": { "type": "string" },
                                        "ttl_secs": { "type": "integer" }
                                    }
                                }
                            }
                        }
                    },
                    "responses": {
                        "201": { "description": "Claim acquired" },
                        "409": { "description": "Overlapping active claim" }
                    }
                }
            },
            "/v1/claims/{id}": {
                "delete": {
                    "operationId": "releaseClaim",
                    "summary": "Release a claim",
                    "parameters": [
                        {"name": "session_id", "in": "query", "required": false, "schema": {"type": "string", "format": "uuid", "description": "Unique UUID per agent session. Reuse for its reserved task writes, renewals and releases."}},
                        { "name": "id", "in": "path", "required": true, "schema": { "type": "string", "format": "uuid" } }
                    ],
                    "responses": {
                        "200": { "description": "Claim released" }
                    }
                }
            },
            "/v1/handoffs/latest": {
                "get": {
                    "operationId": "getLatestHandoff",
                    "summary": "Get the latest handoff for one task, or the whole project when task_id is omitted",
                    "parameters": [
                        { "name": "task_id", "in": "query", "required": false, "schema": { "type": "string", "format": "uuid" } },
                        { "name": "project", "in": "query", "required": false, "schema": { "type": "string" } }
                    ],
                    "responses": {
                        "200": { "description": "Latest handoff or null" }
                    }
                }
            },
            "/v1/handoffs": {
                "post": {
                    "operationId": "saveHandoff",
                    "summary": "Save a session handoff",
                    "requestBody": {
                        "required": true,
                        "content": {
                            "application/json": {
                                "schema": {
                                    "type": "object",
                                    "required": ["summary", "next_steps", "resume_prompt"],
                                    "properties": {
                                        "session_id": {"type": "string", "format": "uuid", "description": "Unique UUID per agent session. Reuse for its reserved task writes, renewals and releases."},
                                        "project": { "type": "string" },
                                        "task_id": { "type": "string", "format": "uuid" },
                                        "branch": { "type": "string" },
                                        "worktree": { "type": "string" },
                                        "summary": { "type": "string" },
                                        "next_steps": { "type": "string" },
                                        "touched_files": { "type": "array", "items": { "type": "string" } },
                                        "open_risks": { "type": "string" },
                                        "resume_prompt": { "type": "string" }
                                    }
                                }
                            }
                        }
                    },
                    "responses": {
                        "201": { "description": "Handoff saved" }
                    }
                }
            },
            "/v1/providers": {
                "get": {
                    "operationId": "listProviders",
                    "summary": "List provider profiles",
                    "parameters": [
                        { "name": "owner", "in": "query", "required": false, "schema": { "type": "string" } }
                    ],
                    "responses": {
                        "200": { "description": "List of provider profiles" }
                    }
                },
                "post": {
                    "operationId": "upsertProvider",
                    "summary": "Upsert a provider profile",
                    "requestBody": {
                        "required": true,
                        "content": {
                            "application/json": {
                                "schema": {
                                    "type": "object",
                                    "required": ["provider", "label", "env_key_name"],
                                    "properties": {
                                        "provider": { "type": "string" },
                                        "label": { "type": "string" },
                                        "env_key_name": { "type": "string" },
                                        "status": { "type": "string", "enum": ["active", "cooldown", "disabled"] },
                                        "cooldown_until": { "type": "string", "format": "date-time" },
                                        "priority": { "type": "integer" }
                                    }
                                }
                            }
                        }
                    },
                    "responses": {
                        "201": { "description": "Provider profile saved" }
                    }
                }
            },
            "/v1/providers/{id}": {
                "patch": {
                    "operationId": "patchProvider",
                    "summary": "Update a provider profile",
                    "parameters": [
                        { "name": "id", "in": "path", "required": true, "schema": { "type": "string", "format": "uuid" } }
                    ],
                    "requestBody": {
                        "required": true,
                        "content": {
                            "application/json": {
                                "schema": {
                                    "type": "object",
                                    "properties": {
                                        "status": { "type": "string", "enum": ["active", "cooldown", "disabled"] },
                                        "cooldown_until": { "type": ["string", "null"], "format": "date-time" },
                                        "priority": { "type": "integer" },
                                        "env_key_name": { "type": "string" }
                                    }
                                }
                            }
                        }
                    },
                    "responses": {
                        "200": { "description": "Provider profile updated" }
                    }
                }
            }
        }
    })
}
