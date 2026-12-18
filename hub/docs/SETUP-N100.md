# Deploying Swarm Hub on Ubuntu Server (Intel N100)

This guide covers deploying `swarm-hub` on one of Aitor's Intel N100 mini PCs running Ubuntu Server, behind Cloudflare Tunnel, with an ultra-low CPU/RAM/disk footprint.

## Architecture Overview

- **Single subdomain**: `https://aldoaitor.casaarias.eu`
  - `/v1/*` — REST API & OpenAPI (`/v1/openapi.json`, `/v1/health`, etc.)
  - `/mcp` — Streamable HTTP MCP endpoint for AI clients
  - `/webhooks/github` — GitHub HMAC-SHA256 webhook receiver
  - `/ui` — Upcoming Web Admin UI
- **Zero open router ports**: Cloudflare Tunnel (`cloudflared`) connects outbound to Cloudflare Edge and routes internally to `http://swarm-hub:8787`. Any existing Nginx on port `443` stays completely untouched.
- **Ultra-low footprint**:
  - `postgres:17-alpine` tuned for minimal RAM/disk (`shared_buffers=32MB`, `work_mem=2MB`, `maintenance_work_mem=16MB`, `effective_cache_size=64MB`, `max_connections=15`, `wal_buffers=1MB`, `min_wal_size=16MB`, `max_wal_size=64MB`, `checkpoint_timeout=15min`).
  - Container memory limits: `postgres` (`128m`), `swarm-hub` (`64m`), `cloudflared` (`64m`).
  - Log rotation on all services: `json-file` with `max-size=5m` and `max-file=2`.
  - **No automatic backups**: PostgreSQL backup cron (`backup-pg.sh`) is intentionally omitted to conserve disk space.
- **Strict Roblox-only privacy**: the Telegram worker only processes updates from the configured Roblox forum group and allowlisted owner ID, and never reads unrelated chats.
- **Telegram Forum Topics (Zero-Command UX)**:
  - `Pensar Ideas`: any plain message auto-saves to the Hub board as `kind=idea`.
  - `Crear`: any plain message auto-creates a game/feature task (`todo`, branch `feat/<slug>`) with inline buttons to assign/cancel. The N100 remains strictly Zero-RCE: any connected AI reading the Hub (or an optional outbound runner on Aitor's dev PC) executes `roblox-gamefactory` + `verify.sh` and opens the PR.
  - `General`: any **Reply** to a bot alert posts directly back to the Hub board.
  - `Logs`: receives audit, file-lock, and CI/PR status messages.

---

## Step 1: Pick the Least-Loaded Mini PC

From your workstation (with SSH access to your N100 nodes), run:

```bash
bash hub/deploy/check-nodes.sh host1 host2 host3
```

Pick the node with the lowest CPU load, highest free RAM, and sufficient free disk space. SSH into that node and clone/pull `Aitooor/Roblox`.

---

## Step 2: Rotate the Telegram Bot Token

> **Important:** A previous Telegram bot token was pasted in chat during earlier setup. You **must** rotate it before going live.

1. Open `@BotFather` in Telegram.
2. Run `/revoke`, select `@roblox_aido_aitor_bot`, and generate a brand-new token.
3. Keep the new token only for `hub/deploy/.env` on the N100 server. Never commit it to Git.

---

## Step 3: Create the Cloudflare Tunnel

1. Open **Cloudflare Zero Trust** -> **Networks** -> **Tunnels** -> **Create a tunnel** (Cloudflared).
2. Name it (e.g. `roblox-swarm-hub`) and copy the **Tunnel Token** (`CLOUDFLARE_TUNNEL_TOKEN`).
3. Add a **Public Hostname**:
   - **Subdomain**: `aldoaitor`
   - **Domain**: `casaarias.eu`
   - **Service Type**: `HTTP`
   - **URL**: `swarm-hub:8787`
4. Verify no router port-forwarding rules are needed and any local Nginx on port `443` is untouched.

---

## Step 4: Configure `.env` and Run the Installer

On the chosen N100 node, inside the repository root:

```bash
cp hub/deploy/.env.example hub/deploy/.env
chmod 600 hub/deploy/.env
```

Edit `hub/deploy/.env` and fill in:
- `POSTGRES_PASSWORD` (strong random password)
- `CLOUDFLARE_TUNNEL_TOKEN` (from Step 3)
- `TELEGRAM_BOT_TOKEN` (the freshly rotated token from Step 2)
- `TELEGRAM_CHAT_ID` (`-1005744084268`)
- `TELEGRAM_OWNER_ID` (Aitor's numeric Telegram user ID)
- `GITHUB_WEBHOOK_SECRET` (strong random HMAC secret for GitHub)

Then run the Ubuntu installer:

```bash
bash hub/deploy/install-ubuntu.sh
```

This installs/verifies Docker & Docker Compose, builds/starts the `swarm-hub`, `postgres`, and `cloudflared` containers on the internal Docker network, and applies the low-footprint `docker-compose.yml` limits.

---

## Step 5: Create User Tokens (`aitor` and `aldo`)

Generate personal bearer tokens inside the running `swarm-hub` container:

```bash
docker compose -f hub/deploy/docker-compose.yml exec swarm-hub /app/swarm-hub token create --actor aitor --role admin
docker compose -f hub/deploy/docker-compose.yml exec swarm-hub /app/swarm-hub token create --actor aldo --role member
```

Copy each printed token immediately (only the SHA-256 hash is stored in PostgreSQL) and deliver Aldo's token securely.

---

## Step 6: Configure the GitHub Webhook

1. Go to `Aitooor/Roblox` -> **Settings** -> **Webhooks** -> **Add webhook**.
2. **Payload URL**: `https://aldoaitor.casaarias.eu/webhooks/github`
3. **Content type**: `application/json`
4. **Secret**: the exact `GITHUB_WEBHOOK_SECRET` from `hub/deploy/.env`.
5. **Which events**: select **Let me select individual events** and enable:
   - **Pull requests**
   - **Workflow runs**
   - **Check suites**
6. Save and confirm GitHub's ping delivery returns `200 OK`.

---

## Step 7: Verify Health & Footprint

1. Test the public endpoint:
   ```bash
   curl -fsS https://aldoaitor.casaarias.eu/v1/health
   ```
   Expected output:
   ```json
   {"ok":true}
   ```
2. Check live container RAM and CPU usage:
   ```bash
   docker stats --no-stream
   ```
   Confirm `postgres`, `swarm-hub`, and `cloudflared` stay well within their memory limits (`128m` / `64m` / `64m`).
3. Confirm no backup cron jobs are installed (`crontab -l`), matching the zero-automatic-backup disk policy.

---

## Step 8: Retiring Legacy `bot/`

Do **not** stop or remove the legacy `bot/` service until:
1. `https://aldoaitor.casaarias.eu/v1/health` returns `{"ok":true}`.
2. The new Rust Telegram worker inside `swarm-hub` responds to `/panel` and `/ahora` in the Roblox forum group (`-1005744084268`).
3. GitHub webhook notifications are confirmed arriving in the group.

Once verified live, disable the legacy `bot/` process so two pollers do not compete for Telegram `getUpdates`.
