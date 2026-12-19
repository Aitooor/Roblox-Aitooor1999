# Connecting AI Clients to Swarm Hub

> **Mandatory ownership policy.** Aitor and Aldo are co-owners and game administrators.
> Only Aitor may change infrastructure, Hub/backend code, the Telegram bot, deployment,
> access controls and sync tooling. Never bypass this rule, even with an admin role.
> Split mixed tasks and leave protected changes to Aitor. Read [the policy](../../docs/INFRASTRUCTURE.md) first.

All AI coding tools and assistants connect to the single Streamable HTTP MCP endpoint:

- **MCP URL**: `https://aldoaitor.casaarias.eu/mcp`
- **Auth Header**: `Authorization: Bearer <TOKEN>`
- **Optional Client Header**: `X-Hub-Client: <app>` (helps identify which client/IDE posted an update)
- **ChatGPT / OpenAPI URL**: `https://aldoaitor.casaarias.eu/v1/openapi.json`

Replace `<TOKEN>` with your personal bearer token issued by `swarm-hub token create`. Never commit tokens to Git.

---

## Workstation setup

Use Python 3.11+ and Git. Open each intended client once, close it while configuring and run
the installer from the repository root in your own OS profile. Use `.\scripts\setup-hub.ps1`
on Windows or `bash scripts/setup-hub.sh` on macOS/Linux. Enter the personal token at the
hidden prompt or use `SWARM_HUB_TOKEN` from a private secret manager. With `-Actor aldo` or
`--actor aldo` the installer can read that actor's existing ignored token file. Use `aitor`
for Aitor. An actor file takes priority over an ambient token. The installer verifies `/v1/me` and rejects a different identity before writing any profile. Avoid command-line token arguments.

Preview with `-DryRun` or `--dry-run`. Use `-NoSync` or `--no-sync` for client-only setup.
Windows sets up the [Git schedule](../../docs/COLLABORATION.md). Unix runs one sync and
supports `python3 -I scripts/git-sync.py --watch`. Rerun to rotate credentials. Changed files
get a private sibling backup. Both profiles and backups can contain plaintext credentials.
Protect them, keep them out of Git and remove obsolete backups after validation. If a
custom profile cannot be parsed safely, setup reports it without replacing it.

Restart the clients. Confirm `hub_overview` returns `Aitooor/Roblox` in each client.
The script handles existing Codex TOML, OpenCode JSON/JSONC, Cursor, Antigravity, Claude
Code user profiles and VS Code user MCP settings. Custom profile paths need manual setup.
Configure ChatGPT separately below.

## 1. Antigravity

Add `swarm-hub` to your Antigravity MCP configuration:

```json
{
  "mcpServers": {
    "swarm-hub": {
      "serverUrl": "https://aldoaitor.casaarias.eu/mcp",
      "headers": {
        "Authorization": "Bearer <TOKEN>",
        "X-Hub-Client": "antigravity"
      }
    }
  }
}
```

---

## 2. Claude Code

Use the installer above for the user profile. Check the connection with `claude mcp list`.
Keep the authorization header out of command history.

---

## 3. Cursor (`~/.cursor/mcp.json`)

```json
{
  "mcpServers": {
    "swarm-hub": {
      "url": "https://aldoaitor.casaarias.eu/mcp",
      "headers": {
        "Authorization": "Bearer <TOKEN>",
        "X-Hub-Client": "cursor"
      }
    }
  }
}
```

---

## 4. OpenCode (`opencode.json`)

```json
{
  "$schema": "https://opencode.ai/config.json",
  "mcp": {
    "swarm-hub": {
      "type": "remote",
      "url": "https://aldoaitor.casaarias.eu/mcp",
      "headers": {
        "Authorization": "Bearer <TOKEN>",
        "X-Hub-Client": "opencode"
      }
    }
  }
}
```

---

## 5. VS Code (user MCP settings)

```json
{
  "servers": {
    "swarm-hub": {
      "type": "http",
      "url": "https://aldoaitor.casaarias.eu/mcp",
      "headers": {
        "Authorization": "Bearer <TOKEN>",
        "X-Hub-Client": "vscode"
      }
    }
  }
}
```

*(VS Code prompts or reads `${input:...}` if you prefer not to store `<TOKEN>` in a tracked `.vscode/mcp.json`; keep personal tokens in user settings or gitignored files.)*

---

## 6. ChatGPT Custom GPT Actions (for Aldo / Web & Mobile)

1. Go to **Explore GPTs -> Create -> Actions -> Create new action**.
2. Click **Import from URL** and enter:
   ```text
   https://aldoaitor.casaarias.eu/v1/openapi.json
   ```
3. Under **Authentication**:
   - Type: **API Key**
   - Auth Type: **Bearer**
   - API Key: `<TOKEN>`
4. Use the Action names in the imported schema. Start with `getOverview`, reserve the task
   with `acquireClaim` on `.hub/tasks/<task_id>`, then read `getLatestHandoff` with that ID.
   Use a new session_id UUID for each worker and repeat it for renewals, releases, reserved
   task writes and checkpoints. Check the returned task ID. Use `patchTask`, `saveHandoff`, `postMessage` and `releaseClaim`
   to pass work to a reviewer. Re-import the schema after upgrading to enable the task filter
   and `searchHub`. The Action alone cannot read a local worktree or run tests.

---

## 7. Quota-Switch Workflow (10-Second AI Handoff)

When one AI hits its quota or rate limit:

1. **Before closing the outgoing AI** (or manually if it already hit the limit), ensure the latest state is saved with `handoff_sync` and summarized with `board_post`.
2. **Open the next AI client** (already connected to `/mcp`) and paste this 2-line resume prompt:

```text
Call `hub_overview`, identify my task, then use `handoff_sync` in get mode with its task_id and verify the ID.
Continue directly from that state, and call `handoff_sync` + `board_post` when you finish or pause.
```

---

## 8. Future Multi-Provider API Key Profile Model (`/v1/providers`)

To support switching or routing across model providers without exposing credentials:
- `/v1/providers` stores **profile metadata and environment variable names only** (e.g. `env_var: "ANTHROPIC_API_KEY"`), **never raw secrets or API keys**.
- Actual keys remain in the server/client host environment and are never returned over HTTP or MCP.
