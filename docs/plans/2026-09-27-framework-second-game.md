# Roblox GameFramework — Second Game: Coin Rush (a timed round)

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Prove the framework by building a **second, different game** with it: `coin-rush`, a **timed round** where players grab as much as they can before the clock runs out, the arena's pickups reset between rounds, and the board ranks their best round. To get there honestly, one small capability is added — `capabilities/Timers` — plus a `reset()` on `Collectables`, because a round needs a clock and needs the world to start over.

**Architecture:** Nothing about the new game is reusable logic: `coin-rush` is a manifest, two hosts and one small **rule module** that composes what the framework already offers (`Timers` fires, the game resets the pickups and counts the score, `Leaderboard` ranks it). `Timers` follows the house pattern — a pure countdown model plus a server part — and `Collectables.reset()` is the capability learning to start over, which is exactly what a round-based game needs from it.

**Tech Stack:** Luau (`--!strict`), Rojo, Selene, StyLua, `luau` CLI, the framework from Plans 1–13.

**Spec:** `docs/specs/2026-09-27-roblox-gameframework-design.md` (§3.2 a game is composition + content, §6 catalog — `Timers` is a backlog entry this plan promotes, §7 the generator)

## Global Constraints

- `--!strict`; English code/comments/docs; Conventional Commits; 4-space indent; double quotes.
- Pure trees stay pure and pass `luau-analyze`; a pure module never `require`s another (inject).
- A capability reaches another only through `ctx.get`; a game's own module receives the runners' `apis`
  (the runners return `{ apis, destroy }` since Plan 13), never the internals of a capability.
- **The second game must add no general framework behaviour**: if it needed some, that would be a capability
  (project rule 1). What it adds is content: its arena's numbers, its economy, its cycle, its board.
- **Zero cost** and **zero manual work**: a new game is `scripts/new-game.sh` plus a manifest, and its project
  is generated (`--refresh` after any capability change).
- Server authority: the clock, the score and the reset are the server's.
- Nothing destructive: `coin-rush` is new, and Orb Rush is untouched.

## Review Focus

Failure modes this plan's logic will meet and no happy-path run covers (each gets a test in the owning task):

1. **A countdown ticked past zero** → it clamps to zero and reports "expired" **once**, not once per tick
   (Task 1).
2. **A tick with a nonsense delta** (negative, NaN, huge) → refused or clamped, so a clock cannot run
   backwards or jump a round (Task 1).
3. **A round ending** → the pickups are actually back, so the next round is playable and not an empty arena
   (Task 2).
4. **A game that declares a capability the project does not map** → the build fails loudly (the derived
   structural check from Plan 11), not in Studio (Task 3).
5. **The second game's board ranking the wrong thing** → the configured `Counter` exists and is the round
   score, so the ranking means what the game says it means (Task 3).

---

## File Structure

| Path | Responsibility |
|---|---|
| `src/framework/capabilities/Timers/shared/{init,Countdown}.lua` | Descriptor; the pure countdown model. |
| `src/framework/capabilities/Timers/server/init.lua` | A ticking clock that fires `expired` once. |
| `src/framework/capabilities/Collectables/server/init.lua` | Gains `reset()`. |
| `src/games/coin-rush/shared/Game.lua` | The new game's composition and its numbers. |
| `src/games/coin-rush/server/{Bootstrap.server.lua,Round.lua}` | The host and the game's own round rule. |
| `src/games/coin-rush/client/Bootstrap.client.lua` | The client host. |
| `projects/coin-rush.project.json` | Generated. |
| `tests/capabilities/TimersCountdown.spec.luau` | Pure coverage. |
| `tests/scripts/coin-rush.spec.sh` | The new game builds and is shaped right. |
| `docs/guides/how-to-create-a-game.md`, `MODULES.md`, `docs/plans/README.md`, `CHANGELOG.md` | Docs. |

---

### Task 1: `capabilities/Timers` and `Collectables.reset()`

**Files:** create `Timers/shared/{init,Countdown}.lua`, `Timers/server/init.lua`; modify
`Collectables/server/init.lua`; test `tests/capabilities/TimersCountdown.spec.luau`.

**Interfaces:**
- `Countdown.start(seconds: number): State` where `State = { Remaining: number, Running: boolean }`;
  `Countdown.tick(state: State, seconds: number): (State, boolean)` — the second value is `true` exactly
  once, on the tick that reaches zero; `Countdown.remaining(state): number`.
- The part `{ Id = "Timers", Depends = {}, Init, Start }` returns
  `{ start: (seconds) -> (), stop: () -> (), remaining: () -> number, expired: Signal }`.
- `Collectables.reset()`: the pickups go and come back, so the next round has an arena.

- [ ] **Step 1: Write the failing test** — create `tests/capabilities/TimersCountdown.spec.luau`:

```lua
--!strict
-- Run headless: luau tests/capabilities/TimersCountdown.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Countdown = require("../../src/framework/capabilities/Timers/shared/Countdown")

local clock = Countdown.start(10)
Assert.equal(clock.Remaining, 10, "a started clock knows its time")
Assert.isTrue(clock.Running, "and is running")

local after, expired = Countdown.tick(clock, 4)
Assert.equal(after.Remaining, 6, "a tick takes time off")
Assert.isTrue(not expired, "and nothing has expired yet")
Assert.equal(clock.Remaining, 10, "the input clock is not mutated")

-- Reaching zero expires once, and ticking again does not expire again.
local reached, firstExpiry = Countdown.tick(after, 6)
Assert.equal(reached.Remaining, 0, "the clock reaches zero")
Assert.isTrue(firstExpiry, "and reports it")
Assert.isTrue(not reached.Running, "a spent clock is not running")
Assert.isTrue(not Countdown.tick(reached, 5), "a spent clock does not expire twice")

-- Ticking past zero clamps instead of going negative.
local over, overExpired = Countdown.tick(Countdown.start(3), 99)
Assert.equal(over.Remaining, 0, "a big tick clamps at zero")
Assert.isTrue(overExpired, "and still expires once")

-- A stopped clock does not move.
local stopped = Countdown.start(5)
stopped = { Remaining = stopped.Remaining, Running = false }
local still, stillExpired = Countdown.tick(stopped, 3)
Assert.equal(still.Remaining, 5, "a stopped clock does not tick")
Assert.isTrue(not stillExpired, "and does not expire")

local function rejectsSeconds(value: any): boolean
    local ok = pcall(function()
        Countdown.start(value)
    end)
    return not ok
end

local function rejectsDelta(value: any): boolean
    local ok = pcall(function()
        Countdown.tick(Countdown.start(5), value)
    end)
    return not ok
end

Assert.isTrue(rejectsSeconds(0), "a zero-length clock is refused")
Assert.isTrue(rejectsSeconds(-1), "a negative clock is refused")
Assert.isTrue(rejectsDelta(-1), "a negative tick is refused")
Assert.isTrue(rejectsDelta(0 / 0), "a nan tick is refused")

print("Timers/Countdown tests passed")
```

- [ ] **Step 2: Run it and verify it fails.**
- [ ] **Step 3: Implement.** Create `Timers/shared/init.lua`:

```lua
--!strict
-- Timers' descriptor: identity and composition facts for every realm.
--
-- A clock is a thing a game wants and no game should write: a round, a cooldown, a
-- respawn window. Pure maths in `Countdown`, one ticking loop in the server part.

return {
    Id = "Timers",
    Depends = {},
    Priority = 0,
}
```

Create `Timers/shared/Countdown.lua`:

```lua
--!strict
-- Pure countdown model. No Roblox API, so "does it expire once or every tick?" is a
-- question a test answers.

local Countdown = {}

export type State = {
    Remaining: number,
    Running: boolean,
}

local function positive(value: any, label: string): number
    if type(value) ~= "number" or value ~= value or value <= 0 then
        error(`{label} must be a positive number`, 3)
    end
    return value
end

function Countdown.start(seconds: number): State
    return { Remaining = positive(seconds, "the length"), Running = true }
end

-- Returns the new clock and whether this tick is the one that reached zero.
function Countdown.tick(state: State, seconds: number): (State, boolean)
    if type(seconds) ~= "number" or seconds ~= seconds or seconds < 0 then
        error("a tick must be a non-negative number", 3)
    end
    if not state.Running then
        return state, false
    end

    local remaining = state.Remaining - seconds
    if remaining > 0 then
        return { Remaining = remaining, Running = true }, false
    end
    return { Remaining = 0, Running = false }, true
end

function Countdown.remaining(state: State): number
    return state.Remaining
end

return Countdown
```

- [ ] **Step 4: Run the test** — PASS.
- [ ] **Step 5: Write the server part** — create `Timers/server/init.lua`:

```lua
--!strict
-- Timers (server): one ticking clock per game, on the server's own time. It is the only
-- place a clock is counted, so two systems never disagree about how long a round is.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Countdown = require(ReplicatedStorage.Framework.Capabilities.Timers.Countdown)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)

local Timers = { Id = "Timers" }

local TICK_SECONDS = 0.25

function Timers.Init(_ctx: any): any
    local expired = Signal.new()
    local state: Countdown.State = { Remaining = 0, Running = false }

    return {
        expired = expired,
        start = function(seconds: number)
            state = Countdown.start(seconds)
        end,
        stop = function()
            state = { Remaining = state.Remaining, Running = false }
        end,
        remaining = function(): number
            return state.Remaining
        end,
        isRunning = function(): boolean
            return state.Running
        end,
        state = function(): Countdown.State
            return state
        end,
    }
end

function Timers.Start(_ctx: any, api: any)
    task.spawn(function()
        while true do
            task.wait(TICK_SECONDS)
            local state, reachedZero = Countdown.tick(api.state(), TICK_SECONDS)
            api.set(state)
            if reachedZero then
                api.expired:fire()
            end
        end
    end)
end

return Timers
```

  The `set`/`state` pair keeps the model pure and the loop the only writer; add them to the API.

- [ ] **Step 6: Give `Collectables` a `reset()`.** In `Collectables/server/init.lua`, extract the disc spawn
  into a local `spawnDisc()`, keep the world spawn as it is, and expose:

```lua
        -- A round-based game needs the arena to start over.
        reset = function()
            for _, record in ipairs(items) do
                record.part:Destroy()
            end
            table.clear(items)
            table.clear(byChunk)
            if mode == "World" then
                for _, chunk in ipairs(worldgen.live()) do
                    spawnFor(chunk.cx, chunk.cz, chunk.platforms)
                end
            else
                spawnDisc()
            end
        end,
```

  The `mode` and `worldgen` locals must be in scope where the API table is built (declare them before the
  `if mode == "World"` block).

- [ ] **Step 7: Run the gate, then commit** —
  `git add src/framework/capabilities/Timers src/framework/capabilities/Collectables tests/capabilities/TimersCountdown.spec.luau && git commit -m "feat(timers): add a countdown a round can be built on"`

---

### Task 2: The new game

**Files:** create `src/games/coin-rush/**` and `projects/coin-rush.project.json` (generated) via the
generator, then replace the manifest and add the round rule.

- [ ] **Step 1: Generate it** (the capabilities must exist already, which Task 1 ensured):

```bash
scripts/new-game.sh CoinRush Persistence Economy Progress Reward Collectables Worldgen Environment Feedback Hud Analytics DailyRewards Leaderboard Audio Timers
```

- [ ] **Step 2: Write the manifest** — replace `src/games/coin-rush/shared/Game.lua` with a game that is
  **not** a re-skin of Orb Rush: a **small bounded arena**, a **60-second round**, a score per round, a
  cheaper economy and its own look. The numbers must differ meaningfully (a smaller map, a shorter day, a
  tighter shop), and the board must rank `rush_score`:

```lua
        Worldgen = { Mode = "Bounded", MapRadius = 60, IslandCount = 5, IslandDistance = 30, CentralRadius = 40, CentralHeight = 4 },
        Collectables = { Mode = "Disc", Count = 25, MapRadius = 55, Height = 3.5, RareChance = 0.2, CommonValue = 2, RareValue = 10, RespawnSeconds = 4 },
        Progress = { Milestones = { 5, 25, 100, 400 } },
        Leaderboard = { Counter = "rush_score", PublishSeconds = 30, TopCount = 10 },
        Timers = {},
        -- …plus Feedback/Hud themed for it, Analytics with its own funnel and name,
        -- DailyRewards with its own cycle, Shop with its own offers.
```

  `rush_score` is a `Progress` counter, which is exactly why the board is configured with `Counter`.

- [ ] **Step 3: Write the game's own rule** — create `src/games/coin-rush/server/Round.lua`:

```lua
--!strict
-- Coin Rush's own rule, and the only thing this game writes: a round lasts N seconds,
-- the pickups come back between rounds, and a pickup scores. Everything else is a
-- capability the manifest composes.

local Round = {}

local ROUND_SECONDS = 60

function Round.start(apis: any)
    local timers = apis.Timers
    local collectables = apis.Collectables
    local progress = apis.Progress

    collectables.collected:connect(function(player: Player, value: number)
        progress.add(player, "rush_score", value)
    end)

    timers.expired:connect(function()
        collectables.reset()
        timers.start(ROUND_SECONDS)
    end)

    timers.start(ROUND_SECONDS)
    return { seconds = ROUND_SECONDS }
end

return Round
```

  And the host drives it, which is what the runners' `apis` return value is for:

```lua
-- src/games/coin-rush/server/Bootstrap.server.lua
local result = Runner.startServer(Game)
local Round = require(script.Parent.Round)
Round.start(result.apis)
```

- [ ] **Step 4: Build it and run the gate** — `rojo build projects/coin-rush.project.json` and
  `./scripts/verify.sh`, reading the exit code.

- [ ] **Step 5: Commit** — `git add src/games/coin-rush projects/coin-rush.project.json && git commit -m "feat(coin-rush): add a timed-round game built from the framework"`

---

### Task 3: Make the second game a check the gate runs, and document it

**Files:** create `tests/scripts/coin-rush.spec.sh`; modify `scripts/verify.sh`, `docs/guides/how-to-create-a-game.md`,
`MODULES.md`, `docs/plans/README.md`, `CHANGELOG.md`.

- [ ] **Step 1: Check every game, not just one.** Generalise the structural check: instead of the hardcoded
  `src/games/orb-rush/shared/Game.lua`, have `tests/scripts/place-structure.spec.mjs` walk **every** game
  under `src/games/*/shared/Game.lua`, build each project, and assert the same things (hosts are runnable
  instances, every declared capability is mapped, no legacy folders). A second game is then structurally
  verified by the same check that exists because the first one shipped broken.
- [ ] **Step 2: Add the new game's build to the shell specs** — `tests/scripts/coin-rush.spec.sh` generates
  nothing: it asserts the **committed** game is present, that its manifest declares `Timers`, and that its
  project maps every capability the manifest names (the same derivation as the structural check, so a
  forgotten `--refresh` fails here instead of in Studio).
- [ ] **Step 3: Document the second game** — a short section in `docs/guides/how-to-create-a-game.md`: what
  Coin Rush is, that it is a second game in the same repo built the same way, and that its only code is a
  round rule (`Round.lua`) — the test of whether a "game" here is composition plus content.
- [ ] **Step 4: `MODULES.md`** gets the new game and `capabilities/Timers`; `CHANGELOG.md` gets the entry.
- [ ] **Step 5: Run the gate, then commit** —
  `git add -A && git commit -m "test(games): check every game structurally and document the second one"`

---

## Self-Review

**Spec coverage:** §3.2 (a game is composition + content: `coin-rush` is a manifest, two hosts and one rule
module), §6 (`Timers`, a backlog entry, is promoted because a round needs a clock), §7 (the project is
generated and refreshed), §12 (the clock ticks at 0.25 s, not per frame). The plan also exercises Plan 13's
`apis` return and Plan 11's derived structural check, which is the point of a second game: it finds the seams
the first one did not.

**Placeholder scan:** no TBD/TODO. Task 2's manifest step names the keys that must differ and shows the ones
that matter; the executor writes the rest of the config in the same file, following the Orb Rush manifest as
the shape. The `Timers/server` step names the two API functions it adds (`state`/`set`) instead of leaving
the loop's writer ambiguous.

**Type consistency:** `Countdown.State` is what the server part holds and what `state`/`set` move around;
`Timers.expired` is what `Round.lua` connects to; `Collectables.reset()` is what `Round.lua` calls between
rounds; `Leaderboard.Counter = "rush_score"` matches the counter `Round.lua` increments, and `Progress`
owns counters.

**Review Focus:** the countdown's expiry and its bad inputs (Task 1), a round that resets (Task 2), and a
game whose project the gate derives from the manifest (Task 3).
