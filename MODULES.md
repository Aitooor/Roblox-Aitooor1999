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
| `capabilities/Feedback` | HUD panel + toast stack (client-only; no server part) | shared, client | `core/Util` | seed |
| `capabilities/Environment` | Lighting, atmosphere, post FX and the day/night cycle | shared, server | — | seed |
| `capabilities/Worldgen` | Procedural world: deterministic chunks (infinite) or a bounded area | shared, server | `core/Util` | seed |
| `capabilities/Persistence` | Player profiles: schema + migration, automatic backend (DataStore, in-memory fallback) | shared, server | — | seed |
| `capabilities/Economy` | Coin balance through the pure ledger, with the pass multiplier applied to grants | shared, server | `Persistence` | seed |
| `capabilities/Progress` | Named counters and milestones | shared, server | `Persistence` | seed |
| `capabilities/Reward` | One-off rewards per milestone | shared, server | `Progress`, `Economy` | seed |
| `capabilities/Collectables` | Pickups placed on the generated world (or a fixed ring), server-validated | shared, server | `Economy`, `Progress`, `Worldgen` | seed |
| `capabilities/Shop` | Coin sink: level-based upgrades, purchased on the server | shared, server | `Economy`, `Persistence` | seed |
| `capabilities/Monetization` | Robux: passes and products, each receipt paid exactly once; a pass can grant a passive effect | shared, server | `Persistence`, `Economy` | seed |
| `capabilities/Hud` | Pushes the configured stats to the player's panel | shared, server, client | `Persistence`, `Economy`, `Progress`, `Feedback` | seed |
| `capabilities/Analytics` | Reports the funnel and the economy by itself, from whatever is composed | shared, server | — | seed |
| `capabilities/DailyRewards` | A daily streak with a growing reward, claimed once a day | shared, server | `Persistence`, `Economy` | seed |
| `capabilities/Leaderboard` | Persistent ranking on an OrderedDataStore, with a player's place | shared, server | `Persistence`, `Economy` | seed |
| `capabilities/Audio` | An ambient loop and hooked SFX, from the free catalogue (never uploaded) | shared, server, client | — | seed |
| `capabilities/Timers` | A server-side clock that fires `expired` once, for rounds and cooldowns | shared, server | — | seed |
| `capabilities/Rebirth` | A prestige ladder: reset the farm for a permanent multiplier | shared, server | `Persistence`, `Progress` | seed |
| `games/orb-rush` | The first game: a manifest and two hosts, no reusable logic | all | the capabilities it declares | seed |
| `games/coin-rush` | The second game: a timed round (its own rule is `server/Round.lua`) | all | the capabilities it declares | seed |
| `games/collect-an-orb` | The third game: a **simulator with rebirth**, and **no code of its own** | all | the capabilities it declares | seed |

> `platform/` modules are always-on foundations injected through `ctx`; they are **not** declared in a
> game manifest. Capabilities (declared per game) will be listed here as they land, one per plan.
>
> A capability is `src/framework/capabilities/<Id>/` with a mandatory **`shared/init.lua` descriptor**
> (`Id`, `Depends`, `Priority`) and optional `server/` and `client/` parts. A capability with no part in a
> realm still composes there (it simply contributes no behaviour), which is how `Feedback` is client-only.
