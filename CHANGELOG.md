# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

- Added fixed-page menus, original navigation models, readable HUD counters and dynamic egg odds.
- Added server-validated zone travel, return pads, themed landmarks and lightweight income updates.
- Added capped coin-pack purchase tiers and idempotent receipt grants. Product IDs require
  separate DEV and production configuration before purchases can be enabled.

- Added the shared Simulator UI preset, responsive HUD layout, modal and dialog surfaces,
  and reusable button feedback. Migrated Grow a Brainrot Egg's HUD and panels.
- Moved the player health indicator clear of the compact menu rail and included Settings in
  gamepad tab navigation.

## [10.0.0-beta1] — Grow a Brainrot Egg

- Added a free first hatch, guided nest feeding and rotating progression challenges.
- Rebirth retains pets. Zone access persists. Paid pad hatches, zone unlocks and rebirth use single-use confirmations.
- Fixed passive friend income and legacy starter stats. Pet previews now use the same models as plots.

## [0.6.0-beta]

### Added — Grow a Brainrot Egg! [METEOR]
- **Brainrot Fusion Machine & 3D FUSE Pedestal:** Atomic 3-to-1 mutation fusion (`normal -> gold -> ice -> neon -> rainbow -> galaxy -> glitch`) via `FusionRules` + `FusionService` + `FuseCreature` remote, recalculating `baseCps` from `Mutations.lua` multipliers, refreshing plot displays, and broadcasting global announcements on `galaxy`/`glitch` fusions; added glowing 3D `FUSE` station (`PlazaProps`, `OpenTab = "fuse"`) and chain-fusable `FusePanel` UI tab (`HudBar`, `ModalRender`, `ModalStore`) with `EggFusion.spec.luau`.
- **Daily Quests & 12-Language i18n:** 4 UTC-resetting daily quests (`smash_20`, `hatch_5`, `boss_10`, `fuse_1`) via `Quests` + `QuestService` + `ClaimQuest` remote, auto-tracked across `MeteorDamage`, `Hatching`, `PlazaBoss`, and `FusionService`, rendered as live progress + 1-click claim `QuestCards` inside the Rewards tab, with 7 new keys localized across all 12 languages (`LocalePack` + `LocaleExtra`) and `EggQuests.spec.luau`.

## [0.5.0-beta]

### Added — Grow a Brainrot Egg! [METEOR]
- **Gameplay & Progression:** Bulk egg buying (`x1`/`x5`/`x10` with server-validated `EggBulk`), Collection Book milestones (`5`/`10`/`15`/`20` discovered creatures granting coins, eggs, and permanent stacking luck via `CollectionRewards` + `ClaimMilestone`), `super_magnet` Auto-Smash toggle (`PetOptions("autoSmash")` + 0.9s plot loop), `TeleportPlot` (`"plaza"`/`"plot"`), and server-authoritative 1-for-1 creature trading (`TradeService` + `TradeAction`), plus unit specs (`EggMilestones.spec.luau`, `EggBulk.spec.luau`).
- **3D Cosmic World & Visuals:** Neon-trimmed Plaza-to-Plot bridges, archways, and corner pillars (`PlotDecor`), interactive Plaza booths and glass-domed Plot Incubator with `OpenTab` `ProximityPrompt`s (`PlazaProps`), faceted crystal meteor clusters with mutation billboards (`MeteorPart`), expressive Brainrot creatures with rarity halos and CPS overhead tags (`CreatureSpawn`/`CreatureDetails`), and Mega-Meteor Boss arena floor ring, pulsing light, and orbiting shards (`BossArenaVfx`/`PlazaBoss`).
- **Client UI & Dopamine UX:** Compact K/M/B/T number formatting (`NumberFormat`), live weather & active boost timer pills plus mobile-safe 1-click PLOT/PLAZA teleport (`StatusBanner`/`HudController`), bulk egg controls, Collection Milestone claim cards, Auto-Smash toggle, Trade tab (`TradePanel`), 3D station prompt opener (`PromptOpener`), live hit combo counter (`ComboMeter`), Legendary/Mythic/Secret hatch flash banners (`HatchReveal`), and 10 new i18n keys across all 12 locales (`LocalePack`).

- Enabled fulfillment for the full developer product catalog (`instant_hatch`, `server_meteor_shower`, `server_glitch_boss`, `flash_sale`, and `gift_vip` with VIP duplicate compensation).

- Synchronized weather across servers. Friday and Saturday replace clear skies with a weekly featured climate. RELEASE grants three spins once per profile.

- Banana Astronaut is now available as an R15 skin.

- One egg costs 20% fewer coins every half hour. The server rejects stale displayed prices after rotation.

- Added Neon Cyber Cat, ambient music with a pause button, rising combo pitch, break and coin sounds, button clicks, boss alerts and rare hatch cues.

- Nearby visible creatures hop locally as a unit. Falling meteors leave a short trail in their mutation color.

- Gamepad Y toggles the tools menu. LB and RB cycle through the seven tabs, B closes the panel, and focus stays inside the panel even on read-only tabs.

- Grow a Brainrot Egg now has 12 locales for the core HUD, tutorial, egg controls, daily rewards and season cards. Claimed rewards are distinct from equipped items.

- The plaza now has evening lighting, stars, soft bloom and mutation-colored meteor bursts. Modal updates restore the selected controller button.

- Added the Oni Meteor Samurai R15 model, a seven-day UTC login streak and single-use event codes. The METEOR code grants two spins.

- Three in-world scoreboards refresh every three seconds with current server leaders for coins, rebirths and boss damage.

- The collection can refresh the 12 highest earners on display. Super Magnet owners can opt in to sell new duplicate normal commons for 30 seconds of base income. First copies and mutations are kept.

- Egg reveals now show the hatch result, rarity and localized mutation. Missing avatar models cannot be purchased with coins or equipped. Sparse ownership and playtime flags use string keys for client updates.

- Grow a Brainrot Egg adds 20 free and premium season tiers, scrolling rewards, four stall prompts, a rotating avatar showcase and daily VIP spins with a gold badge, chat prefix and aura.

- Grow a Brainrot Egg now builds Star Explorer and Crystal Miner from R15 model files. The plaza lies flat and its spawn pad is ready before framework startup.

- Ciudad now uses shorter streets, tracks survivors around corners and shows a single next objective. Guards can restore power if every citizen is down. The light pistol is hidden outside active Casa and Noche play without consuming inventory.

### Added
- **SemVer 2.0.0 versioning policy** (`docs/CONVENTIONS.md`, `AGENTS.md`, `src/games/escapa-pueblo-test/shared/Version.lua`): established `MAJOR.MINOR.PATCH[-prerelease][+p<PlaceVersion>]` with *Escapa de este pueblo* baseline `0.9.0-dev`, runtime `ReplicatedStorage:GetAttribute("GameVersion")`, and unit tests (`tests/games/Version.spec.luau`). Roblox `PlaceVersion` is now build metadata only (`+p<N>`).
- **Ciudad / Distrito 67 (`escapa-pueblo-test`, PR `#10`):**
  - Distinct roles (**Ingeniería**, **Guardia**, **Mensajero**) with `[F]` / gamepad `Y` skill shortcut and always-visible cooldown pill (`⏳ Xs`).
  - Guardia `1×` auto-shield feedback (`🛡️ ¡ESCUDO ACTIVADO! +300` pts + `2s` immunity).
  - Recurring ~45s dynamic waves (`Tranvía Fantasma`, `Lluvia de Panes ×2`, `Apagón Relámpago ×2`), near-miss bonus (`+150` pts), and glowing `PAN 0/7` → `SIX SEVEN` streak bar.
  - 3D neon `FaroSello` column + `🎯 SELLO 1/3` Billboard in Phase 2 and live `🚪 PORTÓN • X m` marker in Phase 3.
  - Shuffled neighbourhood interiors and power routes, telegraphed Vigía charges, and 15-second team extraction into Phase 2 Pueblo `Noche` with El Vigía.
- **Dynamic multi-door title screen & tabbed `CÓMO JUGAR`** (`Interface.lua`, `Idiomas.lua`): rotating `01 / 02 / 03` door pill and 4-tab rules guide (`GENERAL`, `01 ROJA`, `02 CEREDY`, `03 CIUDAD`) with full `ES`, `EN` and `PT` translations.

### Changed
- **Lethal Vigía collision:** removed the Turbo/Frenzy Bonk parry and wall-crash self-stun so colliding with El Vigía outside safe zones catches/eliminates the player (Guardia's `1×` auto-shield still saves once). Balanced base chase speeds (`16 / 23 / 33`).
- Shared the Pueblo HUD palette and voting controls across all three doors.
- Updated `docs/INFRASTRUCTURE.md`, `README.md`, `AGENTS.md`, `docs/COLLABORATION.md` and `docs/escapa-pueblo/CIUDAD.md`; marked critical repository documentation (`.md` governance/reference files) as Aitor-only.
- Moved the Roblox flight sweep out of the pure Luau tree, keeping the runtime path.
  Typed continuation reservations and added replay group tests to RoomVote.

### Fixed
- Deferred restoring `EnEstePueblo` until Ciudad's exit/defeat overlay closes (`1.5s` win / `4.5s` defeat) to eliminate banner overlap.
- Fixed `Ciudad/init.lua` role label typo (`Civil` → `Mensajero`).
- Pueblo waits up to 12 seconds for final choices and continues as soon as everyone responds.
  Replaying the Red Door keeps the previous difficulty. Votes during Night are ignored.

## [3.10.1] - 2026-12-19

- Keep both game co-owners as admins. Reserve infrastructure paths and provider changes for Aitor and pause automatic Git updates across protected paths.

- Identify the workstation installer on the authenticated identity request so the production edge accepts it. Cover the outbound request headers in the setup regression test.

## [3.10.0] - 2026-12-19

- Verify installer identity via `/v1/me`, bind Telegram votes to mapped numeric accounts, fetch current ideas by sequence and redact updates.
- Apply lock events directly in the browser, reduce API calls and reject ambiguous path wildcards.

- Add session-scoped claims, protected task changes, subtasks, active branch uniqueness and addressed board queries. Migration 0003 requires a single Roblox project and unique active branches.
- Update the live lock countdown, task comparisons and Telegram refresh events. Use bearer headers for SSE. Require the Telegram user allowlist and support `/handoff <task-id>`.
- Add a PostgreSQL coordination regression test, installer rotation fixtures and two-clone Git sync tests.
- Share the Python 3.11 installer across Windows and Unix. Add workstation fetch, clean fast-forward and opt-in private task branch publishing. Keep GitHub Actions manual.

- Restore the latest handoff for a specific task across MCP, REST, GPT Actions and the web UI.
- Require explicit claim renewal by ID for the same actor, path and task, including concurrent sessions under one account.
- Document task reservations, independent reviews and quota handoffs. Expose search in the Actions schema.

## [3.9.4] - 2026-12-19

### Added
- **`hub_search` MCP tool** (`hub/src/mcp/tools.rs`): exposes PostgreSQL full-text search across tasks and board messages (now 9 MCP tools).
- **Roblox Community documented** (`AGENTS.md`, `README.md`, `docs/SETUP-COMPLETO.md`, `hub/src/mcp/protocol.rs`): explicitly targets **`Aura67 Games`** with both Aitor and Aldo as administrators with full permissions.

### Changed
- Aligned `hub/docs/SETUP-N100.md` and `hub/docs/SECURITY.md` with the live `casa-salon-1` deployment (existing Nginx + Cloudflare wildcard cert + DDNS script, no `cloudflared`, legacy `bot/` retired).

## [3.9.3] - 2026-12-19

### Added
- **Hub Audit & FTS search** (`hub/migrations/0002_fts.sql`, `hub/src/api/routes.rs`, `hub/src/store/`): PostgreSQL `tsvector` GIN full-text search (`GET /v1/search?q=`) and read-only audit log (`GET /v1/audit`).
- **Web UI upgrades** (`hub/src/ui/index.html`): inline edit & inline delete confirmation (no `prompt()`/`confirm()`), task owner filter chips + quick `Start`/`Done` buttons, new `/ui/logs` subpage (English paths + `EN`/`ES`/`AR` i18n), and live presence `editing` indicator (`✎`).
- **Strict repo scoping** (`hub/src/mcp/protocol.rs`): MCP `initialize` instructions explicitly scope the Hub strictly to `Aitooor/Roblox`.

### Changed
- **Fixed manual CI** (`.github/workflows/verify.yml`): replaced missing `rokit-org/setup-rokit@v1` with official Rokit installer script (kept `workflow_dispatch:` only so zero automatic minutes are consumed).
- **Removed legacy Node bot** (`bot/`, `tests/scripts/telegram.spec.mjs`): fully replaced by the live Rust Telegram worker in `hub/src/telegram/`. Updated Guard 8 in `tests/scripts/api-contract.spec.mjs` and `README.md`.

## [3.9.2] - 2026-12-19

### Added
- **Interactive Telegram `/panel` CRUD** (`hub/src/telegram/{format,handler}.rs`, `hub/src/store/`, `hub/src/api/routes.rs`): drill into tasks/ideas/locks/board, assign owners, change status, rename/edit text, promote ideas to tasks, acquire/release locks, create new tasks/ideas/notes, and delete items directly from inline buttons.
- **Redesigned Web UI (`/ui`)** (`hub/src/ui/index.html`): clean dark-mode layout with sidebar navigation, search filter (`/`), live SSE status, Kanban + list toggle for tasks, full CRUD on tasks/ideas/board/locks, idea voting badges, handoff resume-prompt copy button, and provider profiles table.
- **Plug-and-play setup scripts** (`scripts/setup-hub.ps1`, `scripts/setup-hub.sh`): auto-detects installed AI apps (Antigravity, VS Code, Cursor, Codex, OpenCode, Claude Code) on Windows/macOS/Linux, creates `.bak` backups, wires `https://aldoaitor.casaarias.eu/mcp`, and checks the Roblox toolchain.

## [3.9.1] - 2026-12-19

### Changed
- **Telegram `Logs` live activity stream** (`hub/src/telegram/worker.rs`): mirrors startup, every backend `HubEvent` (`MessagePosted`, `TaskChanged`, `ClaimAcquired`, `ClaimReleased`, `HandoffSaved`), and every handled/errored bot interaction (token-redacted, 1.2s paced) into the `Logs` topic.
- **Deployment for `casa-salon-1` Nginx** (`hub/deploy/docker-compose.yml`): binds `swarm-hub` strictly to `127.0.0.1:8787` for existing Nginx proxying with the `*.casaarias.eu` Cloudflare Origin cert; `cloudflared` moved under optional `profiles: ["tunnel"]`.

## [3.9.0] - 2026-12-19

### Added
- **AldoAitor Roblox Swarm Hub** (`hub/`): lightweight Rust (`axum` + `sqlx`) + PostgreSQL 17 coordination hub exposed solely over Cloudflare Tunnel at `https://aldoaitor.casaarias.eu` (zero router ports, Nginx on 443 untouched, zero RCE, no automatic backups, low CPU/RAM/disk tuning).
- **Dual API**: REST `/v1/*` + `/v1/openapi.json` (for ChatGPT Custom GPT Actions), live SSE `/v1/events`, secret scrubbing, active-branch uniqueness check, GitHub HMAC-SHA256 webhook (`/webhooks/github`), and Streamable HTTP Remote MCP (`/mcp`) with 8 tools (`hub_overview`, `board_read`, `board_post`, `task_list`, `task_upsert`, `claim_acquire`, `claim_release`, `handoff_sync`).
- **Visual Web Admin UI** (`hub/src/ui/`): zero-dependency dark-mode Spanish dashboard embedded at `/ui` with live SSE updates, metrics, 5-column Kanban tasks, Swarm Board, Aitor/Aldo idea voting, TTL locks, handoff resume-prompt copy button, and `provider_profiles`.
- **Redesigned Telegram bot** (`hub/src/telegram/`): zero-command `Pensar Ideas` (dual voting Aitor/Aldo + promote to `Crear`), zero-command `Crear` (auto-queued game tasks with inline buttons), `General` (alerts + direct *Reply*), `Logs`, and `/panel`, `/ahora`, `/nota`, `/handoff`.
- **Deployment & onboarding**: `hub/deploy/` (`Dockerfile`, low-footprint `docker-compose.yml`, `check-nodes.sh`, `install-ubuntu.sh`, `.env.example`), Spanish AI-executable onboarding guide [`docs/SETUP-COMPLETO.md`](docs/SETUP-COMPLETO.md), [`hub/docs/SETUP-N100.md`](hub/docs/SETUP-N100.md), [`hub/docs/CONNECT-AIS.md`](hub/docs/CONNECT-AIS.md), and [`hub/docs/SECURITY.md`](hub/docs/SECURITY.md).

## [3.8.0] - 2026-12-18

### Added
- **Mastery** (`src/framework/capabilities/Mastery/`): per-player skill and weapon mastery tracks (`LevelMath`, `Levels`, `MasteryRows`) with exponential XP curves, multi-level-up carry-over, milestone unlocks, persistence sync, and `MASTERY` UI tab (83rd capability).
- **AutoSell** (`src/framework/capabilities/AutoSell/`): per-player loot auto-sell filter (`FilterTypes`, `Filter`, `FilterRows`) with rarity toggles, `KeepLocked` protection, optional `Economy` payouts, persistence sync, and `AUTO-SELL` UI tab (84th capability).
- Headless Luau unit tests in `tests/capabilities/MasterySpec.spec.luau` and `tests/capabilities/AutoSellSpec.spec.luau`.

## [3.7.0] - 2026-12-18

### Added

- **Enchants** capability (81st): rerollable enchantment slots (`Sharpness`, `Fortune`, `Swiftness`, `CritMaster`, `Vampiric`, `Midas`, `Overlord`, tiers `I`..`V`) with slot lock protection, scaling reroll cost, and `ENCHANT` UI tab.
- **DungeonRuns** capability (82nd): keyed dungeon/raid difficulty selector (`Normal`, `Hard`, `Nightmare`, `Hell`) with clear prerequisites, HP/reward scaling, best clear times, and `DUNGEON` UI tab.
- **Guard 8 (Node SOLID)**: `tests/scripts/api-contract.spec.mjs` now enforces `<= 100` lines/file across every non-data `.mjs` file in `mcp/` and `bot/`.
- **Recommender v3.7** (`mcp/lib/recommender-data.mjs`): added `GlobalAnnounce`, `Bounties`, `Fishing`, `GiftShop`, `Enchants`, and `DungeonRuns` hints.

## [3.6.0] - 2026-12-18

### Added

- **80 Plug-and-Play Capabilities Milestone** (all `<= 100` lines/file under Global Guard 7):
  - **GlobalAnnounce** (77th): queued server-wide animated celebration ribbon (`info`, `epic`, `legendary`, `mythic`, `secret`, `robux`).
  - **Bounties** (78th): escalating Wanted bounty & streak claim system with Top Wanted `BOUNTY` tab.
  - **Fishing** (79th): timing-bar fishing minigame (`perfect` / `good` / `miss`), weight & 2.5x shiny multipliers, and optional `LuckMeter` bias.
  - **GiftShop** (80th): social Robux gifting to other players in the server with `MarketplaceService` and `GIFT` UI tab.

## [3.5.0] - 2026-12-18

### Added

- **CollectionBook** capability (75th): completionist Index with discovery deduplication, completion percentage, milestone rewards, and `INDEX` UI tab.
- **OfflineEarnings** capability (76th): idle/tycoon "Welcome Back!" payout calculator with min/max time clamping, VIP multiplier, and 1-click claim modal.
- **Recommender** (`mcp/lib/recommender.mjs` + `recommender-data.mjs`, `<= 100` lines each): added `SkillTree`, `GroupRewards`, `CollectionBook`, and `OfflineEarnings` hints.

### Changed

- Modularized `mcp/lib/presets.mjs` (1,520 lines) into `themes.mjs`, `presets-casual.mjs`, `presets-progression.mjs`, `presets-competitive.mjs`, `presets-social.mjs`, and a 30-line `presets.mjs` facade.

## [3.4.0] - 2026-12-18

### Added

- **SkillTree** capability (73rd): branching talent & upgrade tree with prerequisite rank gating, exponential rank cost scaling, stat bonus totals, partial respec refunds, and `TALENTS` UI tab.
- **GroupRewards** capability (74th): Roblox Group Chest (`IsInGroup` with dev-safe `GroupId == 0` fallback) + community Like-Goal milestone rewards and `GROUP` UI tab.

### Changed

- SOLID refactoring (`<= 100` lines/file) of `mcp/lib/generator.mjs` (11 modules) and `mcp/server.mjs` (10 modules including tool schemas & executor).

## [3.3.0] - 2026-12-18

### Added

- **LuckMeter** capability (71st): stacks personal luck sources (`base`, `aura`, `boost`, `vip`, `party`) with global Server Luck Surges (`x2`, `x3`, `x5 SUPER LUCK!`) and a pulsing golden HUD pill.
- **Party** capability (72nd): co-op squads (up to 4 players) with escalating Friend Bonus (`+10%` per member up to `+40%`), leader transfer on leave, and `PARTY` UI tab.
- **Recommender** (`mcp/lib/recommender.mjs`): added `Auras`, `FlashSale`, `LuckMeter`, and `Party` hints.

### Changed

- SOLID refactoring (`<= 100` lines/file) of `mcp/lib/assets.mjs` (3 modules) and `mcp/lib/external-kits.mjs` (3 modules).

## [3.2.0] - 2026-12-18

### Added

- **Auras** capability (69th): collectible RNG glowing 3D character auras (`common`..`secret`, `1 in 2`..`1 in 10,000`) with coin & luck multipliers, neon ring + particle FX, and `AURAS` UI tab.
- **FlashSale** capability (70th): rotating server-wide FOMO flash deals with live stock counter, countdown banner, duplicate-buy guard, and 1-click purchase.
- **Dopamine & Robux Preset Wiring** (`mcp/lib/presets.mjs`): flagship presets (`roguelike-arena`, `simulator`, `pvp-arena`, `obby`) now compose `Combo`, `FloatingText`, `TreasureChest`, `StatusEffects`, `ScreenJuice`, and `RobuxStore` out of the box.

### Changed

- SOLID refactoring (`<= 100` lines/file) of `mcp/lib/registry.mjs` (3 modules) and `mcp/lib/runner.mjs` (2 modules).

## [3.1.0] - 2026-12-18

### Added

- **StatusEffects** capability (67th): timed buffs & debuffs (`speed`, `frenzy`, `shield`, `luck`, `burn`, `freeze`, `poison`) with stacking, DoT ticks, stat multipliers, and HUD pills.
- **ScreenJuice** capability (68th): non-blocking `TweenService` screen flash/vignette, camera FOV punch, and escalating `comboPitch` math.
- **Dopamine & Robux Recommender** (`mcp/lib/recommender.mjs`): recommends `Combo`, `FloatingText`, `TreasureChest`, `RobuxStore`, `StatusEffects`, and `ScreenJuice` from Spanish & English prompts.

### Changed

- SOLID refactoring (`<= 100` lines/file) of `src/framework/core/Capability.lua` (5 modules).
- **100% Framework Guard 7**: upgraded `tests/scripts/api-contract.spec.mjs` to enforce `<= 100` lines across **every `.lua` file in `src/framework/`** (`core/`, `platform/`, and all 68 capabilities).

## [3.0.0] - 2026-12-18

### Added

- **Dopamine & Robux Microtransactions Suite** (brings total to **66 plug-and-play capabilities**, all `<= 100` lines/file under Global Guard 7):
  - `Combo`: streak counter, escalating tiers (`x1` -> `x5.0 FEVER MODE!`), decay timer, server multiplier API, and animated `TweenService` Fever HUD.
  - `FloatingText`: 3D world-space animated popups (`normal`, `crit`, `coin`, `xp`, `heal`, `fever`, `lucky`) with `UIStroke` and arc-fade tweens.
  - `TreasureChest`: high-dopamine chest/crate opening with pity threshold, suspense shake, rarity light beam (`common`..`mythic`), and burst particles.
  - `RobuxStore`: plug-and-play Robux microtransactions (`bundle` with bonus %, `pass` permanent perks, one-time `starter` pack, impulse `boost`) with `MarketplaceService` integration and `ROBUX` UI tab.

## [2.29.0] - 2026-12-18

### Changed

- SOLID refactoring (`<= 100` lines/file) of `Analytics/server/init.lua` (3 modules), `Audio/client/init.lua` (2 modules), `Environment/server/init.lua` (3 modules), `Pets/client/init.lua` (2 modules), and `Feedback/shared/Panel.lua` (4 modules including `Toasts.lua` and `init.lua`).
- **100% Global Guard 7**: upgraded `tests/scripts/api-contract.spec.mjs` to enforce `<= 100` lines across every `.lua` file in `src/framework/capabilities/` (all 62 capabilities).

## [2.28.0] - 2026-12-18

### Changed

- SOLID refactoring (`<= 100` lines/file) of `Quests/server/init.lua` (3 modules), `Persistence/shared/Schema.lua` (5 modules including `init.lua`), `AssetKit/server/init.lua` (3 modules), `Inventory/client/init.lua` (2 modules), and `AutoAttack/shared/Targeting.lua` (3 modules including `init.lua`).

### Added

- Guard 7 now covers `Quests/server`, `Persistence/shared`, `AssetKit/server`, `Inventory/client`, and `AutoAttack/shared`.

## [2.27.0] - 2026-12-18

### Changed

- SOLID refactoring (`<= 100` lines/file) of `DailyRewards/server/init.lua` (2 modules), `Lobby/shared/Queue.lua` (4 modules including `init.lua`), `VipChat/shared/Tags.lua` (5 modules including `init.lua`), and `Settings/client/init.lua` (2 modules).

### Added

- Guard 7 now covers `DailyRewards/server`, `Lobby/shared`, `VipChat/shared`, and `Settings/client`.

## [2.26.0] - 2026-12-18

### Changed

- SOLID refactoring (`<= 100` lines/file) of `Combat/shared/Hitbox.lua` (5 modules including `init.lua`), `Trading/client/init.lua` (2 modules), `PlaytimeRewards/shared/Gifts.lua` (5 modules including `init.lua`), and `Achievements/server/init.lua` (3 modules).

### Added

- Guard 7 now covers `Combat/shared`, `Trading/client`, `PlaytimeRewards/shared`, and `Achievements/server`.

## [2.25.0] - 2026-12-18

### Changed

- SOLID refactoring (`<= 100` lines/file) of `Combat/server/init.lua` (3 modules), `DayEvents/shared/Schedule.lua` (6 modules including `init.lua`), `SeasonPass/server/init.lua` (3 modules), and `Collectables/shared/Plan.lua` (5 modules including `Claim.lua` and `init.lua`).

### Added

- Guard 7 now covers `Combat/server`, `DayEvents/shared`, `SeasonPass/server`, and `Collectables/shared`.

## [2.24.0] - 2026-12-18

### Changed

- SOLID refactoring (`<= 100` lines/file) of `Monetization/shared/Catalog.lua` (4 modules including `Receipts.lua` and `init.lua`), `Codes/shared/Registry.lua` (5 modules including `init.lua`), `Abilities/server/init.lua` (2 modules), and `RunLoop/server/init.lua` (3 modules).

### Added

- Guard 7 now covers `Monetization/shared`, `Codes/shared`, `Abilities/server`, and `RunLoop/server`.

## [2.23.0] - 2026-12-18

### Changed

- SOLID refactoring (`<= 100` lines/file) of `Environment/shared/Spec.lua` (6 modules including `DayCycle.lua` and `init.lua`), `Npc/shared/Dialog.lua` (4 modules including `init.lua`), `Monetization/server/init.lua` (3 modules), and `Audio/shared/Mix.lua` (6 modules including `init.lua`).

### Added

- Guard 7 now covers `Environment/shared`, `Npc/shared`, `Monetization/server`, and `Audio/shared`.

## [2.22.0] - 2026-12-18

### Changed

- SOLID refactoring (`<= 100` lines/file) of `Tutorial/shared/Steps.lua` (6 modules including `init.lua`), `BossBar/client/init.lua` (3 modules), `Zones/shared/Gates.lua` (5 modules including `init.lua`), and `Shop/shared/Offers.lua` (7 modules including `Checkout.lua` and `init.lua`).

### Added

- Guard 7 now covers `Tutorial/shared`, `BossBar/client`, `Zones/shared`, and `Shop/shared`.

## [2.21.0] - 2026-12-18

### Changed

- SOLID refactoring (`<= 100` lines/file) of `VipChat/server/init.lua` (3 modules), `Shop/server/init.lua` (3 modules), `Trading/shared/Session.lua` (6 modules including `init.lua`), and `Gacha/server/init.lua` (3 modules).

### Added

- Guard 7 now covers `VipChat/server`, `Shop/server`, `Trading/shared`, and `Gacha/server`.

## [2.20.0] - 2026-12-18

### Changed

- SOLID refactoring (`<= 100` lines/file) of `Lobby/client/init.lua` (2 modules), `Vfx/shared/Presets.lua` (5 modules including `init.lua`), `Crafting/server/init.lua` (3 modules), and `RunLoop/client/init.lua` (3 modules).

### Added

- Guard 7 now covers `Lobby/client`, `Vfx/shared`, `Crafting/server`, and `RunLoop/client`.

## [2.19.0] - 2026-12-18

### Changed

- SOLID refactoring (`<= 100` lines/file) of `Achievements/shared/Catalog.lua` (5 modules including `init.lua`), `Quests/shared/Board.lua` (5 modules including `init.lua`), `SeasonPass/shared/Tiers.lua` (5 modules including `init.lua`), and `Rebirth/shared/Prestige.lua` (6 modules including `init.lua`).

### Added

- Guard 7 now covers `Achievements/shared`, `Quests/shared`, `SeasonPass/shared`, and `Rebirth/shared`.

## [2.18.0] - 2026-12-18

### Changed

- SOLID refactoring (`<= 100` lines/file) of `Leaderboard/server/init.lua` (3 modules), `PlaytimeRewards/server/init.lua` (3 modules), `Lobby/server/init.lua` (4 modules), and `Zones/server/init.lua` (3 modules).

### Added

- Guard 7 now covers `Leaderboard/server`, `PlaytimeRewards/server`, `Lobby/server`, and `Zones/server`.

## [2.17.0] - 2026-12-18

### Changed

- SOLID refactoring (`<= 100` lines/file) of `Enemies/shared/Waves.lua` (5 modules including `init.lua`), `Gacha/shared/Odds.lua` (5 modules including `init.lua`), `Npc/server/init.lua` (3 modules), and `Ui/shared/` (`Theme.lua` + `Menu.lua`, 5 modules).

### Added

- Guard 7 now covers `Enemies/shared`, `Gacha/shared`, `Npc/server`, and `Ui/shared`.

## [2.16.0] - 2026-12-18

### Changed

- SOLID refactoring (`<= 100` lines/file) of `Settings/shared/Prefs.lua` (5 modules including `init.lua`), `Vfx/client/init.lua` (3 modules), `Crafting/shared/Recipes.lua` (5 modules including `init.lua`), and `Pets/shared/Catalog.lua` (6 modules including `init.lua`).

### Added

- Guard 7 now covers `Settings/shared`, `Vfx/client`, `Crafting/shared`, and `Pets/shared`.

## [2.15.0] - 2026-12-18

### Changed

- SOLID refactoring (`<= 100` lines/file) of `Obby/server/init.lua` (5 modules), `Tutorial/client/init.lua` (5 modules), `AutoAttack/server/init.lua` (3 modules), and `Persistence/server/init.lua` (5 modules including existing backends).

### Added

- Guard 7 now covers `Obby/server`, `Tutorial/client`, `AutoAttack/server`, and `Persistence/server`.

## [2.14.0] - 2026-12-18

### Changed

- SOLID refactoring (`<= 100` lines/file) of `ActionCamera/shared/CameraSpec.lua` (5 modules), `Worldgen/shared/Layout.lua` (6 modules), `Inventory/server/init.lua` (5 modules), and `Trading/server/init.lua` (5 modules).

### Added

- Guard 7 now covers `ActionCamera/shared`, `Worldgen/shared`, `Inventory/server`, and `Trading/server`.

## [2.13.0] - 2026-12-18

### Changed

- SOLID refactoring of the remaining queued legacy modules into `<= 100`-line submodules: `Abilities/client` (7 files), `Gacha/client` (5 files), and `Tycoon/server` (5 files).

### Added

- Guard 7 now covers `Abilities/client`, `Gacha/client`, and `Tycoon/server`.
- Telegram bot effect runner (`bot/lib/effects.mjs` + `bot/server.mjs`) executing `start` (worktree), `verify` (`./scripts/verify.sh`), and `pr` (`git push` + `gh pr create`) with unit tests in `tests/scripts/telegram.spec.mjs`.

## [2.12.0] - 2026-12-18

### Added

- Abstract `Attributes` capability (`shared/Types.lua`, `shared/Points.lua`, `shared/Derive.lua`, `server/Store.lua`, `server/init.lua`, `client/init.lua`), all <= 100 lines and covered by Guard 7.
- Lumen 0.8.4 data modules (`src/games/lumen/data/Stats.lua`, `Cards.lua`, `Items.lua`) and exact parity specs (`AttributesPoints.spec.luau`, `AttributesDerive.spec.luau`).

## [2.11.0] - 2026-12-18

### Changed

- SOLID refactoring of `SkillDraft/client/init.lua` into focused modules: style look-ups, panel
  construction, rarity badge, card builder, keyboard shortcuts, and offer handling.

### Added

- Guard 7 now covers `SkillDraft/client`.

## [2.10.0] - 2026-12-18

### Changed

- SOLID refactoring of `Tycoon/shared/Blueprint.lua` into focused modules: types, defaults, field
  validation, catalog normalisation, queries, and a stable facade.

### Added

- Guard 7 now covers `Tycoon/shared`.

## [2.9.0] - 2026-12-18

### Changed

- SOLID refactoring of `Obby/shared/Course.lua` into focused modules: types, defaults, field
  validation, part normalisers, checkpoint normalisation, catalog composition, queries, and a
  stable facade.

### Added

- Guard 7 now covers `Obby/shared`.

## [2.8.0] - 2026-12-18

### Changed

- SOLID refactoring of `Inventory/shared/Bag.lua` into focused modules: types, defaults, stat
  validation, catalog normalisation, state operations, derived summaries, and a stable facade.

### Added

- Guard 7 now covers `Inventory/shared`.

## [2.7.0] - 2026-12-18

### Changed

- SOLID refactoring of `Pets/server` into eight submodules of at most 100 lines each: companion model,
  primitive fallback, follow loop, replicated state, buy/equip actions, and player binding.

### Added

- Guard 7 now covers `Pets/server`.

## [2.6.0] - 2026-12-18

### Changed

- SOLID refactoring of `Feedback/client`, `TowerDefense/server`, `Collectables/server`, and `ActionCamera/client`
  into submodules of at most 100 lines each.
- `Collectables` mounts its pickup source through `Mount.lua`, shares the live-chunk sweep with `World.lua`, and
  keeps the round reset in `Lifecycle.lua`.

### Added

- Guard 7 now covers `Feedback/client`, `TowerDefense/server`, `Collectables/server`, and `ActionCamera/client`.

## [2.5.0] - 2026-12-17

### Changed

- SOLID refactoring of `Worldgen/server`, `Ui/client`, and `Enemies/server` into submodules of at most 100 lines each.

### Added

- Guard 7 in `tests/scripts/api-contract.spec.mjs`, enforcing the 100-line-per-file architecture rule for SOLID capabilities.

## [2.4.0] - 2026-12-17

### Added

- **60 modular plug-and-play capabilities** (adding `Dialogue`, `Weather`, `Emotes`, and `Plots`).
- **12 presets** in `roblox-gamefactory`, adding `sandbox-rp` (`sunset-adventure` theme, `ThirdPerson` camera,
  `Meadow` worldgen, `Sunset` environment, `Plots`, `Dialogue`, `Weather`, `Emotes`, `Mounts`, `Pets`, `Clans`,
  `Trading`, `Boosts`, `SpinWheel`, `PlaytimeRewards`, `SeasonPass`, `DayEvents`, `VipChat`) and wiring `Weather`
  into `survival-horror` and `roguelike-arena` and `Emotes` into `party-minigames`.

## [2.3.0] - 2026-12-17

### Added

- **56 modular plug-and-play capabilities** (adding `Clans`, `LootTable`, `Checkpoints`, and `Minigames`).
- **11 presets** in `roblox-gamefactory`, adding `party-minigames` (`candy-pop` theme, `ThirdPersonWide` camera,
  `Candy` worldgen/environment, `Minigames`, `LootTable`, `Checkpoints`, `Clans`, `Boosts`, `Mounts`, `SpinWheel`,
  `PlaytimeRewards`, `SeasonPass`, `DayEvents`, `VipChat`) and wiring `Clans` + `LootTable` into `roguelike-arena`
  and `pvp-arena`.

## [2.2.0] - 2026-12-17

### Added

- **52 modular plug-and-play capabilities** (adding `ResourceMeter`, `Boosts`, `Mounts`, and `Matchmaking`).
- **10 presets** in `roblox-gamefactory`, adding `survival-horror` (`dark-dungeon` theme, `FirstPersonBob` camera,
  `Dungeon` worldgen/environment, `ResourceMeter`, `Enemies`, `Combat`, `Boosts`) and wiring `Boosts` + `Mounts` into
  `simulator` and `tycoon` and `Matchmaking` into `pvp-arena`.
- **14th MCP tool `recommend_blueprint`** (`idea: string`) to map 1-line game ideas to the best preset, theme,
  camera mode, and capability additions.

## [2.1.0] - 2026-12-17

### Added

- **48 modular plug-and-play capabilities** (adding `TowerDefense`, `SpinWheel`, `PlaytimeRewards`, and `Trading`).
- **9 presets** in `roblox-gamefactory`, adding `tower-defense` (`cyber-neon` theme, `Isometric` camera) and wiring
  `PlaytimeRewards` and `SpinWheel` into `simulator`, `tycoon`, and `roguelike-arena`.
- `Environment` presets (including `Preset = "Cyber"` lighting and atmosphere in `pvp-arena`, `obby`, and
  `tower-defense`).
- `CyberDefense` showcase game built from the `tower-defense` preset.

### Fixed

- `Lobby` HUD visibility and state synchronization.
- Permanent `Id` and `Theme` guards across capabilities to prevent missing-`Id` and `Theme.resolve` regressions.

## [2.0.0] - 2026-12-17

### Added

- **44 modular plug-and-play capabilities** across the framework, including `SeasonPass`, `Crafting`, `DayEvents`,
  `VipChat`, `Combat`, `Lobby`, `Settings`, `Achievements`, `AssetKit`, `Abilities`, `BossBar`, `Npc`, `Tutorial`,
  and more.
- **7 switchable camera modes** in `ActionCamera`, abstract `Ui/shared/Theme.lua` theming, **5 `Worldgen` biomes**,
  and Creator Store / CC0 asset kits.
- **Zero-dependency MCP server `roblox-gamefactory`** (13 tools, 8 presets, 4 themes) alongside `docs/AI-PLAYBOOK.md`.
- **GitHub Actions CI** (`.github/workflows/verify.yml`), preset build matrix test (`tests/scripts/presets-build.spec.mjs`),
  and **7 verified games**.

## [3.10.1] - 2026-12-19

- Keep both game co-owners as admins. Reserve infrastructure paths and provider changes for Aitor and pause automatic Git updates across protected paths.

- Identify the workstation installer on the authenticated identity request so the production edge accepts it. Cover the outbound request headers in the setup regression test.

## [3.10.0] - 2026-12-19

- Verify installer identity via `/v1/me`, bind Telegram votes to mapped numeric accounts, fetch current ideas by sequence and redact updates.
- Apply lock events directly in the browser, reduce API calls and reject ambiguous path wildcards.

### Added

- `capabilities/Timers`: a server-side clock (pure `Countdown`, one ticker) that fires `expired` exactly once,
  for rounds and cooldowns.
- `Collectables.reset()`: the pickups go and come back, which is what a round-based game needs from the world.
- `games/coin-rush`: a **second game**, a timed round, built from the framework — a manifest, two hosts and one
  rule module (`server/Round.lua`) that resets the arena and counts the round score.
- `tests/scripts/games-projects.spec.sh`: every game's committed project must map every capability its manifest
  declares; `place-structure.spec.mjs` now checks **every** game instead of one.
- `capabilities/Rebirth`: a prestige ladder (a pure `Prestige` + one server part) that resets a farm for a
  permanent multiplier. `Economy` **composes** it with any Robux pass multiplier instead of replacing it, and
  it can act on its own (`AutoRebirth`) so a game needs no UI to prestige.
- `games/collect-an-orb`: a **simulator** (the genre Roblox's charts reward most) that is a manifest and
  nothing else — no rule module, no client code.
- **Storefront art, drawn per game**: `scripts/lib/art.mjs` now takes the game's slug and gives each one its own
  composition and palette — an endless run reads as an orb and its trail, a timed round as a flurry of coins,
  and a simulator as a totem of orbs climbing. The colours are the framework's own (the pickups' cyan and pink,
  the grass, the day and night atmosphere), so the icon sells the game it draws.
- `capabilities/Ui`: the screen the player opens — a **pure theme** (colours, spacing and text sizes,
  validated and overridable through `Config.Ui`), a **pure menu spec**, and one client renderer that builds
  the shell once and then only updates rows. A capability fills its own tab; the screen decides nothing.
- `Leaderboard` reaches the screen: the server reads the board, resolves names once each (cached, because a
  name lookup is a web call) and pushes the top rows plus the player's own place when they are off the page.
- `DailyRewards` reaches the screen: a claim button, with the streak, the day of the cycle and whether today
  can be claimed all decided on the server. The games set `AutoClaim = false`, because a reward that arrives
  silently on join does not need the screen they now have — the framework's own note says so.
- `Shop` reaches the screen: a `State` push (each offer with its level, its next cost and the balance) and a
  `Buy` function whose answer is the verdict from the server's own `purchase`. The Upgrades tab shows a row
  per offer, live only when the pushed balance covers the pushed cost.

### Fixed

- **The endless world no longer deletes its own spawn.** The streaming sweep unloaded every chunk no
  player was near, and an empty server has no players — so the first sweep destroyed the origin chunk that
  `Worldgen.Init` builds _before anyone exists_ precisely so a joining character has ground under it. The
  result was the first player falling into the void, with the world rebuilding above them. The rule is now
  the tested `Chunks.toUnload`, which unloads nothing while the server is empty.
- The boot-order lint reads a realm part's own `Depends`, not only the shared descriptor's. The kernel
  already ordered each realm by `part.Depends` (`core/Capability.lua`), so the lint was flagging a
  legitimate client dependency as a violation — and the two ways to satisfy it were both lies.

- `capabilities/Ui` no longer shares a palette between calls: `table.clone` is shallow, so the default
  channel tables were being handed out by reference and one screen could write into another's colours.
- The three game manifests declare `Ui`. The generated Rojo project maps a capability's `shared/` and
  `client/` **per declaration**, so one pulled in only by a `Depends` would not have been in the place at
  all — a require failure at runtime that no existing test could see.- **Publishing to a real experience works**: `scripts/publish.mjs` sends the `versionType` the API requires
  (without it the answer is `400 Invalid version type`), and both scripts look the universe id up from the
  place id, so a project carries **one** id instead of two.
- `scripts/storefront.mjs` used to send icon and thumbnail requests that can never succeed: the
  internationalization API only serves _localized_ art and refuses the source language outright. It now writes
  the PNGs to `build/storefront/<slug>/` for the one manual drag and says why. The art is written before the ids
  are needed, so a game whose experience does not exist yet still gets its art.

### Changed

- `capabilities/Rebirth`: `Prestige.KEEP` holds only the framework's own counter; a game declares its own records
  in `Rebirth.Keep`, because a framework that names a game's counter is a framework that knows one game. It also
  acts on **income** only, so a purchase can no longer trigger a prestige and zero what was just bought.

## [1.0.0] - 2026-09-27

### Added

- Framework kernel (`core/Util`, `core/Logger`, `core/Signal`, `core/Config`, `core/Capability`,
  `core/Manifest`), realm runners (`platform`) and a headless test harness.
- `scripts/verify.sh`: the single verification gate (StyLua, Selene, Rojo, Luau LSP, pure tests).
- Per-game Rojo project (`projects/orb-rush.project.json`) replacing the root `default.project.json`.
- `MODULES.md` and `docs/plans/README.md`.
- `scripts/new-game.sh`: generates a game (manifest, realm hosts and its per-game Rojo project) from a
  list of capabilities; `tests/scripts/new-game.spec.sh` covers it end to end.
- `docs/guides/how-to-create-a-game.md`.
- `capabilities/Feedback` (client-only): a pure toast queue and a pure panel spec, plus the HUD/toast
  renderer; realm capability parts are now optional, so a capability without a server part composes
  cleanly.
- `capabilities/Environment` (lighting, atmosphere, post FX and the day/night cycle) and
  `capabilities/Worldgen` (**procedural**: deterministic chunks streamed around the players for an endless
  world, or a bounded area), plus `core/Util.rng`/`core/Util.hash` for seeded generation.
- The data layer: `capabilities/Persistence` (profile schema + migration, automatic backend with an
  in-memory fallback so nothing has to be enabled), `Economy` (pure ledger), `Progress` (counters and
  milestones), `Reward` (one-off grants) and `Collectables` (deterministic, server-validated pickups).
- `capabilities/Shop` (coin upgrades bought through server-validated purchases), `capabilities/Monetization`
  (Robux passes and products, with each `PurchaseId` paid exactly once through a recorded receipt) and
  `capabilities/Analytics` (economy events and funnel steps).
- `capabilities/Hud`: pushes the stats a game configures (coins from `Economy`, counters from `Progress`) to
  the player's panel, so a game never wires its own HUD.
- `Worldgen` now **publishes** the world it generates (`platforms`, `built`, `removed`), and `Collectables`
  follows it: an endless game is the two config lines `Worldgen.Mode = "Infinite"` and
  `Collectables.Mode = "World"`, and Orb Rush now plays in the endless world.
- `Analytics` reports by itself (the funnel and the economy events, from whatever capabilities are composed),
  and a Robux **game pass can now grant a passive effect** (`Effect`/`Value`), which `Economy` applies to
  grants only — a spend always costs what it says.
- `capabilities/DailyRewards` (a daily streak with a growing reward, paid at most once a day) and
  `capabilities/Leaderboard` (a persistent ranking on a free `OrderedDataStore`, with a player's place).
- `capabilities/Audio`: a looped ambient track and SFX fired from config hooks, played on the client. The
  framework **never uploads audio** (uploading costs Robux); a game references free catalogue ids, and an id
  that is not one is refused.
- `scripts/publish.mjs` and `scripts/storefront.mjs`: build and publish a place version, and push the
  experience's name, description and **code-generated icon and thumbnails** through Open Cloud — each with a
  `--dry-run` that needs no credentials, and the API key read from the environment or the macOS keychain
  (never from the repo).
- `Capability.destroy`: the realm runners return a `destroy()` that tears the composition down in reverse
  boot order, so the lifecycle has both halves.

### Removed

- The legacy Orb Rush trees (`src/shared`, `src/server`, `src/client`) and `tests/Util.spec.luau`: Orb Rush
  is now a framework game in `src/games/orb-rush`, and every service those trees held is a capability.

### Changed

- `scripts/verify.sh` now runs `luau-analyze` over the pure trees, so strict-mode violations in `core/`
  and the shared remotes fail the gate instead of passing silently.
- The orb animation runs at a bounded rate and only for the orbs near a player, so a large world costs what
  the player's surroundings cost.
- The world and collectable seeds, the animation rate and its radius are config (`Worldgen.Seed`,
  `Collectables.Seed`, `Collectables.AnimationSeconds`, `Collectables.AnimationRadius`).
- The publishing tooling reads a game's experience ids from `projects/<slug>.publish.json`.
- `scripts/verify.sh` now runs `tests/**/*.spec.sh` as well as the Luau specs.

## [0.1.0] - 2026-09-27

### Added

- Initial project scaffold: Rojo (`default.project.json`), Wally (`wally.toml`),
  Rokit toolchain (`rokit.toml`), Selene, StyLua and Luau LSP config.
- `src/shared`, `src/server` and `src/client` realms with bootstrap entry points.
