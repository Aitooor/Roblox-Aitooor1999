# AldoAitor Swarm Hub — Architecture & Implementation Plan

**Status:** Approved / Implementing  
**Owner:** Aitor (`aitor`, admin) & Aldo (`aldo`, member)  
**Repository:** `Aitooor/Roblox`  
**Public Endpoint:** `https://aldoaitor.casaarias.eu`

---

## 1. Purpose & Design Principles

The **AldoAitor Swarm Hub** is a lightweight, zero-RCE coordination service for the `Aitooor/Roblox` monorepo. It coordinates:
- **Two humans:** Aitor (admin, switching across AI clients when quotas reset) and Aldo (member, using ChatGPT web/app or Codex).
- **Multiple AI clients:** Antigravity, ChatGPT Custom GPT Actions, Claude Code, Cursor, OpenCode, and VS Code, all sharing a single live project state.

Core principles:
1. **Zero RCE:** The Hub never exposes shell execution, git CLI execution, or host filesystem writes over HTTP or MCP. It stores structured coordination state only.
2. **GitHub holds code; Hub holds coordination:** Code lives in GitHub branches/PRs; the Hub tracks tasks, file locks, board messages, AI handoffs, and CI/PR events.
3. **Strict Roblox-only privacy:** The Hub and its Telegram bot only process `Aitooor/Roblox` coordination data and explicit Roblox group/owner messages; they never read unrelated chats or host files.
4. **Ultra-low CPU/RAM/disk footprint:** Designed to run unobtrusively on an Ubuntu Server Intel N100 mini PC alongside existing workloads, with no automatic backup cron jobs to conserve disk space.

---

## 2. Network & Deployment Architecture

- **Single public subdomain:** `https://aldoaitor.casaarias.eu`
  - `GET /v1/health` — unauthenticated liveness check (`{"ok":true}`)
  - `/v1/*` & `/v1/openapi.json` — REST API + OpenAPI 3.1 schema (for ChatGPT Custom GPT Actions & curl/scripts)
  - `/mcp` — Streamable HTTP Remote MCP endpoint (for Antigravity, Claude Code, Cursor, OpenCode, VS Code)
  - `/webhooks/github` — HMAC-SHA256 verified GitHub webhook receiver (PRs, workflow runs, check suites)
  - `/ui` — upcoming lightweight Web Admin UI
- **Cloudflare Tunnel (`cloudflared`):**
  - Outbound-only connection from Docker to Cloudflare Zero Trust (`aldoaitor.casaarias.eu` -> `HTTP` -> `http://swarm-hub:8787`).
  - **Zero router ports opened** and **Nginx on port 443 is completely untouched**.
  - Services communicate exclusively on the internal Docker bridge network `hub_net` with zero published host `ports:`.
- **Host selection:**
  - `hub/deploy/check-nodes.sh` probes candidate Ubuntu Server mini PCs over SSH (load average, free RAM, CPU cores, free disk on `/`, running Docker containers) and highlights the lowest-load node.

### Resource Tuning (`hub/deploy/docker-compose.yml`)

| Service | Image / Build | Memory Limit | Notes |
| --- | --- | --- | --- |
| `postgres` | `postgres:17-alpine` | `128m` | Tuned: `shared_buffers=32MB`, `work_mem=2MB`, `maintenance_work_mem=16MB`, `effective_cache_size=64MB`, `max_connections=15`, `wal_buffers=1MB`, `min_wal_size=16MB`, `max_wal_size=64MB`, `checkpoint_timeout=15min` |
| `swarm-hub` | Multi-stage Rust (`rust:1-slim-bookworm` -> `debian:bookworm-slim`) | `64m` | Non-root user `hub`, offline build (no `sqlx::query!` macros), binary at `/app/swarm-hub` |
| `cloudflared` | `cloudflare/cloudflared:latest` | `64m` | `tunnel --no-autoupdate run` |

- **Logging:** All services use `json-file` with `max-size: "5m"` and `max-file: "2"`.
- **Backups:** **Disabled by design** (no `backup-pg.sh` and no automatic backup cron) per Aitor's disk-space requirement.

---

## 3. Data Model (PostgreSQL 17 — 8 Tables)

1. `actors` — Registered human/system actors (`aitor` as `admin`, `aldo` as `member`), display metadata, active status.
2. `tokens` — SHA-256 hashed bearer tokens with role (`admin` / `member`), label (e.g. `primary`, `chatgpt`), creation/last-used/revocation timestamps.
3. `tasks` — Work items scoped to `DEFAULT_PROJECT` (`roblox`), status (`todo`, `in_progress`, `blocked`, `done`), assignee, branch, summary.
4. `file_locks` — Advisory locks on hot repo paths (e.g. `CHANGELOG.md`, `Game.lua`, `lumen/`) with owner, reason, and TTL/expiry; path traversal (`..`, absolute paths) rejected.
5. `board_messages` — Shared chronological feed of coordination updates, `[blocked]` alerts, and decisions.
6. `handoffs` — Cross-AI/cross-session state snapshots (`handoff_sync`) capturing current task, branch, next steps, open blockers, and client label so Aitor can switch AI tools in seconds when quota runs out.
7. `events` — Audit & webhook event log (GitHub PRs, CI check suites, token/lock lifecycle).
8. `provider_profiles` — Metadata registry for future multi-provider API key profiles storing **environment variable references only** (never raw API keys in PostgreSQL).

---

## 4. Interfaces & Security

### Authentication & Hardening
- Bearer tokens hashed with SHA-256 and verified with constant-time comparison.
- CLI token management inside the container:
  - `token create --actor <name> --role <admin|member> --label <label>`
  - `token revoke --actor <name>`
- Rate limiting (`RATE_LIMIT_PER_MIN=60` default) and request body cap (`MAX_BODY_BYTES=32768` default).
- GitHub webhook verified via `X-Hub-Signature-256` HMAC-SHA256 (`GITHUB_WEBHOOK_SECRET`).

### Dual Interface (MCP + REST)
- **Remote MCP (`/mcp`):** Exposes coordination tools (`hub_overview`, `task_*`, `lock_*`, `board_post`, `handoff_sync`, etc.) over Streamable HTTP with `Authorization: Bearer <TOKEN>` and optional `X-Hub-Client`.
- **REST (`/v1/*` + `/v1/openapi.json`):** Mirrors MCP capabilities for ChatGPT Custom GPT Actions and CLI/curl automation.
- **Upcoming Web Admin UI (`/ui`):** Read/manage tasks, locks, board, and handoffs directly from `https://aldoaitor.casaarias.eu/ui`.

---

## 5. Telegram Bot Redesign

- **Scope & Privacy:** Allowlisted strictly to the Roblox coordination group (`TELEGRAM_CHAT_ID=-1005744084268`) and owner (`TELEGRAM_OWNER_ID`). Drops stale updates (>180s) and paces topic messages (~1.2s/topic).
- **Commands & UX:**
  - `/panel` — Inline button dashboard (active tasks, locks, recent handoffs).
  - `/ahora` — Quick current-status snapshot.
  - `/nota <text>` — Post a quick note to the Hub board.
  - `/handoff` — View/create a quick handoff summary.
  - **Direct Reply** to `[blocked]` alerts — posts the human resolution back to the Hub board.
- **Cutover:** Legacy `bot/` in the repo remains untouched until the new Rust Telegram worker is verified live; old bot tokens previously shared in chat must be rotated via `@BotFather` (`/revoke`).

---

## 6. Phases & Verification Gates

| Phase | Deliverable | Verification Gate |
| --- | --- | --- |
| **Phase 1 — Hub Core & Schema** | `hub/` Rust crate (`axum` + `sqlx`), 8-table migrations, `/v1/*`, `/mcp`, `/webhooks/github`, Telegram worker, unit/integration tests | `cargo test` passes; `cargo clippy` clean |
| **Phase 2 — Container & N100 Deploy** | `hub/deploy/Dockerfile`, `docker-compose.yml` (low-footprint tuned), `.env.example`, `check-nodes.sh`, `install-ubuntu.sh` | `check-nodes.sh` identifies lowest-load N100; `install-ubuntu.sh` brings stack healthy; `https://aldoaitor.casaarias.eu/v1/health` returns `{"ok":true}`; `docker stats` within memory limits |
| **Phase 3 — Docs & Client Onboarding** | `docs/SETUP-COMPLETO.md` (Spanish), `hub/docs/SETUP-N100.md`, `hub/docs/CONNECT-AIS.md`, `hub/docs/SECURITY.md` | Aldo connects ChatGPT Actions; Aitor connects Antigravity/Claude/Cursor/OpenCode and tests `hub_overview` -> `handoff_sync` |
| **Phase 4 — Live Cutover & Web UI** | Telegram `/panel` live test, GitHub webhook delivery check, `/ui` admin view, retire legacy `bot/` | End-to-end PR/CI event -> Hub -> Telegram alert -> Reply roundtrip verified |
