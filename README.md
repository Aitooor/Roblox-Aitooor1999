# Roblox GameFramework

> **Mandatory ownership policy.** Aitor and Aldo are co-owners and game administrators.
> Only Aitor may change infrastructure, Hub/backend code, the Telegram bot, deployment,
> access controls, sync tooling, and **critical repository documentation** (`README.md`,
> `AGENTS.md`, `CHANGELOG.md`, `MODULES.md`, `docs/`, `hub/docs/`). Never bypass this rule,
> even with an admin role. Split mixed tasks and leave protected changes to Aitor. Read
> [the policy](docs/INFRASTRUCTURE.md) first.

Modular, server-authoritative, plug-and-play **Luau** framework for Roblox experiences — engineered so both human developers and any AI model (including lightweight models) can compose, verify, playtest, and ship Roblox games without rewriting core systems.

- **84 capabilities** under [`src/framework/capabilities/`](src/framework/capabilities) (including the Dopamine & Robux Microtransactions suite: `Combo`, `FloatingText`, `TreasureChest`, `RobuxStore`, `StatusEffects`, `ScreenJuice`, `Auras`, `FlashSale`, `LuckMeter`, `Party`, `SkillTree`, `GroupRewards`, `CollectionBook`, `OfflineEarnings`, `GlobalAnnounce`, `Bounties`, `Fishing`, `GiftShop`, `Enchants`, `DungeonRuns`, `Mastery`, `AutoSell`)
- **Roblox Community:** **`Aura67 Games`** (both Aitor & Aldo are administrators with full permissions)
- **12 genre presets** · **4 UI themes** · **7 camera modes** · **5 world biomes**
- **13 playable games** under [`src/games/`](src/games) (12 framework games + flagship multi-door experience **`escapa-pueblo-test`** — *En Este Pueblo*: `01 La Puerta Roja`, `02 Juegos de Ceredy`, `03 Ciudad • Apagón`; private Team Create `Pueblo DEV` `78512411467281`, official production `90894382439911`)
- **SOLID & strict Luau** (`--!strict`, `<= 100` lines/file enforced by Guard 7)
- **Zero-dependency MCP server** ([`mcp/`](mcp)) and **AldoAitor Swarm Hub** ([`hub/`](hub) — Rust + PostgreSQL + Remote MCP + REST + Web UI `/ui` + Telegram bot)

> **Quick links:** [`docs/SETUP-COMPLETO.md`](docs/SETUP-COMPLETO.md) (**guía paso a paso para Aldo y cualquier IA**) · [`AGENTS.md`](AGENTS.md) · [`MODULES.md`](MODULES.md) · [`CHANGELOG.md`](CHANGELOG.md) · [`docs/AI-PLAYBOOK.md`](docs/AI-PLAYBOOK.md) · [`docs/STUDIO-MCP.md`](docs/STUDIO-MCP.md) · [`hub/docs/SETUP-N100.md`](hub/docs/SETUP-N100.md)

---

## Architecture & Repository Layout

```text
.
├── src/
│   ├── framework/
│   │   ├── core/          # Pure kernel (bus, remotes, state, scheduler)
│   │   ├── platform/      # Roblox engine bindings
│   │   └── capabilities/  # 84 plug-and-play capabilities (shared / server / client)
│   ├── games/             # 12 games: thin manifest + server/client hosts (no duplicated logic)
│   ├── ui/                # Client UI primitives and theme helpers
│   └── test/              # Pure-Luau testkit and doubles (never mapped into games)
├── projects/              # One Rojo project file per game (<game>.project.json)
├── mcp/                   # Zero-dep Node MCP server (roblox-gamefactory, 14 tools)
├── hub/                   # AldoAitor Swarm Hub (Rust + Postgres 17 + Remote MCP + REST + Web UI /ui + Telegram bot)
├── scripts/               # CLI automation: new-game.sh, verify.sh, ship.sh, publish.mjs, storefront.mjs, inspect-kit.mjs
├── tests/                 # Pure Luau specs, shell composition specs, and Node API/SOLID contract guards
└── docs/                  # Conventions, AI playbook, Studio MCP guide, game & publish guides
```

### Core Principles

1. **Server owns the truth**: clients only render state and send intents/requests.
2. **Data-driven game manifests**: each game declares its capabilities, theme, presets, and data tables without duplicating framework code.
3. **SOLID `<= 100` lines/file**: large modules are split into focused single-responsibility files and locked by Guard 7 in [`tests/scripts/api-contract.spec.mjs`](tests/scripts/api-contract.spec.mjs).
4. **Strict Luau everywhere**: `--!strict`, Selene clean, StyLua formatted.

---

## Quick Start & Toolchain

Tool versions are pinned in [`rokit.toml`](rokit.toml) and packages in [`wally.toml`](wally.toml):

```bash
rokit install
wally install
```

On Windows (Git Bash), ensure Rokit and Luau binaries are on `PATH`:

```bash
export PATH="$HOME/.rokit/bin:$LOCALAPPDATA/luau/bin:$PATH"
```

### Everyday Commands

```bash
./scripts/verify.sh                                                   # Full gate: StyLua + Selene + Rojo (12 games) + Luau + Node/Shell specs
./scripts/new-game.sh <slug> --preset <preset>                        # Scaffold a new game from a genre preset
rojo serve projects/orb-rush.project.json                             # Live-sync a game into Roblox Studio
rojo build projects/orb-rush.project.json -o build/orb-rush.rbxlx     # Build a .rbxlx place file
luau tests/capabilities/ActionCameraSpec.spec.luau                    # Run a single pure-Luau capability spec
```

---

## Genre Presets (12)

| Preset | Target Genre / Loop |
| :--- | :--- |
| `simulator` | Pet/tool progression, currency multipliers, rebirths, zones & shop |
| `endless-collectathon` | Continuous orb/coin spawning, magnets, boosts & leaderboards |
| `timed-rounds` | Lobby queue, countdown rounds, scoring & podium/summary |
| `roguelike-arena` | Wave combat, auto-attack/abilities, skill drafts & boss bars |
| `tycoon` | Plot claiming, droppers, conveyors, upgraders & blueprints |
| `obby` | Checkpoints, stage progression, hazards, skips & cosmetics |
| `pvp-arena` | Matchmaking, combat hitboxes, loadouts, kill feed & rankings |
| `tower-defense` | Path waves, turret placement/upgrades, base HP & wave rewards |
| `survival-horror` | Day/night cycle, stamina/resource meters, enemies & safe zones |
| `party-minigames` | Rotating minigame rounds, lobby intermission & winner podium |
| `sandbox-rp` | Plots/housing, emotes, NPCs, dialogue, vehicles/mounts & weather |
| `minimal` | Bare kernel + HUD/feedback starter for custom architectures |

---

## Included Games (13)

| Game | Project | Game | Project |
| :--- | :--- | :--- | :--- |
| `archer-arena` | [`projects/archer-arena.project.json`](projects/archer-arena.project.json) | `neon-obby` | [`projects/neon-obby.project.json`](projects/neon-obby.project.json) |
| `blade-clash` | [`projects/blade-clash.project.json`](projects/blade-clash.project.json) | `nightfall-survival` | [`projects/nightfall-survival.project.json`](projects/nightfall-survival.project.json) |
| `coin-rush` | [`projects/coin-rush.project.json`](projects/coin-rush.project.json) | `orb-rush` | [`projects/orb-rush.project.json`](projects/orb-rush.project.json) |
| `collect-an-orb` | [`projects/collect-an-orb.project.json`](projects/collect-an-orb.project.json) | `party-royale` | [`projects/party-royale.project.json`](projects/party-royale.project.json) |
| `cyber-defense` | [`projects/cyber-defense.project.json`](projects/cyber-defense.project.json) | `sky-tycoon` | [`projects/sky-tycoon.project.json`](projects/sky-tycoon.project.json) |
| `escapa-pueblo-test` | [`docs/escapa-pueblo/CIUDAD.md`](docs/escapa-pueblo/CIUDAD.md) *(En Este Pueblo: 01 La Puerta Roja, 02 Ceredy, 03 Ciudad)* | `sunset-haven` | [`projects/sunset-haven.project.json`](projects/sunset-haven.project.json) |
| `lumen` | [`projects/lumen.project.json`](projects/lumen.project.json) *(paused pending Aldo's update)* | | |

---

## AI & Automation Tooling

- **GameFactory MCP ([`mcp/server.mjs`](mcp/server.mjs))**: Zero-dependency Node MCP server exposing **14 tools** — including `recommend_blueprint`, capability/preset inspection, and game scaffolding — so any AI assistant can assemble valid games deterministically.
- **Roblox Studio MCP**: Workflow for opening built `.rbxlx` places, running playtests, inspecting runtime errors, and capturing screenshots. See [`docs/STUDIO-MCP.md`](docs/STUDIO-MCP.md).
- **Swarm Hub** records Telegram ideas, queues tasks from Crear and stores per-task handoffs. The Rust worker runs on the N100. Development and verification stay on the workstations.
- **Git sync** fetches all task branches and fast-forwards clean main checkouts. See [collaboration](docs/COLLABORATION.md) for branch sharing, setup, recovery and safeguards.

---

## Quality Gate & Conventions

`./scripts/verify.sh` must exit `0` (`VERIFY OK`) before every commit. It runs:

1. `stylua --check .` (4-space indent, double quotes, LF line endings)
2. `selene src/` (0 errors, 0 warnings)
3. `rojo sourcemap` + `rojo build` for all **12 games**
4. `luau-analyze` on pure trees + all pure-Luau specs in `tests/`
5. Shell composition specs + Node contract specs in `tests/scripts/`, including **8 permanent guards** in [`tests/scripts/api-contract.spec.mjs`](tests/scripts/api-contract.spec.mjs) (`<= 100` lines/file enforced globally across both `src/framework/` and `mcp/`)

### Critical Require Rules

- **`shared/` modules**: always use `require("./Submodule")` for siblings (never `script.Parent`, because `luau-analyze` and headless `luau` tests have no `script`).
- **`server/init.lua` and `client/init.lua`**: always use `require(script.<Submodule>)` (enforced by Guard 6).
- **Helper modules inside `server/` or `client/`**: always use `require(script.Parent.<Other>)`.

### Generated & Ignored Files (Never Committed)

`build/`, `Packages/`, `ServerPackages/`, `DevPackages/`, `sourcemap.json`, `.local/`, `globalTypes.d.luau`, `*.rbxl`, `*.rbxlx`.

---

## Documentation Index

- [`AGENTS.md`](AGENTS.md) — Agent & contributor entry point and core rules
- [`MODULES.md`](MODULES.md) — Capability catalog and module reference
- [`CHANGELOG.md`](CHANGELOG.md) — Release history (semantic versioning)
- [`docs/INFRASTRUCTURE.md`](docs/INFRASTRUCTURE.md) — Aitor-only ownership policy for infrastructure and critical docs
- [`docs/escapa-pueblo/CIUDAD.md`](docs/escapa-pueblo/CIUDAD.md) — *En Este Pueblo* / Ciudad (Puerta Azul) architecture, roles and DEV workflow
- [`docs/CONVENTIONS.md`](docs/CONVENTIONS.md) — Coding style, `--!strict`, and commit conventions
- [`docs/COLLABORATION.md`](docs/COLLABORATION.md) — Multi-agent / branch workflow
- [`docs/AI-PLAYBOOK.md`](docs/AI-PLAYBOOK.md) — Step-by-step recipe for AI-assisted game creation
- [`docs/STUDIO-MCP.md`](docs/STUDIO-MCP.md) — Playtesting and visual verification with Roblox Studio MCP
- [`docs/guides/how-to-create-a-game.md`](docs/guides/how-to-create-a-game.md) — Creating a new game from scratch or preset
- [`docs/guides/how-to-publish.md`](docs/guides/how-to-publish.md) — Publishing places and storefront metadata
