# How to create a game

A **game** is a composition: it declares which **capabilities** it uses, plus its own content and
numbers. The framework knows no game; a game knows no other game. Creating one is a single command.

- Design: [`../specs/2026-09-27-roblox-gameframework-design.md`](../specs/2026-09-27-roblox-gameframework-design.md)
- Module index: [`../../MODULES.md`](../../MODULES.md)

---

## 1. Generate the skeleton

```bash
scripts/new-game.sh <Name> [Capability...]
```

Or compose a game from an AI client via the zero-dependency MCP server (`mcp/server.mjs`, registered as `roblox-gamefactory` in `mcp/mcp.example.json`), which exposes `create_game` with 7 ready-to-use presets (`simulator`, `endless-collectathon`, `timed-rounds`, `roguelike-arena`, `tycoon`, `obby`, `minimal`) and auto-resolves capability dependencies.

- `<Name>` is **PascalCase** (letters and digits, e.g. `OrbRush`). It is the instance name in
  `ReplicatedStorage.Games`; the game folder is its **kebab-case** form, `<slug>` (`OrbRush` → `orb-rush`).
- Each `Capability` must exist under `src/framework/capabilities/` **with a `shared/init.lua`
  descriptor** (`Id`, `Depends`, `Priority`). The descriptor is what makes the capability resolvable in a
  realm where it has no part of its own, and what makes the mapped node a module instead of a folder. The
  generator refuses unknown ones, so a typo cannot produce a game that will not boot.
- The generator never overwrites: if `src/games/<Name>` or `projects/<slug>.project.json` exists, it
  exits with an error and writes nothing.

It writes four artefacts and nothing else:

```
src/games/<slug>/shared/Game.lua              the manifest (composition + config)
src/games/<slug>/server/Bootstrap.server.lua  server host
src/games/<slug>/client/Bootstrap.client.lua  client host
projects/<slug>.project.json                  the Rojo project for this game
```

## 2. The manifest

`src/games/<Name>/shared/Game.lua` is the single source of truth for what the game composes:

```lua
--!strict
return {
    Name = "OrbRush",
    Capabilities = { "Feedback", "Economy" },
    Config = {
        -- the game's own numbers; see §6
    },
}
```

- `Capabilities` is the composition. A capability that is **not** listed is **not** composed.
- The registry validates the list at boot: an unknown id, a missing dependency or a cycle fails
  immediately with a clear message, never mid-session.
- Each capability's own defaults are overridden by `Config` (capability default < game config).
- Add a capability by adding it to this list **and** to the generated project (§4). Re-running
  `scripts/new-game.sh` is not possible once the game exists, so edit both by hand — or delete the game
  and regenerate it if it has no work in it yet.

## 3. The realm hosts

Roblox separates code by realm, so a game has two entry points:

```lua
-- src/games/<Name>/server/Bootstrap.server.lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Game = require(ReplicatedStorage.Games.<Name>.Game)
local Runner = require(ServerScriptService.Framework.Platform.Runner)

Runner.startServer(Game)
```

```lua
-- src/games/<Name>/client/Bootstrap.client.lua
local PlayersService = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = require(ReplicatedStorage.Games.<Name>.Game)
local Runner = require(PlayersService.LocalPlayer.PlayerScripts.Framework.Platform.Runner)

Runner.startClient(Game)
```

The runner loads each composed capability's module **for that realm**, orders them by
`Depends`/`Priority`, calls `Init` then `Start`, and isolates failures: a capability that throws is
logged and skipped instead of taking the game down. Capabilities reach each other only through
`ctx.get(id)`, never by touching internals.

## 4. The Rojo project

`projects/<slug>.project.json` is **generated**, never hand-written, and it maps each capability **per
realm**:

```
src/framework/core                        -> ReplicatedStorage.Framework.Core
src/framework/platform/{shared,server,client}
src/framework/capabilities/<Id>/{shared,server,client}
src/games/<slug>/{shared,server,client}   -> ReplicatedStorage.Games.<Name>, ServerScriptService.Games.<Name>, StarterPlayerScripts.Games.<Name>
```

Only the realms a capability actually has are mapped, so a shared-only capability produces a valid
project. A capability with no `shared/`, `server/` or `client/` folder is rejected by the generator,
because it could not produce a buildable mapping.

Two rules make this work, and breaking either breaks the build:

- Rojo resolves `$path` **relative to the project file**, so a project in `projects/` refers to the
  sources as `../src/...`.
- A capability's `server` and `client` code must **never** be mapped into `ReplicatedStorage`. That is
  why the mapping is per realm instead of a single folder.

## 5. What goes in a game, and what does not

| Goes in the game                                       | Goes in the framework                                            |
| ------------------------------------------------------ | ---------------------------------------------------------------- |
| World spec (islands, structures, spawn points as data) | `Worldgen`, `Environment` (how to build a world)                 |
| Game rules and balance numbers (in `Config`)           | `Economy`, `Reward`, `Progress` (how currency/achievements work) |
| Content by asset id (audio, images)                    | `Audio`, `Images` (how to play/show them)                        |
| Which capabilities it composes                         | The capabilities themselves                                      |

If a game needs something the framework does not have, it is **not** written in the game: it is added
as a capability, so every game gets it. A capability is born abstract, configured per game.

## 6. Config

Numbers live in `Config` (the manifest), not in logic, so balance can be tuned without touching code:
spawn counts, respawn times, currency values, chances, intervals.

**A capability reads its own settings from a key named after it**: `Config.Environment` is `Environment`'s
block, `Config.Worldgen` is `Worldgen`'s, and so on. A capability always has defaults, so a game only
writes what it wants to change. For example, an endless world:

**An endless game is two lines:** `Worldgen.Mode = "Infinite"` streams the world around the players, and
`Collectables.Mode = "World"` puts the pickups on the generated platforms and takes them away with their
chunk. Use `Worldgen.Mode = "Bounded"` (with `MapRadius`, `IslandCount`, …) and
`Collectables.Mode = "Disc"` (with `Count`, `MapRadius`, `Height`) for a closed map instead.

```lua
Config = {
    Worldgen = {
        Mode = "Infinite",
        ChunkSize = 256,
        ViewChunks = 2,
    },
    Collectables = {
        Mode = "World",
        PerPlatform = { 2, 4 },
    },
    Environment = { DayLengthSeconds = 240 },
}
```

Two more capabilities keep players coming back, and both are config-only:```lua
Config = {
-- A streak that grows for seven days and starts over after a missed day.
DailyRewards = { Cycle = { 10, 20, 30, 50, 75, 100, 200 } },

    -- The board ranks the coin balance by default; Counter = "orbs" ranks a counter.
    Leaderboard = { PublishSeconds = 60, TopCount = 10 },

}

````

The world is reproducible from a **seed**, and that seed is config: `Worldgen.Seed` decides the platforms,
and `Collectables.Seed` decides which orbs sit on them. Both default to the same value, so a game that
changes only one still works (the orbs follow the platforms the world actually reports) — but a game that
wants a whole new world should set **both**.

Sound is config too — and **free**: the framework never uploads audio (uploading costs Robux), so the ids
come from Roblox's own catalogue and you pick them:

```lua
Audio = {
    -- An ambient bed, looped.
    Ambient = { SoundId = "rbxassetid://<id>", Volume = 0.35 },

    -- Named sounds, available to the hooks below.
    Sfx = {
        Collect = { SoundId = "rbxassetid://<id>", Volume = 0.6 },
        Purchase = { SoundId = "rbxassetid://<id>", Volume = 0.7 },
    },

    -- When a composed capability signals something, play a sound. A hook naming a
    -- capability the game does not compose is skipped, not an error.
    Hooks = {
        { Capability = "Collectables", Signal = "collected", Sfx = "Collect" },
        { Capability = "Shop", Signal = "purchased", Sfx = "Purchase" },
    },
}
````

A `SoundId` must **look like** `rbxassetid://123456`; anything else is refused while the config is read, so
a malformed id fails loudly instead of playing silence. The shape is all the framework can check: whether the
asset exists is Roblox's to say, and the framework will not call the network to find out. A wrong-but-valid id
plays nothing, and the tooling cannot tell you that — the playtest can.

## 7. Verify

```bash
./scripts/verify.sh
```

The single gate runs:

- `stylua --check .` (formatting) and `selene src/` (lint)
- `luau-analyze` over the pure trees (`core/` must stay free of the Roblox API)
- `rojo sourcemap` + `rojo build` of **every** `projects/*.project.json`
- every pure spec (`tests/**/*.spec.luau`) and every shell spec (`tests/**/*.spec.sh`)

Tools that are not installed are skipped with a warning. The only step that cannot be automated here is
the **visual playtest** in Studio, which is the human step.

## 8. Ship

One command, with the slug as the only argument. It builds the place, publishes the version, pushes
the name and description, and writes the art:

```bash
scripts/ship.sh <slug>
```

```bash
scripts/ship.sh <slug> --dry-run   # prints what it would do, touches nothing
```

The key comes from `ROBLOX_API_KEY` or the macOS keychain, never from a file. The icon and the
thumbnails are written to `build/storefront/<slug>/` for the one manual drag — Roblox has no endpoint
that uploads them — and flipping the experience to Public is a dashboard switch for the same reason.
Everything else the API allows is in that one command.

## 8b. A second game in the same repo

`src/games/coin-rush` is a **different game** built the same way, and it is the honest test of everything
above: it is a **timed round** — grab what you can in 60 seconds, and the arena starts over — where Orb Rush is
an endless collectathon.

What it costs to add it:

- a **manifest** (`src/games/coin-rush/shared/Game.lua`) with its own numbers: a small fixed arena, a short
  day, a cheaper-but-dearer economy, its own HUD rows, its own funnel, and a board that ranks its own counter
  (`Leaderboard.Counter = "rush_score"`);
- **two hosts** (generated, unchanged);
- **one rule module** (`src/games/coin-rush/server/Round.lua`, ~25 lines) that connects the composed
  capabilities: a pickup scores, the clock expiring resets the pickups and starts the next round.

Everything else — the arena, the pickups, the coins, the milestones, the shop, the board, the HUD, the streak,
the sounds and the clock — is a capability, and the framework gained exactly two small pieces to make it
possible (`capabilities/Timers`, `Collectables.reset()`). **That is the framework's claim, tested**: a game is
composition plus content, and if a game needs general behaviour, that behaviour is a capability.

## 8c. A game with no logic at all

`src/games/collect-an-orb` is a **simulator** — the genre Roblox's charts reward most — and it is the
cleanest statement of what the framework claims: **its folder holds a manifest and nothing else.**

Its loop is collect → upgrade → **rebirth**: collecting pays coins, the shop sells upgrades, and when the
coins cover the next rung the player **prestiges**, resetting the farm for a permanent multiplier that
`Economy` composes with any Robux pass they own. The rebirth needs no button because
`capabilities/Rebirth` can act on its own (`AutoRebirth = true`), the same way `DailyRewards` claims on join.

What the game configures is data:

```lua
Rebirth = {
    AutoRebirth = true,
    Levels = { { Coins = 1000, Multiplier = 2 }, { Coins = 10000, Multiplier = 4 }, … },
    Reset = { "upgrade_Speed", "upgrade_Magnet" },   -- and never `rebirth_count`
},
Leaderboard = { Counter = "rebirth_count" },         -- rank the prestige, not the coins
```

`Rebirth` earned its place in the framework the way the rules say: the second game needed a clock
(`capabilities/Timers`), this one needed a prestige (`capabilities/Rebirth`), and **the game itself added
neither a module nor a line of logic**.

## 9. Checklist

- [ ] `scripts/new-game.sh <Name> [Capability...]` ran and the four artefacts exist.
- [ ] The manifest lists exactly the capabilities the game composes.
- [ ] The game's numbers are in `Config`, not in logic.
- [ ] Anything reusable was added as a capability instead of inside the game.
- [ ] `./scripts/verify.sh` is green.
- [ ] The visual playtest in Studio was done (the human step).
