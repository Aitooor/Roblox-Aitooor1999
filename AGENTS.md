# AGENTS.md

Self-contained instructions for any AI agent (or human) working in this personal repository.
Do not depend on external agent-memory systems (OpenCode project memory, Engram) or on the
archived `OpenCode-Roblox` repository: everything needed is here, in `docs/`, or in git history.
When you learn something durable, write it here or in `docs/` and commit it.

## Project

The **Roblox GameFramework** (personal fork for **`Aitooor1999`**): a Luau framework to build
complete Roblox games from composable capabilities, plus the games built with it.

- Stack: Luau, Roblox Studio, Rojo, Wally, Rokit, Selene, StyLua, Luau LSP.
- Remote: `https://github.com/Aitooor/Roblox-Aitooor1999` (personal).
- Roblox Target Account: **`Aitooor1999`** (personal account — do NOT create or publish games in `Aura67 Games` from this repository).
- Canonical checkout on Aitor's Windows machine: `E:\Aitor\Roblox-Aitooor1999`.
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
12. **Do NOT touch `E:\Aitor\Roblox`** or any `Aura67 Games` Roblox places (`78512411467281`,
    `90894382439911`) from this repository.
13. **Dual-experience convention (Prod + DEV):** Every new experience built in this repository
    MUST have **two** Roblox experiences under **`Aitooor1999`**:
    - Production: `<Experience Title>` (config in `projects/<slug>.publish.json`)
    - Development: `<Experience Title> DEV` (config in `projects/<slug>-dev.publish.json`)
    All iterative development, Studio saves, and playtesting happen on the **` DEV`** experience
    first; only verified releases promote to Production.

## Toolchain

Versions are pinned in `rokit.toml`:

```bash
rokit install
wally install
```

## Verify gate (must pass before every commit)

Windows, in Git Bash, with the Rokit and Luau binaries on `PATH`:

```bash
cd /e/Aitor/Roblox-Aitooor1999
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
scripts/                    tooling (verify, new-game, publish, storefront)
mcp/                        zero-dependency Node MCP server (roblox-gamefactory)
docs/                       guides, conventions, plans, specs
```

## Workflow

1. Read this file and the doc that matches the task (see the index below).
2. Before changing a capability, read its `shared/init.lua` descriptor and its realm modules;
   reuse the pure `shared/` logic instead of duplicating rules.
3. Make the smallest correct change, in small modules, with a spec when the logic is pure.
4. Run the verify gate.
5. Keep `README.md`, `CHANGELOG.md` and active `docs/*.md` in sync whenever features, workflows
   or architecture change.
6. **Live MCP verification:** after gameplay or UI changes, playtest the target **`Aitooor1999`**
   experience in Roblox Studio with 0 console script errors. Never touch `Aura67 Games` places.
7. Commit with Conventional Commits (`feat(scope): ...`, `fix(scope): ...`,
   `refactor(scope): ...`). Push to `origin/main` when the user asked for it.
   Use **SemVer 2.0.0** (`MAJOR.MINOR.PATCH[-prerelease][+p<PlaceVersion>]`) as documented in
   `docs/CONVENTIONS.md`; never use a raw Roblox `PlaceVersion` (e.g., `v119`) as the release
   version name.

## Docs index

| Doc | What |
|---|---|
| `README.md` | what the project is and everyday commands |
| `docs/ARCHITECTURE-STANDARD.md` | permanent reuse, visual design (TIENDA/PREMIOS), SOLID, and multi-platform standard |
| `MODULES.md` | one line per module: provides, realm, depends |
| `docs/CONVENTIONS.md` | code, architecture and testing conventions |
| `docs/AI-PLAYBOOK.md` | how an AI builds a game with the MCP server |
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
