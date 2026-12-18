# Lumen 0.8.4 — analysis and migration plan

Baseline for porting Lumen to the GameFramework. The original place is **not** committed.

## Baseline

- Source: `Lumen_0.8.4.rbxlx` (11.4 MB), kept locally in `.local/lumen/0.8.4/` (gitignored).
- Scripts extracted from the place, same folder:

| Script | Class | Lines | SHA256 |
|---|---|---|---|
| `LumenReglas.lua` | ModuleScript | 589 | `6d0d386e8e8ebe41ef6f8672b2d83324bd97bffb6f23e801eecc75d372c09b9f` |
| `LumenServidor.lua` | Script | 1086 | `fc035aefa42e30e648ce186d1972c674c54233b5e8f494118b3d9a59711604b0` |
| `LumenCliente.lua` | LocalScript | 4444 | `f451bf63d85f1b6344b2ab833ed65c2e98670b078dc7a4ff2e24f6c3d278f30f` |
| `Health.lua` | Script | 1 | `205b59eb62b1dc9dc914240f3d5ddaae5ea7b8dadd8b9d33b6ed5463f0616a96` |
| `Lumen_0.8.4.rbxlx` | place | — | `7e017450b62eab3c2c22f9febd035c5e94cda39262b88519ba1268d79d9f92f4` |

When a new version arrives, extract its scripts and compare these hashes first.

## What it is

A complete action-RPG demo: hub port, hunting zones, bosses, classes, skills, equipment,
cards, shops, quests and a hand-built world. The world is **13 398 Parts + 1 156 SpecialMesh +
148 PointLight** (14 733 instances) with no external assets: everything is built from parts.
The code is in Spanish, untyped and dense, but the server is already authoritative.

## Runtime architecture

- **Server** (`LumenServidor`): owns the player sheet (`party[player]`), enemies (`enemy[]`),
  ground drops, combat, rewards, shops, NPCs, travel and the AI/heartbeat loop.
- **Shared rules** (`LumenReglas`): one mutable global table `R` with stats, items, cards,
  classes, skills, zones, spawns, bestiary, prices, missions and the pure formulas
  (`calc`, `need`, `tech`, `power`, `accuracy`, `proposal`, `waypoint`, ...).
- **Client** (`LumenCliente`): 4 444 lines of UI, camera, input, animation and sound. It only
  presents what the server sends; the server re-validates every request.
- **Transport**: one `RemoteEvent` (`LumenNet`) with an `action` string, plus a
  server-to-client event stream (`Stats`, `Loot`, `Hit`, `Cast`, `Swing`, `Note`, ...).
- **Persistence**: none. Everything is lost when the server closes (no `DataStoreService`).

## Player sheet (`R.initial`)

`base`, `job`, `class`, `xp`, `jxp`, `sp`, `gold`, `zone`, `bag`, `usables`, `own`, `gone`,
`pots`, `revision`, `rest`, `kills`, `target`, `field`, `points`, `skillPoints`, `rank`, `bar`,
`attr`, `cards`, `eq`, `sockets`, `weaponGift`, `progress`, `claimed`, `arrows`.

Runtime-only fields: `lock`, `hit`, `cd`, `tokens`, `down`, `audience`, `epoch`, `regenAt`,
`spawned`, `admin`, `received`, `nextDrop`.

## Systems found

| System | Where | Notes |
|---|---|---|
| Attributes and derived stats | `R.calc`, `R.need`, `R.cost`, `R.budget`, `R.raise` | 6 attributes (STR/AGI/VIT/INT/DEX/LUK), HP/SP, crit, delay, regen |
| Classes and skill trees | `R.jobs`, `R.tree`, `R.proposal`, `R.tech`, `R.unlocked` | 6 jobs, ranks 0-10, prerequisites, hotbar |
| Skills and casting | `cast`, `R.power`, `R.active` | ~20 skill kinds, channeling, projectiles, AoE, heals |
| Equipment and sockets | `R.items`, `R.eq`, `R.sockets`, `R.fit`, `R.canWear` | 10 slots, cards inserted into gear |
| Cards | `R.cards`, `R.fit`, `R.cardRoll` | drops and stat bonuses |
| Inventory and ground drops | `put`, `transfer`, `ground` | pick/drop/sell, 2-minute despawn |
| Shops | `shop`, `R.stock`, `R.stores` | buy/sell, proximity and zone checks |
| Enemies | `R.bestiary`, `R.spawns`, `ai`, `heavy` | aggro, chase, ranged, bosses, MVP phase |
| Combat | `damage`, `hurt`, `R.accuracy` | server-side damage, stun, downed state |
| Zones and gates | `R.zones`, `warp`, heartbeat | 13 zones, portals, shops, crypt floors |
| NPCs | `R.folk`, `atNpc`, `Npc` action | Mina (heal), Ren (class master) |
| Quests | `R.missions`, `reward`, `Claim` | 4 missions, progress and rewards |
| Rest and regen | `beginRest`, `leaveRest`, heartbeat | seated-style regen without seating |
| Admin | `admin`, `train` | only single-player Studio |
| World and lighting | `landscape`, `Light` | water voxels, lighting set by the server |

## Findings

Strengths: server authority, closed economy (no client-set values), token rate limit, single
source of truth for the sheet, everything from free parts (zero cost).

Risks for a port: no persistence, one monolithic remote with ad-hoc validation, a mutable
global rules table, no types or tests, a 4 444-line client, magic tables everywhere, and rules
mixed with data.

## Migration to the GameFramework

The target is capabilities of at most 100 lines per file, with pure logic in `shared/` and the
server authoritative.

| Lumen | GameFramework |
|---|---|
| `R.calc` / `R.need` / attributes | new `Attributes` capability (pure) + `Progress` |
| Classes, ranks, prerequisites | new `SkillTree` capability + `Abilities` |
| Equipment, sockets, cards | `Inventory` + new `Loadout` capability |
| Items, drops, shops | `Inventory`, `Shop`, `Economy`, `LootTable` |
| Enemies and bosses | `Enemies` |
| Damage, accuracy, auto-attack | `Combat`, `AutoAttack` |
| Missions | `Quests` |
| NPCs | `Npc`, `Dialogue` |
| Zones and portals | `Zones` |
| HP/SP and rest | `ResourceMeter` |
| Levels and XP | `Progress` |
| Saving | `Persistence` (Lumen has none) |
| 4 444-line client | `Ui`, `Feedback`, `Hud` |
| Lighting | `Environment` |

Phases:

1. Baseline and analysis (this document).
2. Port the pure formulas first (`Attributes`: `calc`, `need`, `cost`, `budget`, `raise`),
   with a spec that pins the original numbers. Data goes to `src/games/lumen/data/`.
3. `Loadout` (equipment slots, sockets, wear rules) with `Inventory`.
4. `SkillTree` (jobs, ranks, prerequisites, hotbar) with `Abilities`.
5. Adapt `Enemies`/`Combat`/`AutoAttack` to the Lumen bestiary.
6. `Zones`, `Npc`, `Quests`, `Shop`, `ResourceMeter`.
7. Rebuild the UI with small `Ui`/`Feedback` modules.
8. Playable vertical slice in a Rojo project and a side-by-side check with 0.8.4.

## Comparing a future version

1. Extract the scripts from the new `.rbxlx` (same PowerShell XML walk used for 0.8.4).
2. Compare SHA256 with the table above; if they differ, diff each script against
   `.local/lumen/0.8.4/`.
3. Update this document with the new baseline and note which systems changed before
   continuing the migration.
