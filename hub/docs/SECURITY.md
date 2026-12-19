# Swarm Hub Security Model

`swarm-hub` is a coordination service (tasks, file locks, handoffs, board messages, audit logs, and status notifications) strictly for the `Aitooor/Roblox` repository (`Aura67 Games`). It is designed with a minimal attack surface behind Cloudflare Edge and the existing Nginx reverse proxy on `casa-salon-1`.

---

## 1. Zero-RCE Guarantee

- `swarm-hub` exposes **no shell execution**, **no `git` execution**, and **no host filesystem read/write** over HTTP or MCP.
- All state lives in PostgreSQL. Compromise of an API token cannot execute commands on the N100 host or modify local checkouts.

---

## 2. Network Boundary

- **Cloudflare Edge + Nginx (`casa-salon-1`)**: traffic hits Cloudflare (proxied `A` record updated by `/home/scripts/update_vault_casaarias_eu.sh`) and is terminated on `casa-salon-1` by Nginx with the `*.casaarias.eu` Cloudflare Origin certificate, proxying only to `127.0.0.1:8787`.
- `postgres` (`:5432`) communicates strictly over the internal Docker bridge network with **zero published host ports**.
- Single public hostname: `https://aldoaitor.casaarias.eu` (`/v1/*`, `/mcp`, `/webhooks/github`, and `/ui/*`).

---

## 3. Authentication, Roles & Token Lifecycle

- **Hashing**: Bearer tokens are generated with high entropy, **SHA-256 hashed** before storage, and verified using **constant-time comparison**. Plaintext tokens are shown once at creation and never stored.
- **Role Matrix**:
  - `admin` (`aitor` and `aldo`): full access to coordination endpoints, token/admin operations, lock overrides, and CRUD across tasks/ideas/messages in `Aitooor/Roblox` (`Aura67 Games`).
  - `member`: optional restricted role if additional collaborators are added later.
- **Instant Revocation**:
  ```bash
  docker compose -f hub/deploy/docker-compose.yml exec swarm-hub /app/swarm-hub token revoke --actor <actor>
  ```
- **Rotation Procedure**:
  1. Create a new token for the actor (`token create --actor <actor> --role <role>`).
  2. Update the actor's AI client config / Custom GPT.
  3. Revoke the old token (`token revoke ...` or by token ID).

---

## 4. Input & Abuse Protections

- **Rate limiting**: `60 req/min` default per client/token to prevent accidental AI polling loops or abuse.
- **Request body cap**: `32 KB` maximum payload size on API/MCP requests.
- **Path validation**: lock/task file paths reject path traversal (`..`) and absolute paths (e.g. `/etc/...`, `C:\...`).

---

## 5. GitHub Webhook Verification

- `POST /webhooks/github` verifies the `X-Hub-Signature-256` header using **HMAC-SHA256** against `GITHUB_WEBHOOK_SECRET` with constant-time comparison.
- Unsigned or invalidly signed payloads are rejected with `401 Unauthorized`.

---

## 6. Telegram Worker Privacy & Hardening

- **Strict Roblox-only privacy & allowlist**: the bot only processes updates from the configured Roblox forum group (`-1005744084268`) and Aitor's allowlisted `TELEGRAM_OWNER_ID`. Unrelated private chats or groups are ignored and never logged or stored.
- **Token rotation reminder**: an older Telegram bot token was previously pasted in chat; rotate it via `@BotFather` (`/revoke`) before deploying to production.
- **Stale update drop**: updates older than `180s` are dropped on startup/reconnect so backlog bursts do not replay old commands.
- **Topic pacing**: outbound messages are rate-paced at `1.2s` per topic to stay safely within Telegram's flood limits.

---

## 7. Data & Disk Policy (No Automatic Backups)

- Per Aitor's ultra-low disk/RAM footprint requirement on the Intel N100 node, **no automatic PostgreSQL backup cron (`backup-pg.sh`) is configured**.
- Log rotation is enforced on all containers (`json-file`, `max-size=5m`, `max-file=2`).
- If an operator ever needs a one-off export, run `pg_dump` manually over SSH and copy it off-host immediately.
