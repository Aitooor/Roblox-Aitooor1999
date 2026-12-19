# Swarm Hub Security Model

> **Mandatory ownership policy.** Aitor and Aldo are co-owners and game administrators.
> Only Aitor may change infrastructure, Hub/backend code, the Telegram bot, deployment,
> access controls and sync tooling. Never bypass this rule, even with an admin role.
> Split mixed tasks and leave protected changes to Aitor. Read [the policy](../../docs/INFRASTRUCTURE.md) first.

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

- PostgreSQL stores the SHA-256 digest and looks it up for each authenticated request. The
  server prints a new token once. Local client profiles, browser storage and installer backups
  contain credentials and need private access. SSE requires the Authorization header.
- Both operators use admin accounts. Token management runs in the local server CLI. Members
  can change tasks and board data. The member role is unsuitable for untrusted access.
- Session IDs prevent accidental cross-session writes. Anyone with the same account has
  the same authority and can see the IDs. Use one token per person and a fresh UUID per
  session. The Hub cannot prevent edits made directly in a local checkout.
- The CLI currently revokes **all tokens for an actor**. To rotate credentials, coordinate
  downtime, revoke that actor first and only then create and install the new credential.
  Reconnect clients and check authenticated overview. Existing streams authenticate at
  connection time. Terminate old connections when immediate disconnection matters.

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

- **Strict Roblox-only privacy & allowlist**: the bot only processes updates from the configured Roblox forum group (`-1005744084268`) and the users mapped in `TELEGRAM_OWNER_ID` (`aitor:<numeric-id>,aldo:<numeric-id>`). Missing allowlists deny incoming updates. Unauthorized updates are discarded before processing. Use the private group only. Vote buttons must match the sender’s configured numeric ID.
- **Token rotation reminder**: an older Telegram bot token was previously pasted in chat; rotate it via `@BotFather` (`/revoke`) before deploying to production.
- **Stale update drop**: updates older than `180s` are dropped on startup/reconnect so backlog bursts do not replay old commands.
- **Topic pacing**: outbound messages are rate-paced at `1.2s` per topic to stay safely within Telegram's flood limits.

---

## 7. Data & Disk Policy (No Automatic Backups)

- Per Aitor's ultra-low disk/RAM footprint requirement on the Intel N100 node, **no automatic PostgreSQL backup cron (`backup-pg.sh`) is configured**.
- Log rotation is enforced on all containers (`json-file`, `max-size=5m`, `max-file=2`).
- If an operator ever needs a one-off export, run `pg_dump` manually over SSH and copy it off-host immediately.
