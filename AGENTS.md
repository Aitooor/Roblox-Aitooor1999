# AGENTS.md

> **Mandatory ownership policy.** Aitor and Aldo are co-owners and game administrators.
> Only Aitor may change infrastructure, Hub/backend code, the Telegram bot, deployment,
> access controls, sync tooling, and **critical repository documentation** (`README.md`,
> `AGENTS.md`, `CHANGELOG.md`, `MODULES.md`, `docs/`, `hub/docs/`). Never bypass this rule,
> even with an admin role. Split mixed tasks and leave protected changes to Aitor. Read
> [the policy](docs/INFRASTRUCTURE.md) first.

Self-contained instructions for any AI agent (or human) working in this repository.
Do not depend on external agent-memory systems (OpenCode project memory, Engram) or on the
archived `OpenCode-Roblox` repository: everything needed is here, in `docs/`, or in git history.
When you learn something durable, write it here or in `docs/` and commit it.

## Project

The **Roblox GameFramework**: a Luau framework to build complete Roblox games from composable
capabilities, plus the games built with it.

- Stack: Luau, Roblox Studio, Rojo, Wally, Rokit, Selene, StyLua, Luau LSP.
- Remote: `https://github.com/Aitooor/Roblox` (private).
- Roblox Community (target group for all published games): **`Aura67 Games`** — both **Aitor** and **Aldo** are administrators with full permissions.
- Canonical checkout on Aitor's Windows machine: `E:\Aitor\Roblox`. Other clones (for example an
  Antigravity scratch clone) are temporary and never the source of truth.
- The user speaks Spanish: answer the user in Spanish. Code, comments, docs and commits are English.

## Hard rules (non-negotiable)

1. **Server authority**: the client never decides truth (money, damage, inventory, final position).
   Validate every remote argument on the server.
2. **At most 100 lines per `.lua` and `.mjs` file.** Apply SOLID: one responsibility per module,
   `init.lua` as a composition root, submodules named by responsibility.
3. **`--!strict`** in every Luau module; annotate public APIs.
4. **LF line endings**, 4 spaces, double quotes, no semicolons (StyLua: `stylua.toml`).
5. **0 errors and 0 warnings in Selene**; clean StyLua.
6. **`ctx.get(...)`** for optional collaborators only in `Start`, never in `Init`.
7. **Zero cost**: free assets only (Creator Store `maxPrice=0`, CC0 kits).
8. **No secrets** in the repo, docs or logs: `.ROBLOSECURITY`, Open Cloud keys and tokens live in
   the OS keychain or Bitwarden.
9. **English** for code, comments, docs and commits (Conventional Commits).
10. **No artificial waits** (`sleep`, polling): check the real state or ask.
11. Before deleting or replacing something destructive, **make a backup (git)** and say so.

## Toolchain

Versions are pinned in `rokit.toml`:

```bash
rokit install
wally install
```

## Verify gate (must pass before every commit)

Windows, in Git Bash, with the Rokit and Luau binaries on `PATH`:

```bash
cd /e/Aitor/Roblox
export PATH="$HOME/.rokit/bin:$LOCALAPPDATA/luau/bin:$PATH"
./scripts/verify.sh
```

macOS/Linux:

```bash
cd <repo>
export PATH="$HOME/.rokit/bin:$PATH"
./scripts/verify.sh
```

It runs StyLua, Selene, a Rojo sourcemap/build of every project, Luau analyze, every pure spec,
every shell spec and every Node spec. It must end with `VERIFY OK` (exit 0). If a Roblox Studio
MCP is in use, save and close the place before running it.

## Layout

```
src/framework/core/         pure kernel (no Roblox APIs)
src/framework/platform/     Roblox bindings (Remotes, Players, Runner)
src/framework/capabilities/ the product: one folder per capability (shared/server/client)
src/games/                  the games: a manifest + two hosts per game
projects/                   one Rojo project per game
tests/                      pure Luau specs, shell specs, Node specs
scripts/                    tooling (verify, new-game, publish, MCP server)
hub/                        AldoAitor Swarm Hub (Rust + Postgres 17 + MCP/REST/Web UI/Telegram)
docs/                       guides, conventions, plans, specs
```

## Workflow

1. Read this file and the doc that matches the task (see the index below).
2. Before changing a capability, read its `shared/init.lua` descriptor and its realm modules;
   reuse the pure `shared/` logic instead of duplicating rules.
3. Make the smallest correct change, in small modules, with a spec when the logic is pure.
4. Run the verify gate.
5. **Aitor only:** keep `README.md`, `CHANGELOG.md` and active `docs/*.md` in sync whenever
   features, workflows or architecture change (Aldo's agents must never edit protected docs).
6. **Live MCP verification:** after gameplay or UI changes in `escapa-pueblo-test`, test all
   relevant combinations (roles × difficulties, menu doors × tabs × languages, and the full
   finale) in `Pueblo DEV` (`78512411467281`) with 0 console script errors. Never overwrite
   the official production place (`90894382439911`).
7. Commit with Conventional Commits (`feat(scope): ...`, `fix(scope): ...`,
   `refactor(scope): ...`). Push to `origin/main` when the user asked for it.
   Use **SemVer 2.0.0** (`MAJOR.MINOR.PATCH[-prerelease][+p<PlaceVersion>]`) as documented in
   `docs/CONVENTIONS.md` and `src/games/escapa-pueblo-test/shared/Version.lua`; never use a raw
   Roblox `PlaceVersion` (e.g., `v119`) as the release version name.
8. If the Swarm Hub MCP/API (`https://aldoaitor.casaarias.eu`) is configured, call `hub_overview`
   at session start, acquire locks with `claim_acquire` before editing hot files, and call
   `handoff_sync` + `board_post` before finishing or switching AI apps.
   Read `docs/COLLABORATION.md` before taking, reviewing or resuming a task. Fetch origin
   first and verify the referenced branch and SHA. Use a fresh session_id UUID, task
   reservation, named file claims and a separate worktree. Check mentions at milestones.
   When working under the shared Git sync workflow, publish verified commits to the private
   task branch with `python -I scripts/git-sync.py --share` before cross-PC handoff.
   Never auto-commit a development branch or publish main. The trusted worker may
   create unverified recovery commits only on isolated backup refs. Save work inside
   this checkout, including the current Studio XML copy in `studio-backups/`. Confirm
   the remote backup SHA before handing off unfinished work. Never rely on a local path.
   Keep Lumen paused pending Aldo's updated version.
   Always match the returned handoff to the requested task ID. A project-wide summary can
   belong to someone else's task. Keep credentials and unrelated conversations out of the Hub.

## Docs index

| Doc | What |
|---|---|
| `README.md` | what the project is and everyday commands |
| `MODULES.md` | one line per module: provides, realm, depends |
| `docs/INFRASTRUCTURE.md` | Aitor-only ownership policy for infrastructure and critical docs |
| `docs/escapa-pueblo/CIUDAD.md` | *En Este Pueblo* / Ciudad (Puerta Azul) mechanics, roles and DEV workflow |
| `docs/CONVENTIONS.md` | code, architecture and testing conventions |
| `docs/COLLABORATION.md` | two humans + many agents: worktrees, claims, PRs, Telegram topics |
| `docs/AI-PLAYBOOK.md` | how an AI builds a game with the MCP server |
| `docs/SETUP-COMPLETO.md` | Beginner-friendly Spanish onboarding guide for Aldo (Roblox stack + ChatGPT/AI Hub setup) |
| `hub/docs/SETUP-N100.md` | Ubuntu Server N100 Docker Compose deployment guide (Nginx + Cloudflare DNS script) |
| `hub/docs/CONNECT-AIS.md` | Copy-paste configs for Antigravity, Claude Code, Cursor, OpenCode, VS Code, and ChatGPT |
| `hub/docs/SECURITY.md` | Zero-RCE boundary, SHA-256 tokens, role matrix, HMAC webhook, and privacy guarantees |
| `docs/STUDIO-MCP.md` | connecting any AI client to Roblox Studio's MCP |
| `docs/guides/` | create a game, publish |
| `docs/specs/` | the framework design spec |
| `docs/plans/` | dated implementation plans |
| `CHANGELOG.md` | what changed, per version |

## Memory without external systems

Durable memory is the repository itself:

- decisions and conventions: this file and `docs/CONVENTIONS.md`;
- what changed and why: `CHANGELOG.md` plus Conventional Commits;
- designs: `docs/specs/`; implementation plans and status: `docs/plans/`;
- module inventory: `MODULES.md`.

Never store a secret in any of them.

## Roblox Studio MCP (optional)

Studio ships an MCP server; `docs/STUDIO-MCP.md` has the config for any client. An agent can only
use it if the client loaded it before the session started.
