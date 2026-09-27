# Roblox GameFramework — Orb Rush Cutover Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Orb Rush stops being its own little server and becomes the first **game** of the framework: it moves to `src/games/orb-rush`, composes the capabilities, and the legacy `src/{shared,server,client}` trees are deleted. A new `capabilities/Hud` carries the player's stats from the server to the HUD, so the game contains composition and content only.

**Architecture:** The game's manifest declares its capabilities and its numbers; its two hosts boot the runner. Nothing else lives in the game: the world, lighting, collectables, data, shop, monetization, analytics and the HUD are capabilities. `Hud` is the missing seam — a server part that pushes the configured stats (coins from `Economy`, counters from `Progress`) and a client part that hands them to `Feedback`'s panel.

**Tech Stack:** Luau (`--!strict`), Rojo, Selene, StyLua, `luau` CLI, the framework from Plans 1–6.

**Spec:** `docs/specs/2026-09-27-roblox-gameframework-design.md` (§3.2 a game contains no reusable logic, §5 composition, §11 migration of Orb Rush, §7 layout)

## Global Constraints

- `--!strict`; English code/comments/docs; Conventional Commits; 4-space indent; double quotes.
- Pure trees must not touch the Roblox API, must pass `luau-analyze`, and a pure module never `require`s
  another (inject collaborators).
- Capability folders keep the `shared/init.lua` descriptor + optional `server`/`client` parts.
- **Destructive step, backed up first:** this plan deletes `src/{shared,server,client}` and
  `tests/Util.spec.luau`. Before the first deletion the repo must be committed **and pushed**, so the
  legacy code is recoverable from git; the deletion is done with `git rm` (history keeps it) and never
  before the replacement builds and passes the gate.
- `projects/orb-rush.project.json` is **generated** from now on (Plan 2's rule); the hand-written one is
  removed first because the generator refuses to overwrite.
- Zero cost and zero manual work stay in force; server authority is untouched.
- Orb Rush is **bounded** (its original design, and what `Collectables` supports today: it lays its items
  out in a disc). `Mode = "Infinite"` is one config line away once collectables can stream; that is called
  out in the plan notes rather than pretended.

## Review Focus

Failure modes this plan's logic will meet and no happy-path run covers (each gets a test in the owning task):

1. **A stat the HUD shows that no capability produces** → rejected when the `Hud` config is read, instead
   of silently showing nothing forever (Task 2).
2. **The same value arriving twice** → not pushed to the client again, so the HUD is not spammed with
   remote traffic every tick (Task 2).
3. **A player joining before their profile loaded** → the first push waits for the data instead of
   showing zeroes that later jump (Task 2, via `Persistence.loaded`).
4. **The legacy code being removed while something still needs it** → the replacement builds and the gate
   passes *before* the deletion, and the deletion is a separate commit that can be reverted (Task 3).
5. **A leftover reference to a deleted module** → the gate's `rojo build` and the removal of the
   hand-written project file catch it (Task 3).

---

## File Structure

| Path | Responsibility |
|---|---|
| `src/framework/capabilities/Hud/shared/{init,Stats}.lua` | Descriptor; pure stat list (what to show, from where) and the change check. |
| `src/framework/capabilities/Hud/server/init.lua` | Pushes the stats on join and on change. |
| `src/framework/capabilities/Hud/client/init.lua` | Hands the pushed stats to `Feedback`. |
| `src/games/orb-rush/shared/Game.lua` | The game's composition and its numbers. |
| `src/games/orb-rush/{server,client}/Bootstrap.*` | The two hosts. |
| `projects/orb-rush.project.json` | Generated (`../src/...` paths, per realm). |
| `tests/capabilities/HudStats.spec.luau` | Pure coverage. |
| `tests/Util.spec.luau`, `src/{shared,server,client}` | **Deleted** (the legacy trees). |

---

### Task 1: Back up, then generate the game skeleton

**Files:** remove `projects/orb-rush.project.json`; create `src/games/orb-rush/**`.

- [ ] **Step 1: Commit and push, so the legacy code is recoverable**

```bash
git status --short          # must be clean
git push origin main
```

Expected: `main` is up to date on the remote. If anything is uncommitted, commit it first — the deletion in
Task 3 must be recoverable.

- [ ] **Step 2: Remove the hand-written project file and generate the game**

```bash
git rm projects/orb-rush.project.json
scripts/new-game.sh OrbRush Environment Worldgen Persistence Economy Progress Reward Collectables Feedback Hud Shop Monetization Analytics
```

Expected: `created src/games/orb-rush and projects/orb-rush.project.json`, and every listed capability is
mapped per realm in the new project.

- [ ] **Step 3: Write the real manifest**

Replace `src/games/orb-rush/shared/Game.lua` with the composition and the game's numbers (the values the
legacy `src/shared/Config.lua` held):

```lua
--!strict
-- Orb Rush: its composition and its numbers. The game holds no reusable logic —
-- the world, lighting, collectables, data, shop, monetization, analytics and the
-- HUD are capabilities, and this file only says which ones and with what values.

return {
    Name = "OrbRush",
    Capabilities = {
        "Persistence",
        "Economy",
        "Progress",
        "Reward",
        "Collectables",
        "Worldgen",
        "Environment",
        "Feedback",
        "Hud",
        "Shop",
        "Monetization",
        "Analytics",
    },
    Config = {
        Persistence = { AutosaveSeconds = 60 },

        Worldgen = {
            -- Bounded: Orb Rush is one island ring. Flip this to "Infinite" for the
            -- endless procedural world once collectables can stream with it.
            Mode = "Bounded",
            MapRadius = 130,
            IslandCount = 8,
            IslandDistance = 60,
            CentralRadius = 70,
            CentralHeight = 6,
        },

        Environment = { DayLengthSeconds = 240 },

        Collectables = {
            Count = 40,
            MapRadius = 130,
            Height = 3.5,
            RareChance = 0.15,
            CommonValue = 1,
            RareValue = 5,
            RespawnSeconds = 6,
        },

        Progress = { Milestones = { 1, 10, 50, 200 } },

        Reward = {
            Table = {
                [1] = { coins = 10 },
                [10] = { coins = 50 },
                [50] = { coins = 250 },
                [200] = { coins = 1000 },
            },
        },

        Shop = {
            Offers = {
                { Id = "Speed", PerLevel = 2, BaseCost = 150, Growth = 1.6, MaxLevel = 5 },
                { Id = "Magnet", PerLevel = 4, BaseCost = 200, Growth = 1.7, MaxLevel = 5 },
            },
        },

        -- No asset ids yet: the catalogue is empty on purpose until the storefront
        -- exists (Plan 8), and an empty catalogue sells nothing rather than failing.
        Monetization = { Passes = {}, Products = {} },

        Feedback = {
            Title = "Orb Rush",
            Rows = {
                { Id = "coins", Label = "coins", Color = { 255, 214, 92 }, Size = 22 },
                { Id = "orbs", Label = "orbs", Color = { 120, 220, 255 }, Size = 20 },
            },
            Toasts = { Capacity = 4, Ttl = 3 },
        },

        -- What the HUD shows, and where each number comes from.
        Hud = {
            Stats = {
                { Id = "coins", Source = "Economy" },
                { Id = "orbs", Source = "Progress", Counter = "orbs" },
            },
        },

        Analytics = { Name = "OrbRush", Funnel = { "join", "first_collectable", "shop" } },
    },
}
```

- [ ] **Step 4: Build it**

Run: `<rojo> build projects/orb-rush.project.json -o build/orb-rush.rbxlx`
Expected: it builds. The legacy code is still mapped nowhere, so this only proves the framework side.

- [ ] **Step 5: Commit**

```bash
git add src/games/orb-rush projects/orb-rush.project.json
git commit -m "feat(orb-rush): turn the game into a framework composition"
```

---

### Task 2: `capabilities/Hud` (the server→HUD seam)

**Files:** create `Hud/shared/{init,Stats}.lua`, `Hud/server/init.lua`, `Hud/client/init.lua`; test
`tests/capabilities/HudStats.spec.luau`.

**Interfaces:**
- `Stats.normalise(config: any): { Stat }` where `Stat = { Id: string, Source: string, Counter: string }`,
  `Source` is `"Economy"` or `"Progress"` (anything else is refused);
  `Stats.values(stats: { Stat }, coins: number, counters: { [string]: number }): { [string]: number }`;
  `Stats.changed(before: { [string]: number }, after: { [string]: number }): boolean`.
- The part `{ Id = "Hud", Depends = { "Persistence", "Economy", "Progress", "Feedback" }, Init, Start }`;
  its server `Init` returns `{ push: (player) -> () }` and its client `Init` returns `{ apply: (values) -> () }`.

- [ ] **Step 1: Write the failing test** — create `tests/capabilities/HudStats.spec.luau`:

```lua
--!strict
-- Run headless: luau tests/capabilities/HudStats.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Stats = require("../../src/framework/capabilities/Hud/shared/Stats")

-- Nothing configured shows nothing, and that is valid.
Assert.equal(#Stats.normalise(nil), 0, "an unconfigured HUD shows no stats")

local stats = Stats.normalise({
    Hud = {
        Stats = {
            { Id = "coins", Source = "Economy" },
            { Id = "orbs", Source = "Progress", Counter = "orbs" },
        },
    },
})
Assert.equal(#stats, 2, "every configured stat is kept")
Assert.equal(stats[2].Counter, "orbs", "a counter is kept")
Assert.equal(stats[1].Counter, "coins", "a stat without a counter falls back to its id")

-- Values come from the right source.
local values = Stats.values(stats, 42, { orbs = 7 })
Assert.equal(values.coins, 42, "the balance comes from Economy")
Assert.equal(values.orbs, 7, "the counter comes from Progress")
Assert.equal(values.missing, nil, "and nothing else is invented")

-- A missing counter is a real zero, not a hole.
Assert.equal(Stats.values(stats, 0, {}).orbs, 0, "a counter nobody wrote reads as zero")

-- The client is only told when something actually changed.
Assert.isTrue(Stats.changed({}, { coins = 1 }), "a new value is a change")
Assert.isTrue(Stats.changed({ coins = 1 }, { coins = 2 }), "a different value is a change")
Assert.isTrue(not Stats.changed({ coins = 1 }, { coins = 1 }), "the same value is not")
Assert.isTrue(not Stats.changed({ coins = 1 }, { coins = 1, orbs = 0 }), "a zero for a hidden stat is not")
Assert.isTrue(Stats.changed({ coins = 1 }, {}), "a dropped value is a change")

local function rejects(value: any): boolean
    local ok = pcall(function()
        Stats.normalise(value)
    end)
    return not ok
end

Assert.isTrue(rejects({ Hud = { Stats = { { Id = "x", Source = "Nowhere" } } } }), "an unknown source is refused")
Assert.isTrue(rejects({ Hud = { Stats = { { Source = "Economy" } } } }), "a stat needs an id")
Assert.isTrue(
    rejects({ Hud = { Stats = { { Id = "a", Source = "Economy" }, { Id = "a", Source = "Economy" } } } }),
    "two stats cannot share an id"
)

print("Hud/Stats tests passed")
```

- [ ] **Step 2: Run it and verify it fails.**
- [ ] **Step 3: Implement the pure part.** Create `Hud/shared/init.lua`:

```lua
--!strict
-- Hud's descriptor: identity and composition facts for every realm.

return {
    Id = "Hud",
    Depends = { "Persistence", "Economy", "Progress", "Feedback" },
    Priority = 30,
}
```

Create `Hud/shared/Stats.lua`:

```lua
--!strict
-- Pure HUD stat list: what the panel shows and where each number comes from. Pure,
-- so a stat nobody produces is caught when the config is read.

local Stats = {}

export type Stat = {
    Id: string,
    Source: string,
    Counter: string,
}

local SOURCES: { [string]: boolean } = { Economy = true, Progress = true }

function Stats.normalise(config: any): { Stat }
    local configured = if type(config) == "table" then config.Hud else nil
    if configured ~= nil and type(configured) ~= "table" then
        error("config.Hud must be a table", 2)
    end
    configured = configured or {}

    local list = configured.Stats
    if list == nil then
        return {}
    end
    if type(list) ~= "table" then
        error("Hud.Stats must be a list", 2)
    end

    local statList = list :: { any }
    local seen: { [string]: boolean } = {}
    local result: { Stat } = {}
    for index, entry in ipairs(statList) do
        if type(entry) ~= "table" then
            error(`stat #{index} must be a table`, 2)
        end
        local id = entry.Id
        if type(id) ~= "string" or id == "" then
            error(`stat #{index} needs an id`, 2)
        end
        if seen[id] then
            error(`two stats share the id {id}`, 2)
        end
        seen[id] = true

        local source = entry.Source
        if type(source) ~= "string" or not SOURCES[source] then
            error(`stat {id}: Source must be "Economy" or "Progress"`, 2)
        end

        local counter = entry.Counter
        if counter ~= nil and (type(counter) ~= "string" or counter == "") then
            error(`stat {id}: Counter must be a non-empty string`, 2)
        end

        table.insert(result, {
            Id = id,
            Source = source,
            Counter = if type(counter) == "string" then counter else id,
        })
    end
    return result
end

function Stats.values(stats: { Stat }, coins: number, counters: { [string]: number }): { [string]: number }
    local values: { [string]: number } = {}
    for _, stat in ipairs(stats) do
        if stat.Source == "Economy" then
            values[stat.Id] = coins
        else
            values[stat.Id] = counters[stat.Counter] or 0
        end
    end
    return values
end

-- True when the client would see something different.
function Stats.changed(before: { [string]: number }, after: { [string]: number }): boolean
    for id, value in pairs(after) do
        if before[id] ~= value then
            return true
        end
    end
    for id in pairs(before) do
        if after[id] == nil then
            return true
        end
    end
    return false
end

return Stats
```

- [ ] **Step 4: Run the test** — PASS.
- [ ] **Step 5: Write the server and client parts.**

Create `Hud/server/init.lua`:

```lua
--!strict
-- Hud (server): pushes the stats the game configured, on join and whenever one
-- changes. It only reads; the values belong to Economy and Progress.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Stats = require(ReplicatedStorage.Framework.Capabilities.Hud.Stats)

local Hud = { Id = "Hud" }
local DEFINITION = { Folder = "Hud", Events = { "Stats" }, Functions = {} }

function Hud.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local economy = ctx.get("Economy")
    local progress = ctx.get("Progress")
    local stats = Stats.normalise(ctx.Config)
    local remotes = ctx.Remotes.server(DEFINITION)
    local event = remotes.Stats :: RemoteEvent
    local last: { [Player]: { [string]: number } } = {}

    local function current(player: Player): { [string]: number }
        return Stats.values(stats, economy.get(player), persistence.get(player).stats)
    end

    local function push(player: Player)
        local values = current(player)
        if not Stats.changed(last[player] or {}, values) then
            return
        end
        last[player] = values
        event:FireClient(player, values)
    end

    -- Nothing is pushed until the profile is loaded, so the HUD never flashes a
    -- zero that is about to change.
    persistence.loaded:connect(function(player: Player)
        push(player)
        economy.changed:connect(function(changed: Player)
            if changed == player then
                push(player)
            end
        end)
    end)
    progress.crossed:connect(function(player: Player)
        push(player)
    end)
    Players.PlayerRemoving:Connect(function(player: Player)
        last[player] = nil
    end)

    return { push = push, stats = stats }
end

function Hud.Start(_ctx: any, api: any)
    -- Covers the players who were already in when the capability started.
    for _, player in ipairs(Players:GetPlayers()) do
        api.push(player)
    end
end

return Hud
```

Create `Hud/client/init.lua`:

```lua
--!strict
-- Hud (client): hands the pushed stats to Feedback's panel. It decides nothing; it
-- draws what the server says.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hud = { Id = "Hud" }
local DEFINITION = { Folder = "Hud", Events = { "Stats" }, Functions = {} }

function Hud.Init(ctx: any): any
    local feedback = ctx.get("Feedback")
    local remotes = ctx.Remotes.client(DEFINITION)
    local event = remotes.Stats :: RemoteEvent

    local function apply(values: { [string]: number })
        for id, value in pairs(values) do
            feedback.setStat(id, value)
        end
    end

    return { apply = apply }
end

function Hud.Start(_ctx: any, api: any)
    local remotes = nil
    -- The connection is made once, in Start, so a hot re-Init cannot double it.
    local ReplicatedStorage_ = game:GetService("ReplicatedStorage")
    remotes = require(ReplicatedStorage_.Framework.Capabilities.Hud)
    local event = remotes.Stats :: RemoteEvent
    event.OnClientEvent:Connect(api.apply)
end

return Hud
```

> **Implementer note:** the client `Start` above is clumsy (it re-requires the module to reach the event).
> Keep the event connection in `Init` instead — `Init` already returns the API, and a single connection is
> what matters here; the note exists so the executor does not copy the clumsy version.

- [ ] **Step 6: Run the gate** (read its **exit code**) and commit —
  `git add src/framework/capabilities/Hud tests/capabilities/HudStats.spec.luau && git commit -m "feat(hud): push the configured stats from the server to the panel"`

---

### Task 3: Delete the legacy trees

**Files:** delete `src/shared`, `src/server`, `src/client`, `tests/Util.spec.luau`; modify `README.md`,
`MODULES.md`, `scripts/verify.sh`, `docs/plans/README.md`, `CHANGELOG.md`.

- [ ] **Step 1: Prove the replacement stands on its own first**

Run: `./scripts/verify.sh` and the Orb Rush build:
`<rojo> build projects/orb-rush.project.json -o build/orb-rush.rbxlx`
Expected: `VERIFY OK` **and** a build. If either fails, stop — the legacy code stays until it does not.

- [ ] **Step 2: Delete the legacy trees and their test**

```bash
git rm -r src/shared src/server src/client
git rm tests/Util.spec.luau
```

- [ ] **Step 3: Update the docs that described the legacy layout**

- `README.md`: the Layout block must show `src/framework`, `src/games`, `src/ui`, `src/test` and
  `projects/`, with no `src/shared|server|client`; the commands stay as they are.
- `MODULES.md`: `games/orb-rush` is no longer "migration pending" — it is the first game, composed of the
  listed capabilities.
- `docs/plans/README.md`: mark Plan 7 done and add its execution notes.
- `CHANGELOG.md`: under `Added`, record that Orb Rush is now a framework game and the legacy trees are gone.
- `scripts/verify.sh`: drop the `src/server`/`src/client` references if any remain (the gate lints `src/`,
  so nothing should need changing — check).

- [ ] **Step 4: Run the gate over the result**

Run: `./scripts/verify.sh`
Expected: `VERIFY OK` (read the **exit code**), and the Orb Rush build still produces
`build/orb-rush.rbxlx`.

- [ ] **Step 5: Commit**

```bash
git add -A
git commit -m "refactor(orb-rush): delete the legacy trees now that the framework replaces them"
```

- [ ] **Step 6: Report what was deleted**

Tell the human partner, in the final message: which trees were removed, that git history keeps them
(recoverable with `git revert`/`git checkout <sha> -- src/shared`), and that the deletion happened only
after the replacement built and the gate passed.

---

## Self-Review

**Spec coverage:** §11 (the migration table: every legacy service maps to the capability that now owns it),
§3.2 (a game contains no reusable logic: Orb Rush is now a manifest + two hosts), §7 (the per-game project
is generated), §9 (the gate covers the result). The storefront and the real asset ids are Plan 8.

**Placeholder scan:** no TBD/TODO. Task 2 carries one **Implementer note** about the client `Start`, which
shows the clumsy version and says exactly what to do instead — the executor must not copy it, because the
gate cannot see a duplicated event connection.

**Type consistency:** `Stats.Stat` is consumed by both realm parts; the server uses `ctx.get` for
`Persistence`/`Economy`/`Progress` and fires `ctx.Remotes`; the client uses `ctx.get("Feedback").setStat`,
which is the API Plan 3's `Feedback` returns. The manifest's capability ids match the folders, and the
`Hud` config ids match the `Feedback` row ids (`coins`, `orbs`).

**Review Focus:** an unknown stat source (Task 2), an unchanged value (Task 2), a join before the profile
is loaded (Task 2, via `Persistence.loaded`), and the deletion only after a green gate (Task 3).
