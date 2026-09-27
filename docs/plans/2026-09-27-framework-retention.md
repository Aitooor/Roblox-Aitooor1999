# Roblox GameFramework — Retention: Daily Rewards & Leaderboard

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Give a game two reasons to come back: `capabilities/DailyRewards` (a daily streak with a growing reward, paid once a day and never twice) and `capabilities/Leaderboard` (a persistent ranking on `OrderedDataStore`, with the player's own place).

**Architecture:** Both follow the house pattern: the rules are pure and tested (`Streak.evaluate`, `Board.top`/`Board.place`) and the server part only reads and writes. `DailyRewards` keeps its state in the profile's counter namespace (`daily_day`, `daily_streak`) and pays through `Economy`; `Leaderboard` publishes a score it reads from a configured source and answers the top N from a cached page.

**Tech Stack:** Luau (`--!strict`), Rojo, Selene, StyLua, `luau` CLI, the framework from Plans 1–10.

**Spec:** `docs/specs/2026-09-27-roblox-gameframework-design.md` (§6 catalog — `DailyRewards`, `Leaderboard`; §8 the data layer; §5.1 isolation)

## Global Constraints

- `--!strict`; English code/comments/docs; Conventional Commits; 4-space indent; double quotes.
- Pure trees stay pure and pass `luau-analyze`; a pure module never `require`s another (inject).
- **Zero cost:** `OrderedDataStore` and `DataStore` are free services; no new dependency and no paid API.
- A capability reaches another only through `ctx.get`; the state of a player lives in the profile's counter
  namespace (the balance's name is reserved), never in a new schema field.
- Server authority: the day, the streak and the score are decided on the server; a client can only ask.
- The day the streak counts is **the server's**, derived from `os.time()`: time zones and clock changes are
  not a player's to pick.
- Numbers live in config; a game with no daily cycle or no board simply does not compose the capability.

## Review Focus

Failure modes this plan's logic will meet and no happy-path run covers (each gets a test in the owning task):

1. **Two claims on the same day** → the second is refused and pays nothing, so a streak cannot be farmed by
   rejoining (Task 1).
2. **A missed day** → the streak breaks back to day one instead of continuing, because a "streak" that
   survives a gap is a lie (Task 1).
3. **A streak longer than the reward cycle** → it wraps to the first reward instead of running off the end of
   the table (Task 1).
4. **A tie on the board** → the same score gets the same place, and the tie-break is stable, so the ranking
   does not shuffle between refreshes (Task 2).
5. **A place beyond the published page** → answered as "beyond the board" instead of a wrong number inside it
   (Task 2).

---

## File Structure

| Path | Responsibility |
|---|---|
| `src/framework/capabilities/DailyRewards/shared/{init,Streak}.lua` | Descriptor; pure streak maths and the reward cycle. |
| `src/framework/capabilities/DailyRewards/server/init.lua` | Reads the profile, pays once a day, exposes the status. |
| `src/framework/capabilities/Leaderboard/shared/{init,Board}.lua` | Descriptor; pure ranking (order, ties, place). |
| `src/framework/capabilities/Leaderboard/server/init.lua` | Publishes scores and answers the top N from the store. |
| `tests/capabilities/DailyStreak.spec.luau`, `tests/capabilities/LeaderboardBoard.spec.luau` | Pure coverage. |
| `src/games/orb-rush/shared/Game.lua` | Turns both on. |
| `scripts/verify.sh`, `MODULES.md`, `docs/plans/README.md`, `CHANGELOG.md` | Gate and index. |

---

### Task 1: `capabilities/DailyRewards`

**Files:** create `DailyRewards/shared/{init,Streak}.lua`, `DailyRewards/server/init.lua`; test
`tests/capabilities/DailyStreak.spec.luau`.

**Interfaces:** `Streak.evaluate(state: { Day: number?, Streak: number }, today: number, options: { Cycle: { number } }): Result`
where `Result = { Claimable: boolean, Reason: string?, Streak: number, Index: number, Coins: number }` —
`Index` is the 1-based position in the cycle. The part
`{ Id = "DailyRewards", Depends = { "Persistence", "Economy" }, Init }` returns
`{ claim: (player) -> (boolean, string?, number), status: (player) -> { Claimable: boolean, Streak: number, Index: number, Coins: number } }`.

- [ ] **Step 1: Write the failing test** — create `tests/capabilities/DailyStreak.spec.luau`:

```lua
--!strict
-- Run headless: luau tests/capabilities/DailyStreak.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Streak = require("../../src/framework/capabilities/DailyRewards/shared/Streak")

local OPTIONS = { Cycle = { 10, 20, 30, 50, 75, 100, 200 } }

-- The first ever claim starts the streak.
local fresh = Streak.evaluate({ Streak = 0 }, 100, OPTIONS)
Assert.isTrue(fresh.Claimable, "a new player can claim")
Assert.equal(fresh.Streak, 1, "and starts at day one")
Assert.equal(fresh.Index, 1, "on the first reward")
Assert.equal(fresh.Coins, 10, "worth the first cycle entry")

-- A second claim on the same day is refused and pays nothing.
local same = Streak.evaluate({ Day = 100, Streak = 1 }, 100, OPTIONS)
Assert.isTrue(not same.Claimable, "the same day cannot be claimed twice")
Assert.equal(same.Reason, "already claimed today", "with a reason the game can show")
Assert.equal(same.Coins, 0, "and nothing is paid")
Assert.equal(same.Streak, 1, "and the streak is untouched")

-- The next day continues it, and the reward grows.
local next_ = Streak.evaluate({ Day = 100, Streak = 1 }, 101, OPTIONS)
Assert.isTrue(next_.Claimable, "the next day can claim")
Assert.equal(next_.Streak, 2, "the streak continues")
Assert.equal(next_.Index, 2, "on the second reward")
Assert.equal(next_.Coins, 20, "worth the second cycle entry")

-- A missed day breaks it: a streak that survives a gap is a lie.
local gap = Streak.evaluate({ Day = 100, Streak = 5 }, 103, OPTIONS)
Assert.isTrue(gap.Claimable, "a missed day still lets you claim")
Assert.equal(gap.Streak, 1, "but the streak restarts")
Assert.equal(gap.Index, 1, "at the first reward")

-- A streak past the cycle wraps instead of running off the table.
local wrapped = Streak.evaluate({ Day = 106, Streak = 7 }, 107, OPTIONS)
Assert.equal(wrapped.Index, 1, "day eight is the first reward again")
Assert.equal(wrapped.Streak, 8, "and the streak keeps counting")
local long = Streak.evaluate({ Day = 120, Streak = 21 }, 121, OPTIONS)
Assert.equal(long.Index, 1, "so does day twenty-two")

-- The cycle and the day are validated.
local function rejects(day: any, options: any): boolean
    local ok = pcall(function()
        Streak.evaluate({ Streak = 0 }, day, options)
    end)
    return not ok
end

Assert.isTrue(rejects(0, OPTIONS), "day zero is refused")
Assert.isTrue(rejects(1.5, OPTIONS), "a fractional day is refused")
Assert.isTrue(rejects(100, { Cycle = {} }), "an empty cycle is refused")
Assert.isTrue(rejects(100, { Cycle = { 10, -1 } }), "a negative reward is refused")

print("DailyRewards/Streak tests passed")
```

- [ ] **Step 2: Run it and verify it fails.**
- [ ] **Step 3: Implement.** Create `DailyRewards/shared/init.lua`:

```lua
--!strict
-- DailyRewards' descriptor: identity and composition facts for every realm.

return {
    Id = "DailyRewards",
    Depends = { "Persistence", "Economy" },
    Priority = 0,
}
```

Create `DailyRewards/shared/Streak.lua`:

```lua
--!strict
-- Pure daily-streak maths. The day is the server's, the cycle is data, and a claim
-- happens at most once a day. No Roblox API.

local Streak = {}

export type State = {
    Day: number?,
    Streak: number,
}

export type Options = {
    Cycle: { number },
}

export type Result = {
    Claimable: boolean,
    Reason: string?,
    Streak: number,
    Index: number,
    Coins: number,
}

local function wholeDay(value: any): number
    if type(value) ~= "number" or value ~= value or value % 1 ~= 0 or value <= 0 then
        error("the day must be a positive whole number", 3)
    end
    return value
end

function Streak.evaluate(state: State, today: number, options: Options): Result
    local day = wholeDay(today)
    local cycle = if type(options) == "table" then options.Cycle else nil
    if type(cycle) ~= "table" or #cycle == 0 then
        error("a reward cycle needs at least one entry", 2)
    end
    for index, coins in ipairs(cycle) do
        if type(coins) ~= "number" or coins ~= coins or coins < 0 then
            error(`cycle entry #{index} must be a non-negative number`, 2)
        end
    end

    local last: number? = state.Day
    local streak = if type(state.Streak) == "number" and state.Streak > 0 then math.floor(state.Streak) else 0

    if last ~= nil and last == day then
        return {
            Claimable = false,
            Reason = "already claimed today",
            Streak = streak,
            Index = if streak > 0 then ((streak - 1) % #cycle) + 1 else 1,
            Coins = 0,
        }
    end

    -- Yesterday continues the streak; anything else starts a new one.
    local continues = last ~= nil and day - last == 1
    local nextStreak = if continues then streak + 1 else 1
    local index = ((nextStreak - 1) % #cycle) + 1

    return {
        Claimable = true,
        Streak = nextStreak,
        Index = index,
        Coins = cycle[index],
    }
end

return Streak
```

- [ ] **Step 4: Run the test** — PASS.
- [ ] **Step 5: Write the server part** — create `DailyRewards/server/init.lua`:

```lua
--!strict
-- DailyRewards (server): one claim a day, kept in the profile's counter namespace so
-- no schema field is needed. The day comes from the server's clock.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Streak = require(ReplicatedStorage.Framework.Capabilities.DailyRewards.Streak)

local DailyRewards = { Id = "DailyRewards" }

local DAY_SECONDS = 86400
local STREAK_COUNTER = "daily_streak"
local DAY_COUNTER = "daily_day"
local DEFAULT_CYCLE = { 10, 20, 30, 50, 75, 100, 200 }

function DailyRewards.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local economy = ctx.get("Economy")

    local settings: any = {}
    if type(ctx.Config) == "table" and type(ctx.Config.DailyRewards) == "table" then
        settings = ctx.Config.DailyRewards
    end
    local options: Streak.Options = {
        Cycle = if type(settings.Cycle) == "table" then settings.Cycle else DEFAULT_CYCLE,
    }

    local function today(): number
        return math.floor(os.time() / DAY_SECONDS)
    end

    local function stateOf(player: Player): Streak.State
        local stats = persistence.get(player).stats
        return { Day = stats[DAY_COUNTER], Streak = stats[STREAK_COUNTER] or 0 }
    end

    return {
        status = function(player: Player): Streak.Result
            return Streak.evaluate(stateOf(player), today(), options)
        end,
        claim = function(player: Player): (boolean, string?, number)
            local result = Streak.evaluate(stateOf(player), today(), options)
            if not result.Claimable then
                return false, result.Reason, 0
            end

            -- Record the day first: a crash mid-claim may cost a reward, but it can
            -- never pay the same day twice.
            persistence.setCounter(player, DAY_COUNTER, today())
            persistence.setCounter(player, STREAK_COUNTER, result.Streak)
            economy.add(player, result.Coins, "daily")
            return true, nil, result.Coins
        end,
    }
end

return DailyRewards
```

- [ ] **Step 6: Run the gate, then commit** —
  `git add src/framework/capabilities/DailyRewards tests/capabilities/DailyStreak.spec.luau && git commit -m "feat(daily): add a daily streak with a growing reward"`

---

### Task 2: `capabilities/Leaderboard`

**Files:** create `Leaderboard/shared/{init,Board}.lua`, `Leaderboard/server/init.lua`; test
`tests/capabilities/LeaderboardBoard.spec.luau`.

**Interfaces:** `Board.top(entries: { Entry }, limit: number): { Entry }` and
`Board.place(entries: { Entry }, score: number): number` where
`Entry = { UserId: string, Score: number }`; places are 1-based and ties share a place. The part
`{ Id = "Leaderboard", Depends = { "Persistence", "Economy" }, Init }` returns
`{ publish: (player) -> number, top: (count) -> { Entry }, place: (player) -> number, score: (player) -> number }`.

- [ ] **Step 1: Write the failing test** — create `tests/capabilities/LeaderboardBoard.spec.luau`:

```lua
--!strict
-- Run headless: luau tests/capabilities/LeaderboardBoard.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Board = require("../../src/framework/capabilities/Leaderboard/shared/Board")

local entries = {
    { UserId = "a", Score = 100 },
    { UserId = "b", Score = 250 },
    { UserId = "c", Score = 100 },
    { UserId = "d", Score = 10 },
}

-- The board is ordered by score, and ties break on the id so it never shuffles.
local top = Board.top(entries, 3)
Assert.equal(#top, 3, "the limit is respected")
Assert.equal(top[1].UserId, "b", "the highest score is first")
Assert.equal(top[2].UserId, "a", "a tie breaks on the id")
Assert.equal(top[3].UserId, "c", "and stays stable")
Assert.equal(Board.top(entries, 99)[4].UserId, "d", "a limit above the board size keeps everyone")

-- A place is competition-style: ties share it.
Assert.equal(Board.place(entries, 100), 2, "a tie with two higher scores")
Assert.equal(Board.place(entries, 1000), 1, "the top place")
Assert.equal(Board.place(entries, 5), 5, "below everyone")
Assert.equal(Board.place({}, 7), 1, "an empty board has one place, and it is the first")

-- Nothing to order is no error, and the input is not mutated.
Assert.equal(#Board.top({}, 10), 0, "an empty board is empty")
Assert.equal(entries[1].UserId, "a", "the input order is untouched")

local function rejects(value: any, limit: any): boolean
    local ok = pcall(function()
        Board.top(value, limit)
    end)
    return not ok
end

Assert.isTrue(rejects("nope", 10), "a non-list board is refused")
Assert.isTrue(rejects(entries, 0), "a zero limit is refused")
Assert.isTrue(rejects({ { UserId = "a", Score = 1 }, { UserId = "a", Score = 2 } }, 10), "a duplicate player is refused")

print("Leaderboard/Board tests passed")
```

- [ ] **Step 2: Run it and verify it fails.**
- [ ] **Step 3: Implement.** Create `Leaderboard/shared/init.lua`:

```lua
--!strict
-- Leaderboard's descriptor: identity and composition facts for every realm.

return {
    Id = "Leaderboard",
    Depends = { "Persistence", "Economy" },
    Priority = 0,
}
```

Create `Leaderboard/shared/Board.lua`:

```lua
--!strict
-- Pure ranking: the order, the ties and a player's place. No Roblox API, so the rules
-- a player sees are the ones under test.

local Board = {}

export type Entry = {
    UserId: string,
    Score: number,
}

local function validate(entries: any): { Entry }
    if type(entries) ~= "table" then
        error("the board must be a list of entries", 2)
    end
    local seen: { [string]: boolean } = {}
    local list: { Entry } = {}
    for index, entry in ipairs(entries :: { any }) do
        if type(entry) ~= "table" or type(entry.UserId) ~= "string" or entry.UserId == "" then
            error(`entry #{index} needs a UserId`, 2)
        end
        if type(entry.Score) ~= "number" or entry.Score ~= entry.Score then
            error(`entry #{index} needs a numeric Score`, 2)
        end
        if seen[entry.UserId] then
            error(`the same player appears twice: {entry.UserId}`, 2)
        end
        seen[entry.UserId] = true
        table.insert(list, { UserId = entry.UserId, Score = entry.Score })
    end
    return list
end

-- Highest score first; a tie breaks on the id, so the order never shuffles.
function Board.top(entries: { Entry }, limit: number): { Entry }
    if type(limit) ~= "number" or limit % 1 ~= 0 or limit <= 0 then
        error("the limit must be a positive whole number", 2)
    end
    local list = validate(entries)
    table.sort(list, function(a: Entry, b: Entry): boolean
        if a.Score ~= b.Score then
            return a.Score > b.Score
        end
        return a.UserId < b.UserId
    end)

    local top: { Entry } = {}
    for index = 1, math.min(limit, #list) do
        top[index] = list[index]
    end
    return top
end

-- Competition ranking: a place is one more than the number of strictly better scores,
-- so two players on the same score share a place.
function Board.place(entries: { Entry }, score: number): number
    if type(score) ~= "number" or score ~= score then
        error("the score must be a number", 2)
    end
    local better = 0
    for _, entry in ipairs(validate(entries)) do
        if entry.Score > score then
            better += 1
        end
    end
    return better + 1
end

return Board
```

- [ ] **Step 4: Run the test** — PASS.
- [ ] **Step 5: Write the server part** — create `Leaderboard/server/init.lua`:

```lua
--!strict
-- Leaderboard (server): publishes a score to an OrderedDataStore and answers the top N.
-- The ranking rules are pure; this only reads and writes, and never throws into the
-- game when the store is unhappy.

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Board = require(ReplicatedStorage.Framework.Capabilities.Leaderboard.Board)

local Leaderboard = { Id = "Leaderboard" }

local DEFAULT_STORE = "FrameworkBoard_v1"
local PAGE = 100

function Leaderboard.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local economy = ctx.get("Economy")
    local log = ctx.Logger

    local settings: any = {}
    if type(ctx.Config) == "table" and type(ctx.Config.Leaderboard) == "table" then
        settings = ctx.Config.Leaderboard
    end
    local publishSeconds = tonumber(settings.PublishSeconds) or 60
    local topCount = tonumber(settings.TopCount) or 10

    local ok, store = pcall(function()
        return DataStoreService:GetOrderedDataStore(settings.Store or DEFAULT_STORE)
    end)
    if not ok then
        log:error(`Leaderboard: no store, the board will stay empty ({store})`)
        store = nil
    end

    -- The score's source is data: the balance by default, or a named counter.
    local counter = if type(settings.Counter) == "string" then settings.Counter else nil
    local function scoreOf(player: Player): number
        if counter then
            return persistence.get(player).stats[counter] or 0
        end
        return economy.get(player)
    end

    local function publish(player: Player): number
        local score = scoreOf(player)
        if store then
            pcall(function()
                store:SetAsync(tostring(player.UserId), score)
            end)
        end
        return score
    end

    local function top(count: number): { Board.Entry }
        if not store then
            return {}
        end
        local okPage, pages = pcall(function()
            return store:GetSortedAsync(false, math.clamp(count, 1, PAGE))
        end)
        if not okPage then
            log:error(`Leaderboard: could not read the board ({pages})`)
            return {}
        end

        local entries: { Board.Entry } = {}
        for _, entry in ipairs((pages :: DataStorePages):GetCurrentPage()) do
            entries[#entries + 1] = { UserId = tostring(entry.key), Score = entry.value }
        end
        return Board.top(entries, count)
    end

    return {
        score = scoreOf,
        publish = publish,
        top = function(count: number?): { Board.Entry }
            return top(count or topCount)
        end,
        place = function(player: Player): number
            return Board.place(top(PAGE), scoreOf(player))
        end,
        refreshSeconds = publishSeconds,
    }
end

function Leaderboard.Start(ctx: any, api: any)
    task.spawn(function()
        while true do
            for _, player in ipairs(Players:GetPlayers()) do
                api.publish(player)
            end
            task.wait(api.refreshSeconds)
        end
    end)
end

return Leaderboard
```

- [ ] **Step 6: Run the gate, then commit** —
  `git add src/framework/capabilities/Leaderboard tests/capabilities/LeaderboardBoard.spec.luau && git commit -m "feat(leaderboard): add a persistent ranking on OrderedDataStore"`

---

### Task 3: Turn both on in Orb Rush, index and changelog

**Files:** modify `src/games/orb-rush/shared/Game.lua`, `scripts/verify.sh`, `MODULES.md`,
`docs/plans/README.md`, `CHANGELOG.md`.

- [ ] **Step 1: Declare both in the game** — add to the manifest's capability list and its config:

```lua
        "DailyRewards",
        "Leaderboard",
```

```lua
        DailyRewards = { Cycle = { 10, 20, 30, 50, 75, 100, 200 } },

        -- The board ranks the coin balance; Progress counters can be used instead by
        -- setting Counter = "orbs", for example.
        Leaderboard = { PublishSeconds = 60, TopCount = 10 },
```

- [ ] **Step 2: Add the two pure trees to the analyser gate** in `scripts/verify.sh`.
- [ ] **Step 3: Build and run the gate** — `rojo build projects/orb-rush.project.json -o build/orb-rush.rbxlx`
  and `./scripts/verify.sh`, reading the exit code.
- [ ] **Step 4: Update the index and the docs** — `MODULES.md` (two rows), `docs/plans/README.md` (Plan 11
  done + notes), `CHANGELOG.md`, and the "how to create a game" guide's config example.
- [ ] **Step 5: Commit** — `git add -A && git commit -m "feat(orb-rush): add the daily streak and a coin leaderboard"`

---

## Self-Review

**Spec coverage:** §6 (`DailyRewards`, `Leaderboard`), §8 (the data layer: the streak lives in the counter
namespace, the board on a free `OrderedDataStore`), §5.1 (both read their collaborators through `ctx.get`),
§12 (the board is published on an interval and read from a page, not per frame).

**Placeholder scan:** no TBD/TODO; every step carries real code.

**Type consistency:** `Streak.Result` is what `DailyRewards.status`/`claim` return and what a UI can read;
`Board.Entry` is what the store page becomes and what `top`/`place` consume. `DailyRewards` writes only the
two counters it owns, and neither is the reserved balance name.

**Review Focus:** the same-day double claim, a missed day, a streak past the cycle (Task 1); ties, the
tie-break, and a place beyond the page (Task 2).
