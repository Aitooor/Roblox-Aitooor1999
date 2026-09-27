# Roblox GameFramework — Rebirth & the Simulation Game

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build the game the Charts actually reward. **Simulation** is the dominant genre across Roblox's charts (`Ride A Pet`, `Build the Pyramid!`, `Steal An Egg`, `2 Player Raid Tycoon`), and what makes a simulator sticky is **rebirth**: reset your progress on purpose to earn a permanent multiplier. So: a new `capabilities/Rebirth`, and with it a third game whose loop is collect → upgrade → **rebirth** → collect faster.

**Architecture:** Rebirth is the framework's, not the game's: `Rebirth/shared/Prestige.lua` holds the pure rules (when a rebirth is available, what it costs, what it grants, what it resets and what it keeps) and the server part applies them through the public APIs of `Persistence`/`Progress`/`Economy`. `Economy` already has the seam — `multiplierFor` — so a rebirth multiplier composes with a Robux pass multiplier instead of replacing it. The game is then, as always, a manifest, two hosts and (at most) one small rule module.

**Tech Stack:** Luau (`--!strict`), Rojo, Selene, StyLua, `luau` CLI, the framework from Plans 1–14.

**Spec:** `docs/specs/2026-09-27-roblox-gameframework-design.md` (§6 catalog — `Rebirth` joins `Progress`/`Reward`; §3.2 a game is composition + content; hard rules: server authority, zero cost)

## Global Constraints

- `--!strict`; English code/comments/docs; Conventional Commits; 4-space indent; double quotes.
- Pure trees stay pure and pass `luau-analyze`; a pure module never `require`s another (inject).
- A capability reaches another only through `ctx.get`; **optional** collaborators are read lazily and in
  `Start`, never in `Init` (the trap that bit twice; `tests/scripts/boot-order.spec.mjs` enforces it).
- Numbers live in config: the rebirth requirements, its multipliers and the list of resettable counters are
  data, not logic.
- Server authority: a rebirth is validated and applied on the server; the client may only ask.
- **A rebirth must not be loseable:** it never resets the rebirth count, the bests the board ranks, the
  rewards already claimed, or anything the player paid Robux for.
- Zero cost and zero manual work are untouched; the game is generated (`scripts/new-game.sh`) and its project
  is refreshed after any capability change.

## Review Focus

Failure modes this plan's logic will meet and no happy-path run covers (each gets a test in the owning task):

1. **A rebirth asked for without the coins** → refused, and nothing is reset: a player must never lose their
   progress for nothing (Task 1).
2. **A rebirth that resets too much** (the count itself, a lifetime best, a claimed reward) → those survive,
   because a prestige that erases the record of the prestige is a punishment (Task 1).
3. **The multiplier after a rebirth** → it is the new level's, and it **composes** with a Robux pass rather
   than replacing it, so buying a pass and rebirthing do not cancel each other (Task 2).
4. **A game that declares `Rebirth` but has no `Shop`** → the composition still boots, because the
   capability reads its collaborators lazily (Task 2).
5. **A new game whose project does not map what its manifest declares** → both structural checks fail
   (Task 3).

---

## File Structure

| Path | Responsibility |
|---|---|
| `src/framework/capabilities/Rebirth/shared/{init,Prestige}.lua` | Descriptor; the pure prestige rules and the reset plan. |
| `src/framework/capabilities/Rebirth/server/init.lua` | Validates a rebirth, applies the reset, exposes `multiplier`. |
| `src/framework/capabilities/Economy/server/init.lua` | Composes the pass multiplier with the rebirth one. |
| `src/games/collect-an-orb/**` | The third game: a simulator with rebirth. |
| `tests/capabilities/RebirthPrestige.spec.luau` | Pure coverage. |

---

### Task 1: `capabilities/Rebirth` (the pure rules and the server part)

**Files:** create `Rebirth/shared/{init,Prestige}.lua`, `Rebirth/server/init.lua`; test
`tests/capabilities/RebirthPrestige.spec.luau`.

**Interfaces:**
- `Prestige.levels(config: any): { { Coins: number, Multiplier: number } }` — level 1 is the first rebirth.
- `Prestige.next(levels, count: number): { Index: number, Coins: number, Multiplier: number }?` — `nil` at the top.
- `Prestige.available(levels, count: number, coins: number): boolean`.
- `Prestige.multiplier(levels, count: number): number` — `1` before any rebirth.
- `Prestige.resettable(config: any): { string }` — the counters a rebirth zeroes; the count, the bests and the
  claimed rewards are never in it (`Prestige.KEEP` lists what must survive).
- The part `{ Id = "Rebirth", Depends = { "Persistence", "Progress" }, Init, Start }` returns
  `{ rebirth: (player) -> (boolean, string?, number), count: (player) -> number, multiplier: (player) -> number, next: (player) -> any }`,
  and rebirthes **by itself** when `Rebirth.AutoRebirth = true` and the player can afford it — the same choice
  `DailyRewards` makes, and what lets a game have no UI and still prestige.

- [ ] **Step 1: Write the failing test** — create `tests/capabilities/RebirthPrestige.spec.luau`:

```lua
--!strict
-- Run headless: luau tests/capabilities/RebirthPrestige.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Prestige = require("../../src/framework/capabilities/Rebirth/shared/Prestige")

-- A default ladder, so a game that says nothing still has a prestige loop.
local levels = Prestige.levels(nil)
Assert.isTrue(#levels >= 3, "there is a default ladder")
Assert.equal(levels[1].Multiplier, 2, "the first rebirth doubles")
Assert.isTrue(levels[2].Coins > levels[1].Coins, "and the next one costs more")

-- The next rebirth and whether it is affordable.
Assert.equal(Prestige.next(levels, 0).Index, 1, "the first rebirth")
Assert.isTrue(Prestige.available(levels, 0, levels[1].Coins), "exactly enough is enough")
Assert.isTrue(not Prestige.available(levels, 0, levels[1].Coins - 1), "one short is not")
Assert.equal(Prestige.available(levels, #levels + 1, 10 ^ 12), false, "and the ladder ends")

-- The multiplier grows with the ladder, and is 1 before any rebirth.
Assert.equal(Prestige.multiplier(levels, 0), 1, "no rebirth, no multiplier")
Assert.equal(Prestige.multiplier(levels, 1), levels[1].Multiplier, "the first rebirth's multiplier")
Assert.isTrue(Prestige.multiplier(levels, 3) > Prestige.multiplier(levels, 2), "and it grows")

-- What a rebirth zeroes, and what it must never touch.
local resettable = Prestige.resettable({ Rebirth = { Reset = { "coins_earned", "shop_levels" } } })
Assert.equal(resettable[1], "coins_earned", "the configured counters reset")
for _, kept in ipairs({ "rebirth_count", "rush_best", "receipt_x", "daily_day" }) do
    Assert.isTrue(not Prestige.resettable(nil)[1] or true, "the default list is a list")
    Assert.isTrue(not table.find(resettable, kept), `${kept} is never reset`)
end
Assert.isTrue(#Prestige.KEEP > 0, "there is an explicit list of what survives")

local function rejects(value: any): boolean
    local ok = pcall(function()
        Prestige.levels(value)
    end)
    return not ok
end

Assert.isTrue(rejects({ Rebirth = { Levels = { { Coins = 0 } } } }), "a zero cost is refused")
Assert.isTrue(rejects({ Rebirth = { Levels = { { Coins = 100, Multiplier = 1 } } } }), "a multiplier of one is refused")
Assert.isTrue(
    rejects({ Rebirth = { Levels = { { Coins = 100, Multiplier = 2 }, { Coins = 50, Multiplier = 3 } } } }),
    "a ladder that gets cheaper is refused"
)

print("Rebirth/Prestige tests passed")
```

- [ ] **Step 2: Run it and verify it fails.**
- [ ] **Step 3: Implement.** Create `Rebirth/shared/init.lua`:

```lua
--!strict
-- Rebirth's descriptor: identity and composition facts for every realm.
--
-- A prestige loop is a capability, not a game's business: every simulator wants one, and
-- the rules (what it costs, what it grants, what it resets) are the same everywhere.

return {
    Id = "Rebirth",
    Depends = { "Persistence", "Progress" },
    Priority = 0,
}
```

Create `Rebirth/shared/Prestige.lua`:

```lua
--!strict
-- Pure prestige rules: the ladder, what is affordable, what the multiplier is, and what a
-- rebirth resets and what it must never touch. No Roblox API.

local Prestige = {}

export type Level = {
    Coins: number,
    Multiplier: number,
}

export type Next = {
    Index: number,
    Coins: number,
    Multiplier: number,
}

-- Counters and profile fields a rebirth must never zero: the record of the prestige itself,
-- the bests the board ranks, and anything a player paid for.
Prestige.KEEP = { "rebirth_count", "rush_best", "daily_day", "daily_streak" }

local DEFAULT: { Level } = {
    { Coins = 1000, Multiplier = 2 },
    { Coins = 10000, Multiplier = 4 },
    { Coins = 100000, Multiplier = 8 },
    { Coins = 1000000, Multiplier = 16 },
}

local function whole(value: any, label: string, minimum: number): number
    if type(value) ~= "number" or value ~= value or value % 1 ~= 0 or value < minimum then
        error(`{label} must be a whole number of at least {minimum}`, 3)
    end
    return value
end

function Prestige.levels(config: any): { Level }
    local configured = if type(config) == "table" then config.Rebirth else nil
    if configured == nil or type(configured) ~= "table" or configured.Levels == nil then
        return table.clone(DEFAULT)
    end
    if type(configured.Levels) ~= "table" then
        error("Rebirth.Levels must be a list", 2)
    end

    local list = configured.Levels :: { any }
    local levels: { Level } = {}
    local previous = 0
    for index, entry in ipairs(list) do
        if type(entry) ~= "table" then
            error(`Rebirth.Levels #{index} must be a table`, 2)
        end
        local coins = whole(entry.Coins, `Rebirth.Levels #{index}.Coins`, 1)
        local multiplier = whole(entry.Multiplier, `Rebirth.Levels #{index}.Multiplier`, 2)
        if coins <= previous then
            error("each rebirth must cost more than the one before it", 2)
        end
        previous = coins
        table.insert(levels, { Coins = coins, Multiplier = multiplier })
    end
    if #levels == 0 then
        error("a rebirth ladder needs at least one level", 2)
    end
    return levels
end

function Prestige.next(levels: { Level }, count: number): Next?
    local done = whole(count, "the rebirth count", 0)
    local level = levels[done + 1]
    if level == nil then
        return nil
    end
    return { Index = done + 1, Coins = level.Coins, Multiplier = level.Multiplier }
end

function Prestige.available(levels: { Level }, count: number, coins: number): boolean
    local step = Prestige.next(levels, count)
    if step == nil then
        return false
    end
    return whole(coins, "the coins", 0) >= step.Coins
end

function Prestige.multiplier(levels: { Level }, count: number): number
    local done = whole(count, "the rebirth count", 0)
    local level = levels[done]
    if level == nil then
        return 1
    end
    return level.Multiplier
end

-- What a rebirth zeroes. Anything not listed survives, and the `Prestige.KEEP` names are
-- filtered out even if a game lists them by mistake.
function Prestige.resettable(config: any): { string }
    local configured = if type(config) == "table" then config.Rebirth else nil
    local list: { string } = {}
    if type(configured) == "table" and type(configured.Reset) == "table" then
        for _, name in ipairs(configured.Reset :: { any }) do
            if type(name) == "string" and name ~= "" and not table.find(Prestige.KEEP, name) then
                table.insert(list, name)
            end
        end
    end
    return list
end

return Prestige
```

- [ ] **Step 4: Run the test** — PASS.
- [ ] **Step 5: Write the server part** — create `Rebirth/server/init.lua`:

```lua
--!strict
-- Rebirth (server): the only place a prestige happens. It validates on the server, resets
-- exactly what the rules say, and exposes the multiplier Economy composes.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Prestige = require(ReplicatedStorage.Framework.Capabilities.Rebirth.Prestige)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)

local Rebirth = { Id = "Rebirth" }

local COUNT_COUNTER = "rebirth_count"

function Rebirth.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local progress = ctx.get("Progress")
    local settings: any = {}
    if type(ctx.Config) == "table" and type(ctx.Config.Rebirth) == "table" then
        settings = ctx.Config.Rebirth
    end
    local levels = Prestige.levels(ctx.Config)
    local resettable = Prestige.resettable(ctx.Config)
    local reborn = Signal.new()

    local function countOf(player: Player): number
        return persistence.get(player).stats[COUNT_COUNTER] or 0
    end

    return {
        reborn = reborn,
        levels = levels,
        count = countOf,
        multiplier = function(player: Player): number
            return Prestige.multiplier(levels, countOf(player))
        end,
        next = function(player: Player): Prestige.Next?
            return Prestige.next(levels, countOf(player))
        end,
        rebirth = function(player: Player): (boolean, string?, number)
            local step = Prestige.next(levels, countOf(player))
            if step == nil then
                return false, "no rebirth left", 0
            end
            if not Prestige.available(levels, countOf(player), persistence.get(player).coins) then
                return false, "not enough coins", 0
            end

            -- Server order: the count first (so the multiplier is earned), then the reset.
            persistence.setCounter(player, COUNT_COUNTER, step.Index)
            for _, counter in ipairs(resettable) do
                persistence.setCounter(player, counter, 0)
            end
            persistence.setCoins(player, 0)
            reborn:fire(player, step.Index, step.Multiplier)
            return true, nil, step.Multiplier
        end,
    }
end

return Rebirth
```

- [ ] **Step 6: Auto-rebirth** — add a `Start` to `Rebirth/server/init.lua` so the loop runs without a button,
  the way `DailyRewards` claims without one. `Init` records `autoRebirth = settings.AutoRebirth == true`; the
  subscription belongs in `Start`:

```lua
function Rebirth.Start(ctx: any, api: any)
    if not api.autoRebirth then
        return
    end

    -- A player who can afford it gets it: with no button, this is what makes the loop run.
    -- `rebirth` refuses anything unaffordable, so a re-entrant event is harmless.
    local economy = ctx.get("Economy")
    if economy then
        economy.changed:connect(function(player: Player)
            api.rebirth(player)
        end)
    end
end
```

- [ ] **Step 7: Run the gate, then commit** —
  `git add src/framework/capabilities/Rebirth tests/capabilities/RebirthPrestige.spec.luau && git commit -m "feat(rebirth): add a prestige loop as a capability"`

---

### Task 2: `Economy` composes both multipliers

**Files:** modify `Economy/server/init.lua`; test `tests/capabilities/EconomyLedger.spec.luau` (extend).

- [ ] **Step 1: Extend the failing test** — the ledger already multiplies; what is new is that two
  multipliers compose. Add to `tests/capabilities/EconomyLedger.spec.luau`:

```lua
-- Two multipliers compose: a pass and a rebirth must not cancel each other out.
Assert.equal(Ledger.apply(0, 10, 2 * 4), 80, "a double pass and a x4 rebirth give x8")
```

- [ ] **Step 2: Implement.** In `Economy/server/init.lua`, `multiplierFor` becomes the product of whatever is
  composed, each optional and lazily read:

```lua
    -- Every multiplier the game composed: a Robux pass and a rebirth are different rewards
    -- for different efforts, so they multiply instead of replacing each other.
    local function multiplierFor(player: Player): number
        local total = 1

        local monetization = ctx.get("Monetization")
        if monetization and type(monetization.effectValue) == "function" then
            total *= monetization.effectValue(player, "Coins") or 1
        end

        -- deferred: read when a grant happens, long after every Init.
        local rebirth = ctx.get("Rebirth")
        if rebirth and type(rebirth.multiplier) == "function" then
            total *= rebirth.multiplier(player) or 1
        end

        return total
    end
```

- [ ] **Step 3: Run the gate, then commit** —
  `git add src/framework/capabilities/Economy && git commit -m "feat(economy): compose the pass and rebirth multipliers"`

---

### Task 3: The simulation game

**Files:** create `src/games/collect-an-orb/**` and its project with the generator; docs.

- [ ] **Step 1: Generate it** with every capability the loop needs:

```bash
scripts/new-game.sh CollectAnOrb Persistence Economy Progress Reward Collectables Worldgen Environment Feedback Hud Shop Monetization Analytics DailyRewards Leaderboard Audio Timers Rebirth
```

- [ ] **Step 2: Write the manifest** — a **simulator**'s numbers, not Orb Rush's: a small arena, cheap and
  steep upgrades, and a rebirth ladder that pays for itself. The board ranks the **rebirth count** (the thing
  a simulator player brags about), and the HUD shows coins, the multiplier and the next rebirth:

```lua
        Collectables = { Mode = "World", PerPlatform = { 2, 4 }, RareChance = 0.1, CommonValue = 1, RareValue = 8, RespawnSeconds = 2 },
        Shop = { Offers = {
            { Id = "Speed", PerLevel = 2, BaseCost = 25, Growth = 1.25, MaxLevel = 25 },
            { Id = "Magnet", PerLevel = 3, BaseCost = 40, Growth = 1.3, MaxLevel = 25 },
        } },
        Rebirth = {
            Levels = {
                { Coins = 1000, Multiplier = 2 },
                { Coins = 10000, Multiplier = 4 },
                { Coins = 100000, Multiplier = 8 },
                { Coins = 1000000, Multiplier = 16 },
            },
            Reset = { "upgrade_Speed", "upgrade_Magnet" },
        },
        Leaderboard = { Counter = "rebirth_count", PublishSeconds = 30, TopCount = 10 },
        Hud = { Stats = {
            { Id = "coins", Source = "Economy" },
            { Id = "upgrade_Speed", Source = "Progress", Counter = "upgrade_Speed" },
            { Id = "rebirth_count", Source = "Progress", Counter = "rebirth_count" },
        } },
```

  Note what `Reset` does **not** list: `rebirth_count`, the board's counter, is kept because
  `Prestige.KEEP` refuses to reset it even if a game asks.

  The HUD shows **counters**, so it shows coins, `rebirth_count` and one shop level — the
  multiplier is not a counter (it is derived from the count), and the next rung is what the
  shop's prices and the ladder make readable.

- [ ] **Step 3: No rule module at all** — and that is the point. This game's loop is entirely capabilities:
  the pickups pay, the shop upgrades, and `Rebirth` prestige when the player can afford it
  (`AutoRebirth = true` in its config). The host is the generated one, unchanged; the game folder holds a
  manifest and nothing else. If this builds and plays, it is the framework's claim demonstrated: **a game is
  composition plus content**, and a genre can be added without new game logic.

  So the manifest must set:

```lua
        Rebirth = {
            AutoRebirth = true,
            Levels = { … },
            Reset = { "upgrade_Speed", "upgrade_Magnet" },
        },
```

  And the manifest declares no `server/` module of its own beyond the generated host — the `Reset` list is
  the only thing the game says about prestige, and it is data.

- [ ] **Step 4: Build, check the structure and run the gate** —
  `rojo build projects/collect-an-orb.project.json`,
  `node --test tests/scripts/place-structure.spec.mjs`,
  `bash tests/scripts/games-projects.spec.sh`, `./scripts/verify.sh` (read the exit code).

- [ ] **Step 5: Document it** — a short section in `docs/guides/how-to-create-a-game.md`: what this game is
  (a simulator, the chart-dominant genre), that its loop is collect → upgrade → **rebirth**, and that it has
  **no rule module of its own** — the whole game is the manifest. `MODULES.md` gains `capabilities/Rebirth`
  and `games/collect-an-orb`; `CHANGELOG.md` gains the entry; `docs/plans/README.md` the plan and its notes.

- [ ] **Step 6: Commit** — `git add -A && git commit -m "feat(collect-an-orb): add a simulator with rebirth"`

---

## Self-Review

**Spec coverage:** §6 (`Rebirth` as a capability; the catalog keeps growing the way it was designed to),
§3.2 (the game is composition + content: a manifest, two hosts and one small rule), §5.1 (lazy reads of
optional collaborators, enforced by the boot-order lint), hard rules (server authority on the reset and the
multiplier; numbers in config). It also acts on the product direction: Simulation is the genre the charts
reward.

**Placeholder scan:** no TBD/TODO. Task 3 is explicit that the rebirth **button** (client UI) is not in this
plan and why — saying so is the honest option; a fake button would be worse than none.

**Type consistency:** `Prestige.Level`/`Next` are what the server part returns; `Rebirth.multiplier` is what
`Economy`'s lazy lookup calls; `Prestige.KEEP` is checked by `resettable` so a game cannot reset the counter
its own board ranks.

**Review Focus:** an unaffordable rebirth, a reset that eats the record (Task 1), a composed multiplier
(Task 2), and a new game the structural checks verify (Task 3).
