# Connecting AI Clients to Swarm Hub

All AI coding tools and assistants connect to the single Streamable HTTP MCP endpoint:

- **MCP URL**: `https://aldoaitor.casaarias.eu/mcp`
- **Auth Header**: `Authorization: Bearer <TOKEN>`
- **Optional Client Header**: `X-Hub-Client: <app>` (helps identify which client/IDE posted an update)
- **ChatGPT / OpenAPI URL**: `https://aldoaitor.casaarias.eu/v1/openapi.json`

Replace `<TOKEN>` with your personal bearer token issued by `swarm-hub token create`. Never commit tokens to Git.

---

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

Run in your terminal (user or project scope):

```bash
claude mcp add --transport http swarm-hub https://aldoaitor.casaarias.eu/mcp \
  --header "Authorization: Bearer <TOKEN>" \
  --header "X-Hub-Client: claude-code"
```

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

## 5. VS Code (`.vscode/mcp.json`)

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
4. Add base instructions telling the GPT to call `hub_overview` at the start of every session and `handoff_sync` + `board_post` at the end.

---

## 7. Quota-Switch Workflow (10-Second AI Handoff)

When one AI hits its quota or rate limit:

1. **Before closing the outgoing AI** (or manually if it already hit the limit), ensure the latest state is saved with `handoff_sync` and summarized with `board_post`.
2. **Open the next AI client** (already connected to `/mcp`) and paste this 2-line resume prompt:

```text
Call `hub_overview` on Swarm Hub, read the latest active handoff and recent board posts.
Continue directly from that state, and call `handoff_sync` + `board_post` when you finish or pause.
```

---

## 8. Future Multi-Provider API Key Profile Model (`/v1/providers`)

To support switching or routing across model providers without exposing credentials:
- `/v1/providers` stores **profile metadata and environment variable names only** (e.g. `env_var: "ANTHROPIC_API_KEY"`), **never raw secrets or API keys**.
- Actual keys remain in the server/client host environment and are never returned over HTTP or MCP.
