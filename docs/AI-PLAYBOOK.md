# Roblox GameFactory — AI Playbook (1-Page Reference)

> **Mandatory ownership policy.** Aitor and Aldo are co-owners and game administrators.
> Only Aitor may change infrastructure, Hub/backend code, the Telegram bot, deployment,
> access controls and sync tooling. Never bypass this rule, even with an admin role.
> Split mixed tasks and leave protected changes to Aitor. Read [the policy](INFRASTRUCTURE.md) first.

Fast, deterministic reference for **any AI model** building or extending games with `roblox-gamefactory` MCP + `Roblox_Studio` MCP.

---

## 1. 60 Capabilities by Genre

- **Core & Data:** `Persistence`, `Economy`, `Progress`, `Reward`, `Analytics`, `Timers`, `Settings`
- **World & Visuals:** `Worldgen`, `Environment`, `Weather`, `AssetKit`, `Audio`, `Vfx`, `Npc`, `Zones`
- **HUD & UI:** `Feedback`, `Hud`, `Ui`, `BossBar`, `ResourceMeter`, `Tutorial`, `VipChat`, `Dialogue`
- **Combat & Action:** `Combat`, `Abilities`, `AutoAttack`, `Enemies`, `TowerDefense`, `ActionCamera`, `SkillDraft`, `RunLoop`, `Lobby`, `Matchmaking`, `Minigames`
- **Simulator / Tycoon / Obby:** `Collectables`, `Rebirth`, `Tycoon`, `Obby`, `Checkpoints`, `Plots`, `Pets`, `Mounts`, `Inventory`, `Gacha`, `Crafting`, `LootTable`
- **Shop & LiveOps:** `Shop`, `Boosts`, `Monetization`, `DailyRewards`, `PlaytimeRewards`, `SpinWheel`, `Trading`, `Leaderboard`, `Quests`, `Codes`, `Achievements`, `SeasonPass`, `DayEvents`, `Clans`, `Emotes`

> Run `get_capability_details` for exact config keys and APIs. Never call `ctx.get(...)` for undeclared collaborators inside `Init`—always do lazy lookups inside `Start`.

---

## 2. 12 Ready-to-Use Presets

| Preset | Default Theme | Core Loop |
|---|---|---|
| `simulator` | — | Bounded world + collectables + shop + rebirth + `Crafting` + `PlaytimeRewards` + `SpinWheel` + `Boosts` + `Mounts` + leaderboard |
| `endless-collectathon` | — | Infinite streaming chunks + collectables + shop + milestones |
| `timed-rounds` | — | Bounded arena + server countdown `Timers` + collectables + shop |
| `roguelike-arena` | `dark-dungeon` | `TopDown` `ActionCamera` + `Enemies` + `AutoAttack` + `Abilities` + `BossBar` + `SkillDraft` + `RunLoop` + `Clans` + `LootTable` + `Weather` + `PlaytimeRewards` + `SpinWheel` + `SeasonPass` + `DayEvents` + `VipChat` + `Settings` + `Achievements` |
| `tycoon` | `sunset-adventure` | `Tycoon` pads + `Pets` + `Mounts` + `Zones` + `Gacha` + `Crafting` + `Rebirth` + `Boosts` + `PlaytimeRewards` + `SpinWheel` + `Settings` + `Achievements` |
| `obby` | `cyber-neon` | `Obby` checkpoints/killbricks/jump pads + `Pets` + `Codes` + `Settings` + `Achievements` |
| `pvp-arena` | `cyber-neon` | `Combat` + `Lobby` + `Matchmaking` + `Clans` + `LootTable` + `Abilities` + `OverShoulder` `ActionCamera` + `SeasonPass` + `DayEvents` + `VipChat` + `Settings` + `Achievements` |
| `tower-defense` | `cyber-neon` | `Isometric` `ActionCamera` + `TowerDefense` + `PlaytimeRewards` + `SpinWheel` + `SeasonPass` + `DayEvents` + `VipChat` + `Settings` + `Achievements` |
| `survival-horror` | `dark-dungeon` | `FirstPersonBob` `ActionCamera` + `ResourceMeter` + `Enemies` + `Combat` + `Abilities` + `Boosts` + `Weather` + `DayEvents` + `Settings` + `Achievements` |
| `party-minigames` | `candy-pop` | `ThirdPersonWide` `ActionCamera` + `Candy` world/env + `Minigames` + `LootTable` + `Checkpoints` + `Clans` + `Emotes` + `Boosts` + `Mounts` + `SpinWheel` + `PlaytimeRewards` + `SeasonPass` + `DayEvents` + `VipChat` + `Settings` + `Achievements` |
| `sandbox-rp` | `sunset-adventure` | `ThirdPerson` `ActionCamera` + `Meadow` world + `Sunset` env + `Plots` + `Dialogue` + `Weather` + `Emotes` + `Mounts` + `Pets` + `Clans` + `Trading` + `Boosts` + `SpinWheel` + `PlaytimeRewards` + `SeasonPass` + `DayEvents` + `VipChat` + `Settings` + `Achievements` |
| `minimal` | — | Bare playable base (`Persistence`, `Economy`, `Worldgen`, `Environment`, `Feedback`, `Hud`, `Ui`) |

---

## 3. 7 Camera Modes (`ActionCamera.Mode`) & 4 Themes

- **Camera Modes (`V` key or `CAM` button when `AllowSwitch = true`):**
  `TopDown` · `Isometric` · `ThirdPerson` · `OverShoulder` · `ThirdPersonWide` · `FirstPerson` · `FirstPersonBob`
- **Themes:**
  - `dark-dungeon` (`Merriweather`, `Ornate`, Corner `6`)
  - `candy-pop` (`FredokaOne`, `Chunky`, Corner `18`)
  - `cyber-neon` (`Michroma`, `Cyber`, Corner `4`)
  - `sunset-adventure` (`GothamBold`, `Sleek`, Corner `12`)

---

## 4. MCP Tools (`roblox-gamefactory`)

- **Discover:** `list_capabilities`, `get_capability_details`, `list_presets`, `recommend_blueprint`, `list_themes`, `list_assets`, `list_external_kits`, `list_games`, `inspect_game`
- **Author & Compose:** `scaffold_capability`, `create_game`, `refresh_project`
- **Verify & Ship:** `verify_project`, `ship_game` (`dryRun: true` by default)

---

## 5. 5-Step Zero-Regression Workflow

1. **Discover:** Call `list_capabilities`, `list_presets`, `list_themes`, and `list_assets` (never invent sound/model IDs).
2. **Reuse:** Pick the closest preset and existing capabilities; check `get_capability_details` for config keys.
3. **Scaffold Only What's Missing:** Use `scaffold_capability` for new reusable mechanics with pure `--!strict` shared logic + headless `.spec.luau` tests. Never edit unrelated games.
4. **Compose / Refresh:** Call `create_game` (with `preset`, `theme`, `cameraMode`, `config`) or `refresh_project` after manifest edits.
5. **Verify & Playtest:** Call `verify_project` (`ok: true` required across StyLua, Selene, Rojo, `luau-analyze`, and all specs), playtest in `Roblox_Studio` (`start_stop_play`, `get_console_output`, `screen_capture`), and dry-run `ship_game`.

## Architecture Rule: <= 100 Lines/File & SOLID
- **Small Files (`<= 100 lines`):** Keep every newly created `.lua` and `.mjs` source file at **<= 100 lines** (ideally 40–80 lines). Split large logic into cohesive submodules (`shared/Spec.lua`, `shared/Logic.lua`, `server/Loop.lua`, `client/Widget.lua`).
- **SOLID & Clean Paradigms:**
  - **S**ingle Responsibility: pure math/state rules in `shared/`, Roblox instance/network wiring in `server/`/`client/`.
  - **O**pen/Closed: configure behaviour through `Game.lua` `Config` tables, never hardcode game titles or constants.
  - **D**ependency Inversion: depend on capability contracts via `ctx.get(...)` (optional collaborators only in `Start`).
