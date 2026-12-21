# Modules

One line per module. Use it as the fast reading index: what a module provides, its realm, what it
depends on and whether it is part of the seed or backlog.

- Design: [`docs/specs/2026-09-27-roblox-gameframework-design.md`](docs/specs/2026-09-27-roblox-gameframework-design.md)
- Plans and status: [`docs/plans/README.md`](docs/plans/README.md)
- Recipe to create a game: [`docs/guides/how-to-create-a-game.md`](docs/guides/how-to-create-a-game.md)

**Groups:** `core/` (pure foundations) · `platform/` (Roblox bindings) · `capabilities/` (the product) ·
`ui/` · `test/` (test doubles) · `scripts/` (tooling) · `games/` (the games).

| Path | Provides | Realm | Depends | Status |
|---|---|---|---|---|
| `core/Util` | Pure numeric/string helpers | shared | — | seed |
| `core/Logger` | Logger with injectable sink | shared | — | seed |
| `core/Signal` | Pure internal event bus | shared | — | seed |
| `core/Config` | Config resolution | shared | — | seed |
| `core/Capability` | Contract, validation, ordering | shared | — | seed |
| `core/Manifest` | Game manifest validation | shared | — | seed |
| `platform/Remotes` | Typed remotes (shared/server/client) | all | — | seed |
| `platform/Players` | Join/leave/respawn signals | server | `core/Signal` | seed |
| `platform/Runner` | Realm boot (server/client) | server, client | `core/Capability`, `core/Manifest` | seed |
| `test/testkit` | Assert harness and test doubles | test | — | seed |
| `scripts/new-game` | Generates a game (manifest, hosts, project) | tooling | — | seed |
| `scripts/verify` | The single gate: format, lint, types, build, every spec | tooling | — | seed |
| `scripts/publish` | Builds the place and publishes the version (Open Cloud) | tooling | `scripts/lib` | seed |
| `scripts/storefront` | Generates the icon/thumbnails and pushes the page (Open Cloud) | tooling | `scripts/lib` | seed |
| `scripts/lib/{png,art,storefront,keychain}` | Pure PNG encoder, the art, the request builders, the keychain reader | tooling | — | seed |
| `scripts/inspect-kit` | Inspects external 3D asset kits under `assets/kits/` and validates kit manifests | tooling | — | seed |
| `mcp/server` | `roblox-gamefactory` stdio MCP server (12 presets, 60 capabilities, 14 tools, verify & ship) | tooling | `scripts/` | seed |
| `capabilities/Abilities` | Server-authoritative player skills (Dash, Shockwave, Heal) with cooldown bar | shared, server, client | `Ui` | seed |
| `capabilities/Achievements` | Persisted milestone badges (`BadgeService`) and coin rewards with unlock toasts | shared, server, client | `Persistence`, `Progress`, `Ui` | seed |
| `capabilities/ActionCamera` | Multi-view action camera (7 modes + V/CAM toggle) and ground aim ring | shared, client | — | seed |
| `capabilities/Analytics` | Reports the funnel and the economy by itself, from whatever is composed | shared, server | — | seed |
| `capabilities/AssetKit` | Curated and external 3D asset kit registry for zero-placeholder worlds | shared, server | — | seed |
| `capabilities/Attributes` | Server-authoritative RPG attribute allocation, XP curves, and derived combat/vital stats | shared, server, client | `Persistence`, `Ui` | seed |
| `capabilities/Audio` | An ambient loop and hooked SFX, from the free catalogue (never uploaded) | shared, server, client | — | seed |
| `capabilities/Auras` | Collectible glowing 3D RNG auras (`common`..`secret`) with coin/luck multipliers and `AURAS` tab | shared, server, client | `Economy`, `Ui` | seed |
| `capabilities/AutoAttack` | Server-authoritative auto-archer firing at the nearest enemy | shared, server | `Enemies` | seed |
| `capabilities/AutoSell` | Per-player rarity auto-sell filter with lock protection, optional `Economy` payouts, and `AUTO-SELL` tab | shared, server, client | `Ui` | seed |
| `capabilities/Boosts` | Timed server-authoritative multipliers (Coin/XP/Speed) with active countdowns | shared, server, client | `Persistence`, `Economy`, `Ui` | seed |
| `capabilities/BossBar` | Top-center Boss HP bar synced from active boss enemies | shared, server, client | — | seed |
| `capabilities/Bounties` | Wanted bounty & kill-streak claim system with Top Wanted `BOUNTY` tab | shared, server, client | `Economy`, `Ui` | seed |
| `capabilities/Checkpoints` | Server-authoritative checkpoint progression and respawn pads | shared, server, client | — | seed |
| `capabilities/Clans` | Persistent player clans/guilds with membership, roles, and shared clan stats | shared, server, client | — | seed |
| `capabilities/Codes` | Redeemable promo codes with case-insensitive lookup and single-use persistence | shared, server, client | `Persistence`, `Economy`, `Ui` | seed |
| `capabilities/Combat` | Server-authoritative melee hitbox, swing cooldowns, knockback, and optional PvP | shared, server, client | — | seed |
| `capabilities/Combo` | Dopamine streak counter, escalating tiers (`x1`..`x5.0 FEVER MODE!`), and animated Fever HUD | shared, server, client | — | seed |
| `capabilities/Collectables` | Pickups placed on the generated world (or a fixed ring), server-validated | shared, server | `Economy`, `Progress`, `Worldgen` | seed |
| `capabilities/CollectionBook` | Completionist Index tracking discovered items, completion %, milestone rewards, and `INDEX` tab | shared, server, client | `Economy`, `Ui` | seed |
| `capabilities/Crafting` | Coin-sink crafting recipes with optional counter gates and `Inventory` or coin rewards | shared, server, client | `Persistence`, `Economy`, `Ui` | seed |
| `capabilities/DailyRewards` | A daily streak with a growing reward, claimed once a day | shared, server, client | `Persistence`, `Economy` | seed |
| `capabilities/DayEvents` | Rotating server-wide timed events with announcement toasts | shared, server, client | — | seed |
| `capabilities/Dialogue` | Server-authoritative branching NPC dialogue tree with STORY tab | shared, server, client | `Ui` | seed |
| `capabilities/DungeonRuns` | Keyed raid/dungeon difficulty selector (`Normal`..`Hell`) with prerequisites, stat scaling, and `DUNGEON` tab | shared, server, client | `Economy`, `Ui` | seed |
| `capabilities/Economy` | Coin balance through the pure ledger, with the pass multiplier applied to grants | shared, server | `Persistence` | seed |
| `capabilities/Emotes` | Unlockable/equipable character emotes with procedural animation flourishes | shared, server, client | `Economy`, `Ui` | seed |
| `capabilities/Enchants` | Rerollable slot enchantments (`I`..`V`) with lock protection, stat totals, and `ENCHANT` tab | shared, server, client | `Economy`, `Ui` | seed |
| `capabilities/Enemies` | Server-authoritative wave spawner and enemy chase loop | shared, server | — | seed |
| `capabilities/Environment` | Lighting, atmosphere, post FX and the day/night cycle | shared, server | — | seed |
| `capabilities/Feedback` | HUD panel + toast stack (client-only; no server part) | shared, client | `core/Util` | seed |
| `capabilities/Fishing` | Timing-bar fishing minigame with weights, shiny 2.5x multiplier, and `LuckMeter` integration | shared, server, client | `Economy` | seed |
| `capabilities/FlashSale` | Server-wide timed FOMO flash deals with limited stock, countdown banner, and 1-click buy | shared, server, client | `Economy` | seed |
| `capabilities/FloatingText` | 3D world-space animated popups (`normal`, `crit`, `coin`, `xp`, `heal`, `fever`, `lucky`) | shared, server, client | — | seed |
| `capabilities/Gacha` | Coin-only weighted item rolls with visible odds and pity counter | shared, server, client | `Persistence`, `Economy`, `Ui` | seed |
| `capabilities/GiftShop` | Social Robux gifting to other server players with `MarketplaceService` and `GIFT` tab | shared, server, client | `Economy`, `Ui` | seed |
| `capabilities/GlobalAnnounce` | Server-wide queued announcement ribbon for Mythic/Secret drops and Robux celebrations | shared, server, client | — | seed |
| `capabilities/GroupRewards` | Roblox Group Chest with cooldown + community Like-Goal milestone rewards and `GROUP` tab | shared, server, client | `Economy`, `Ui` | seed |
| `capabilities/Hud` | Pushes the configured stats to the player's panel | shared, server, client | `Persistence`, `Economy`, `Progress`, `Feedback` | seed |
| `capabilities/Inventory` | Persisted equipment bag (Weapon/Armor/Accessory) with equip/unequip and stat totals | shared, server, client | `Persistence`, `Ui` | seed |
| `capabilities/Leaderboard` | Persistent ranking on an OrderedDataStore, with a player's place | shared, server, client | `Persistence`, `Economy` | seed |
| `capabilities/Lobby` | Ready-up queue, countdown timer, and `matchStarted` signal with status banner | shared, server, client | — | seed |
| `capabilities/LootTable` | Weighted deterministic loot tables with rarity tiers and drop rolls | shared, server | — | seed |
| `capabilities/LuckMeter` | Personal + global Server Luck Surge (`x2`/`x3`/`x5`) multiplier & pulsing HUD pill | shared, server, client | — | seed |
| `capabilities/Matchmaking` | Server-authoritative queue and skill/party matchmaker for PvP and arena modes | shared, server, client | — | seed |
| `capabilities/Mastery` | Per-player skill and weapon mastery tracks with XP curves, milestone unlocks, and `MASTERY` tab | shared, server, client | `Ui` | seed |
| `capabilities/Minigames` | Rotating party minigame queue, round lifecycle, and winner coin rewards | shared, server, client | — | seed |
| `capabilities/Monetization` | Robux: passes and products, each receipt paid exactly once; a pass can grant a passive effect | shared, server | `Persistence`, `Economy` | seed |
| `capabilities/Mounts` | Unlockable/equipable rideable mounts with speed bonuses | shared, server, client | `Persistence`, `Economy`, `Ui` | seed |
| `capabilities/Npc` | Stylized anchored NPC rigs with floating nameplates, ProximityPrompt, and UI tab routing | shared, server, client | `Ui` | seed |
| `capabilities/Party` | Co-op squads (up to 4 players) with escalating Friend Coin/XP Bonus and `PARTY` tab | shared, server, client | `Ui` | seed |
| `capabilities/Obby` | Deterministic obstacle course with checkpoints, killbricks, jump pads, and stage rewards | shared, server | `Persistence`, `Economy` | seed |
| `capabilities/OfflineEarnings` | Idle/Tycoon "Welcome Back!" offline payout calculator, VIP multiplier, and 1-click claim modal | shared, server, client | `Economy` | seed |
| `capabilities/Persistence` | Player profiles: schema + migration, automatic backend (DataStore, in-memory fallback) | shared, server | — | seed |
| `capabilities/Pets` | Hatchable/equipable follower pets with passive stat bonuses | shared, server, client | `Persistence`, `Economy`, `Ui` | seed |
| `capabilities/PlaytimeRewards` | Session playtime milestone gifts with persisted claim state and coin rewards | shared, server, client | `Persistence`, `Economy`, `Ui` | seed |
| `capabilities/Plots` | Claimable player plots with 3D prop placement and persisted layouts | shared, server, client | `Economy`, `Ui` | seed |
| `capabilities/Progress` | Named counters and milestones | shared, server | `Persistence` | seed |
| `capabilities/Quests` | Tracked player objectives with progress sync and reward claims | shared, server, client | `Persistence`, `Economy`, `Progress`, `Ui` | seed |
| `capabilities/Rebirth` | A prestige ladder: reset the farm for a permanent multiplier | shared, server | `Persistence` | seed |
| `capabilities/ResourceMeter` | Persisted/runtime player resource bar (stamina, battery, oxygen) with drain/regen | shared, server, client | — | seed |
| `capabilities/Reward` | One-off rewards per milestone | shared, server | `Progress`, `Economy` | seed |
| `capabilities/RobuxStore` | Plug-and-play Robux microtransactions (bundles, passes, starter packs, boosts) with `MarketplaceService` | shared, server, client | `Economy`, `Ui` | seed |
| `capabilities/RunLoop` | Server-authoritative run-end detection and restart modal | shared, server, client | `Ui` | seed |
| `capabilities/ScreenJuice` | Screen flash/vignette, camera FOV punch, and combo audio pitch math | shared, server, client | — | seed |
| `capabilities/SeasonPass` | XP-based progression pass with persisted tier claims and coin rewards | shared, server, client | `Persistence`, `Economy`, `Progress`, `Ui` | seed |
| `capabilities/Settings` | Persisted player preferences (Music, SFX, LowGraphics, CameraMode) with SETTINGS tab | shared, server, client | `Persistence`, `Ui` | seed |
| `capabilities/Shop` | Coin sink: level-based upgrades, purchased on the server | shared, server, client | `Economy`, `Persistence` | seed |
| `capabilities/SkillDraft` | Server-authoritative 3-card roguelike skill draft between waves | shared, server, client | `Ui` | seed |
| `capabilities/SkillTree` | Branching talent & upgrade tree with prerequisites, scaling rank costs, respec, and `TALENTS` tab | shared, server, client | `Economy`, `Ui` | seed |
| `capabilities/SpinWheel` | Weighted prize spin wheel with server-enforced cooldown and coin rewards | shared, server, client | `Persistence`, `Economy`, `Ui` | seed |
| `capabilities/StatusEffects` | Timed buffs & debuffs (`speed`, `frenzy`, `shield`, `luck`, `burn`, `freeze`, `poison`) with HUD pills | shared, server, client | — | seed |
| `capabilities/Timers` | A server-side clock that fires `expired` once, for rounds and cooldowns | shared, server | — | seed |
| `capabilities/TowerDefense` | Pathing wave arena with tower placement pads, auto-targeting towers, and coin rewards | shared, server, client | `Economy`, `Progress`, `Ui` | seed |
| `capabilities/Trading` | Server-authoritative 2-player atomic coin trading with offer/confirm state machine | shared, server, client | `Economy`, `Ui` | seed |
| `capabilities/TreasureChest` | High-dopamine chest/crate opening with pity, suspense shake, rarity light beam, and burst FX | shared, server, client | `Economy` | seed |
| `capabilities/Tutorial` | 30-second onboarding steps with persisted progress and dismissible objective pill | shared, server, client | `Persistence` | seed |
| `capabilities/Tycoon` | Glowing purchase pads, persistent structure unlocks, and passive income ticks | shared, server | `Persistence`, `Economy` | seed |
| `capabilities/Ui` | Themed tabbed menu shell (`ScrollingFrame` tab strip + action rows) | shared, client | — | seed |
| `capabilities/Vfx` | Server-triggered client visual effects (Burst, Shake, LevelUp, Unlock) | shared, server, client | — | seed |
| `capabilities/VipChat` | Overhead rank/prestige `BillboardGui` tags driven by `Progress` counter thresholds | shared, server, client | `Progress` | seed |
| `capabilities/Weather` | Rotating server-authoritative weather modes with client particle emitters | shared, server, client | — | seed |
| `capabilities/Worldgen` | Procedural world: deterministic chunks (infinite) or a bounded area | shared, server | `core/Util` | seed |
| `capabilities/Zones` | Unlockable progression zones with coin gates and world barriers | shared, server, client | `Persistence`, `Economy` | seed |
| `core/Cleanup` | Lifecycle cleanup wrapper (`Janitor` via Wally + pure headless fallback) | shared | — | v3.2 |
| `capabilities/DevConsole` | Creator/Studio-gated `Cmdr` dev console adapter with base commands | shared, server, client | `Economy`, `Progress` | v3.2 |
| `capabilities/Topbar` | Declarative `TopbarPlus` button adapter with ScreenGui pill fallback | shared, client | — | v3.2 |
| `capabilities/AssetKit` | Curated asset catalog (`Catalog.lua`) + terrain raycast grounding (`GroundPlacement.lua`) | shared, server | — | v3.2 |
| `capabilities/MapKit` | Reusable stylized stalls (`StallBuilder`) and grounded plaza layouts (`PlazaLayout`) | shared, server | `AssetKit` | v3.2 |
| `capabilities/Ui` | Themed tabbed menu shell + `KitTheme`, `ModalKit`, `ModalChrome`, `ModalTabs`, `CardGrid`, `CardItemView`, `Viewport3D`, `ToastQueue` | shared, client | — | v3.2 |
| `capabilities/Audio` | Audio mixer + curated `DefaultCatalog` SFX pack | shared, server, client | — | v3.2 |
| `capabilities/Vfx` | Server-triggered 3D VFX + `UiBurst` 2D ScreenGui particle bursts | shared, server, client | — | v3.2 |
| `games/orb-rush` | The first game: a manifest and two hosts, no reusable logic | all | the capabilities it declares | seed |
| `games/coin-rush` | The second game: a timed round (its own rule is `server/Round.lua`) | all | the capabilities it declares | seed |
| `games/collect-an-orb` | The third game: a **simulator with rebirth**, and **no code of its own** | all | the capabilities it declares | seed |
| `games/archer-arena` | Roguelike auto-archer arena composed from `ActionCamera`, `Enemies`, `AutoAttack`, `SkillDraft`, `RunLoop` | all | the capabilities it declares | seed |

> `platform/` modules are always-on foundations injected through `ctx`; they are **not** declared in a
> game manifest. Capabilities (declared per game) will be listed here as they land, one per plan.
>
> A capability is `src/framework/capabilities/<Id>/` with a mandatory **`shared/init.lua` descriptor**
> (`Id`, `Depends`, `Priority`) and optional `server/` and `client/` parts. A capability with no part in a
> realm still composes there (it simply contributes no behaviour), which is how `Feedback` is client-only.
