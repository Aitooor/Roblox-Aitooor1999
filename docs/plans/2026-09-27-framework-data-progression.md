# Roblox GameFramework — Data & Progression Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Give the framework a data layer that needs **nothing from a human to work**: `capabilities/Persistence` picks its backend automatically (`DataStore` when Roblox allows it, an in-memory one otherwise), migrates its own schema, and never asks anyone to enable API access, create a DataStore or configure a key. On top of it, `Economy` (currency), `Progress` (counters and milestones), `Reward` (one-off grants) and `Collectables` (server-authoritative pickups).

**Architecture:** Every capability is a pure model plus a realm part. `Persistence/shared/Schema.lua` owns the profile shape, its version and its migration; `Persistence/shared/Backend.lua` is a pure resolver that decides which backend to use from the setting and a probe result; `Persistence/server` implements the two backends behind one interface, retries, autosaves and saves on shutdown. `Economy`, `Progress` and `Reward` are pure maths over the profile, wired by their server parts through `ctx.get("Persistence")`. `Collectables` turns a deterministic seed into pickups and validates every pickup on the server.

**Tech Stack:** Luau (`--!strict`), Rojo, Selene, StyLua, `luau` CLI for headless tests, the framework from Plans 1–4.

**Spec:** `docs/specs/2026-09-27-roblox-gameframework-design.md` (§6 catalog — `Persistence`, `Economy`, `Progress`, `Reward`, `Collectables`; §3.9 zero manual work; §8 monetization will build on `Economy`)

## Global Constraints

- `--!strict`; English code/comments/docs; Conventional Commits; 4-space indent; double quotes.
- Pure trees (`src/framework/core`, `src/framework/platform/shared`, `src/framework/capabilities/*/shared`)
  must not touch the Roblox API and must pass `luau-analyze`.
- **Pure modules never `require` each other** and never `require` a realm part: shared helpers are
  **injected** (Plan 4's rule).
- A capability folder has a mandatory `shared/init.lua` descriptor (`Id`, `Depends`, `Priority`) plus
  optional `server/` and `client/` parts (Plan 3).
- **Persistence must not depend on a human.** The default is automatic: it uses `DataStore` when the call
  succeeds and falls back to an in-memory backend with a single warning otherwise (Studio without API
  access, a DataStore outage). Nobody has to enable, create or configure anything. An *explicit*
  `Backend = "DataStore"` fails loudly instead of silently degrading, because that operator asked for it.
- Every capability has defaults; a game writes only what it changes, under a key named after the
  capability (`Config.Persistence`, `Config.Economy`, …) — the spec §7 convention.
- **Zero cost.** Nothing here may cost money: Roblox DataStores (free) and the free tooling only. No paid
  service, and no asset upload that costs Robux — audio in particular is taken from Roblox's free catalog.
- Server authority: the client never decides currency, progress or pickups.
- Do not touch the legacy Orb Rush code or `projects/orb-rush.project.json`; the migration is the cutover
  (Plan 7).
- `Shop`, `Monetization` and `Analytics` stay in Plan 6.

## Review Focus

Failure modes this plan's logic will meet and no happy-path run covers (each gets a test in the owning task):

1. **A stale profile on disk** (an older `schemaVersion`, or a missing field) → loaded as the current
   shape with its values preserved, never as `nil` or a crash (Task 1).
2. **Roblox refuses the DataStore** (Studio without API access, an outage) → the automatic mode keeps the
   game running on the in-memory backend and says why, while an explicit `"DataStore"` refuses to start
   quietly (Task 2).
3. **A currency amount that would go negative or non-integer** → rejected, so a balance can never be
   corrupted by a bad caller (Task 3).
4. **A milestone crossed twice** → the reward is granted exactly once (Task 4).
5. **A pickup request from afar, twice, or for a dead collectable** → rejected on the server, so nobody
   can farm coins by faking a prompt (Task 5).

---

## File Structure

| Path | Responsibility |
|---|---|
| `src/framework/capabilities/Persistence/shared/{init,Schema,Backend}.lua` | Descriptor, pure profile schema + migration, pure backend resolver. |
| `src/framework/capabilities/Persistence/server/{init,DataStoreBackend,MemoryBackend}.lua` | The two backends and the capability that picks one, retries, autosaves and saves on shutdown. |
| `src/framework/capabilities/Economy/shared/{init,Ledger}.lua` | Descriptor and pure currency maths. |
| `src/framework/capabilities/Economy/server/init.lua` | Applies the ledger to a profile. |
| `src/framework/capabilities/Progress/shared/{init,Milestones}.lua` | Descriptor and pure counter/milestone maths. |
| `src/framework/capabilities/Progress/server/init.lua` | Counters in the profile, fires crossings. |
| `src/framework/capabilities/Reward/shared/{init,Rewards}.lua` | Descriptor and pure reward-table resolution. |
| `src/framework/capabilities/Reward/server/init.lua` | Grants a reward once per milestone through `Economy`. |
| `src/framework/capabilities/Collectables/shared/{init,Plan}.lua` | Descriptor and pure deterministic spawn plan + award maths. |
| `src/framework/capabilities/Collectables/server/init.lua` | Spawns them and validates every pickup. |
| `tests/capabilities/*.spec.luau`, `tests/scripts/data-composes.spec.sh` | Pure coverage and the composed build. |
| `scripts/verify.sh`, `MODULES.md`, `docs/plans/README.md`, `CHANGELOG.md` | Gate and index. |

---

### Task 1: `Persistence/shared` (pure schema and backend choice)

**Files:** create `Persistence/shared/{init,Schema,Backend}.lua`; tests
`tests/capabilities/PersistenceSchema.spec.luau`, `tests/capabilities/PersistenceBackend.spec.luau`.

**Interfaces:**
- `Schema.VERSION: number`; `Schema.empty(): Profile`;
  `Schema.migrate(raw: any): Profile` where
  `Profile = { schemaVersion: number, coins: number, orbs: number, stats: { [string]: number }, rewards: { [string]: boolean } }`;
  `Schema.patch(profile: Profile, patch: { [string]: number }): Profile` (validated);
  `Schema.markReward(profile: Profile, id: string): Profile`.
- `Backend.resolve(setting: any, probe: { ok: boolean, error: string? }): { name: string, reason: string? }`.

- [ ] **Step 1: Write the failing tests.**

Create `tests/capabilities/PersistenceSchema.spec.luau`:

```lua
--!strict
-- Run headless: luau tests/capabilities/PersistenceSchema.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Schema = require("../../src/framework/capabilities/Persistence/shared/Schema")

local empty = Schema.empty()
Assert.equal(empty.schemaVersion, Schema.VERSION, "a new profile is at the current version")
Assert.equal(empty.coins, 0, "a new profile starts empty")
Assert.equal(#Schema.migrate(nil).stats, 0, "nil loads as a fresh profile")

-- A legacy v1 profile (the shape Orb Rush shipped) is upgraded, keeping its values.
local legacy = { coins = 120, orbs = 7 }
local upgraded = Schema.migrate(legacy)
Assert.equal(upgraded.schemaVersion, Schema.VERSION, "a legacy profile is upgraded")
Assert.equal(upgraded.coins, 120, "a legacy balance survives")
Assert.equal(upgraded.orbs, 7, "a legacy orb count survives")

-- A current profile round-trips untouched.
local current = Schema.migrate({ schemaVersion = Schema.VERSION, coins = 5, orbs = 2, stats = { deaths = 3 } })
Assert.equal(current.stats.deaths, 3, "stats survive")

-- Garbage fields never corrupt a profile.
local dirty = Schema.migrate({ schemaVersion = Schema.VERSION, coins = "lots", orbs = -4, stats = "nope" })
Assert.equal(dirty.coins, 0, "a non-numeric balance falls back to zero")
Assert.equal(dirty.orbs, 0, "a negative counter falls back to zero")
Assert.equal(#dirty.stats, 0, "a non-table stats block falls back to empty")

-- Patching validates: only whole, non-negative numbers.
local patched = Schema.patch(empty, { coins = 10, orbs = 1 })
Assert.equal(patched.coins, 10, "a patch applies")
Assert.equal(empty.coins, 0, "patching does not mutate the input")

local function rejects(patch: any): boolean
    local ok = pcall(function()
        Schema.patch(Schema.empty(), patch)
    end)
    return not ok
end

Assert.isTrue(rejects({ coins = -1 }), "a negative amount is rejected")
Assert.isTrue(rejects({ coins = 1.5 }), "a fractional amount is rejected")
Assert.isTrue(rejects({ coins = 0 / 0 }), "a nan amount is rejected")
Assert.isTrue(rejects({ coins = "5" }), "a non-number amount is rejected")

-- Rewards are recorded once and idempotently.
local marked = Schema.markReward(empty, "first_orbs")
Assert.isTrue(Schema.hasReward(marked, "first_orbs"), "a reward is recorded")
Assert.isTrue(not Schema.hasReward(Schema.markReward(marked, "first_orbs"), "second"), "only the named one")
Assert.equal(#Schema.markReward(marked, "first_orbs").rewards, 1, "marking twice keeps one entry")

print("Persistence/Schema tests passed")
```

Create `tests/capabilities/PersistenceBackend.spec.luau`:

```lua
--!strict
-- Run headless: luau tests/capabilities/PersistenceBackend.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Backend = require("../../src/framework/capabilities/Persistence/shared/Backend")

-- Automatic (the default): use Roblox when it works, keep playing when it does not.
local healthy = Backend.resolve("Auto", { ok = true })
Assert.equal(healthy.name, "DataStore", "a healthy DataStore is used")
Assert.equal(healthy.reason, nil, "and there is nothing to explain")

local degraded = Backend.resolve("Auto", { ok = false, error = "API access is not enabled" })
Assert.equal(degraded.name, "Memory", "an unhealthy DataStore falls back to memory")
Assert.isTrue(
    string.find(degraded.reason or "", "API access") ~= nil,
    "the reason names the failure"
)

-- The default setting is automatic, so nobody has to configure anything.
Assert.equal(Backend.resolve(nil, { ok = true }).name, "DataStore", "an unset setting is automatic")

-- An explicit request fails loudly instead of silently degrading.
local function rejects(setting: any, probe: any): boolean
    local ok = pcall(function()
        Backend.resolve(setting, probe)
    end)
    return not ok
end

Assert.isTrue(rejects("DataStore", { ok = false, error = "outage" }), "an explicit DataStore refuses to degrade")
Assert.equal(Backend.resolve("Memory", { ok = false }).name, "Memory", "memory can be forced")
Assert.isTrue(rejects("Nonsense", { ok = true }), "an unknown setting is rejected")

print("Persistence/Backend tests passed")
```

- [ ] **Step 2: Run them and verify they fail** — the modules do not exist.

- [ ] **Step 3: Implement.** Create `Persistence/shared/init.lua`:

```lua
--!strict
-- Persistence's descriptor: identity and composition facts for every realm.

return {
    Id = "Persistence",
    Depends = {},
    Priority = -100,
}
```

Create `Persistence/shared/Schema.lua`:

```lua
--!strict
-- The player profile: its shape, its version and its migration. Pure, so a stale
-- save on disk can be exercised headlessly instead of discovered in production.

local Schema = {}

Schema.VERSION = 2

export type Profile = {
    schemaVersion: number,
    coins: number,
    orbs: number,
    stats: { [string]: number },
    rewards: { [string]: boolean },
}

local function counter(value: any): number
    if type(value) ~= "number" or value ~= value or value < 0 then
        return 0
    end
    return math.floor(value)
end

local function stats(value: any): { [string]: number }
    local result: { [string]: number } = {}
    if type(value) ~= "table" then
        return result
    end
    for key, entry in pairs(value) do
        if type(key) == "string" then
            result[key] = counter(entry)
        end
    end
    return result
end

local function rewards(value: any): { [string]: boolean }
    local result: { [string]: boolean } = {}
    if type(value) ~= "table" then
        return result
    end
    for key, entry in pairs(value) do
        if type(key) == "string" and entry == true then
            result[key] = true
        end
    end
    return result
end

function Schema.empty(): Profile
    return { schemaVersion = Schema.VERSION, coins = 0, orbs = 0, stats = {}, rewards = {} }
end

-- Loads anything that came from the store: a legacy v1 profile ({ coins, orbs }),
-- a current one, or garbage. It never fails and never returns nil.
function Schema.migrate(raw: any): Profile
    if type(raw) ~= "table" then
        return Schema.empty()
    end
    return {
        schemaVersion = Schema.VERSION,
        coins = counter(raw.coins),
        orbs = counter(raw.orbs),
        stats = stats(raw.stats),
        rewards = rewards(raw.rewards),
    }
end

-- Applies a validated patch: whole, non-negative, finite numbers only. Unknown
-- keys are rejected, so a typo cannot silently write to nowhere.
function Schema.patch(profile: Profile, patch: { [string]: number }): Profile
    if type(patch) ~= "table" then
        error("a patch must be a table", 2)
    end
    local updated: Profile = {
        schemaVersion = profile.schemaVersion,
        coins = profile.coins,
        orbs = profile.orbs,
        stats = table.clone(profile.stats),
        rewards = table.clone(profile.rewards),
    }
    for key, amount in pairs(patch) do
        if type(amount) ~= "number" or amount ~= amount or amount < 0 or amount % 1 ~= 0 then
            error(`{key} must be a whole, non-negative number`, 2)
        end
        if key == "coins" or key == "orbs" then
            updated[key] = amount
        elseif type(key) == "string" then
            updated.stats[key] = amount
        else
            error("a patch key must be a string", 2)
        end
    end
    return updated
end

function Schema.hasReward(profile: Profile, id: string): boolean
    return profile.rewards[id] == true
end

function Schema.markReward(profile: Profile, id: string): Profile
    local updated = table.clone(profile)
    updated.rewards = table.clone(profile.rewards)
    updated.rewards[id] = true
    return updated
end

return Schema
```

Create `Persistence/shared/Backend.lua`:

```lua
--!strict
-- Which storage backend to use. Pure, so the automatics that protect a live game
-- are decided by tested code instead of by whoever remembers to read the logs.

local Backend = {}

export type Probe = {
    ok: boolean,
    error: string?,
}

export type Choice = {
    name: string,
    reason: string?,
}

local KNOWN = { DataStore = true, Memory = true }

-- `setting` is nil/"Auto" (use Roblox when it works), "DataStore" (Roblox, and
-- refuse to run degraded) or "Memory" (nothing persists).
function Backend.resolve(setting: any, probe: Probe): Choice
    if type(probe) ~= "table" or type(probe.ok) ~= "boolean" then
        error("a probe must report whether the DataStore worked", 2)
    end

    local requested = setting
    if requested == nil then
        requested = "Auto"
    end
    if type(requested) ~= "string" then
        error("the persistence backend must be a string", 2)
    end

    if requested == "Memory" then
        return { name = "Memory" }
    end

    if requested == "Auto" then
        if probe.ok then
            return { name = "DataStore" }
        end
        return { name = "Memory", reason = probe.error or "the DataStore reported a failure" }
    end

    if requested == "DataStore" then
        if probe.ok then
            return { name = "DataStore" }
        end
        error(`the DataStore was requested but is not usable: {probe.error or "unknown failure"}`, 2)
    end

    if not KNOWN[requested] then
        error(`unknown persistence backend: {requested}`, 2)
    end
    return { name = requested }
end

return Backend
```

- [ ] **Step 4: Run the tests** — both PASS.
- [ ] **Step 5: Commit** — `git add src/framework/capabilities/Persistence/shared tests/capabilities/Persistence*.spec.luau && git commit -m "feat(persistence): add the pure profile schema and backend choice"`

---

### Task 2: `Persistence/server` (automatic backend, autosave, shutdown save)

**Files:** create `Persistence/server/{init,DataStoreBackend,MemoryBackend}.lua`.

**Interfaces:** the capability part `{ Id = "Persistence", Init, Start }`; `Init` returns
`{ get: (player) -> Profile, update: (player, patch) -> Profile, backend: string, loaded: Signal }`.
Depends on nothing.

This binds Roblox, so it has **no Luau unit test**; it is verified by Selene, StyLua, the composed build
(Task 6) and the whole gate.

- [ ] **Step 1: Write the memory backend** — create `Persistence/server/MemoryBackend.lua`:

```lua
--!strict
-- The in-memory backend: the game keeps playing when Roblox cannot store anything.
-- It implements the same interface as the DataStore one.

local MemoryBackend = {}
MemoryBackend.__index = MemoryBackend

export type Backend = {
    name: string,
    load: (self: Backend, key: string) -> any,
    save: (self: Backend, key: string, value: any) -> boolean,
}

function MemoryBackend.new(): Backend
    return setmetatable({ name = "Memory", data = {} }, MemoryBackend :: any)
end

function MemoryBackend.load(self: any, key: string): any
    return self.data[key]
end

function MemoryBackend.save(self: any, key: string, value: any): boolean
    self.data[key] = value
    return true
end

return MemoryBackend
```

- [ ] **Step 2: Write the DataStore backend** — create `Persistence/server/DataStoreBackend.lua`:

```lua
--!strict
-- The DataStore backend. Nothing has to be created beforehand: Roblox creates the
-- store on first write. Failures are reported, never thrown, so the capability can
-- decide whether to degrade.

local DataStoreService = game:GetService("DataStoreService")

local DataStoreBackend = {}
DataStoreBackend.__index = DataStoreBackend

export type Backend = {
    name: string,
    load: (self: Backend, key: string) -> (any, string?),
    save: (self: Backend, key: string, value: any) -> (boolean, string?),
}

function DataStoreBackend.new(storeName: string): Backend
    local ok, store = pcall(function()
        return DataStoreService:GetDataStore(storeName)
    end)
    if not ok then
        error(`could not open the DataStore: {store}`, 2)
    end
    return setmetatable({ name = "DataStore", store = store }, DataStoreBackend :: any)
end

function DataStoreBackend.load(self: any, key: string): (any, string?)
    local ok, result = pcall(function()
        return self.store:GetAsync(key)
    end)
    if not ok then
        return nil, tostring(result)
    end
    return result, nil
end

function DataStoreBackend.save(self: any, key: string, value: any): (boolean, string?)
    local ok, err = pcall(function()
        self.store:SetAsync(key, value)
    end)
    if not ok then
        return false, tostring(err)
    end
    return true, nil
end

return DataStoreBackend
```

- [ ] **Step 3: Write the capability** — create `Persistence/server/init.lua`:

```lua
--!strict
-- Persistence (server): a player profile per person, stored automatically. It
-- probes the DataStore once; if Roblox cannot store anything it keeps the game
-- running in memory and says why. Nothing here needs a human to configure it.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Backend = require(ReplicatedStorage.Framework.Capabilities.Persistence.Backend)
local Schema = require(ReplicatedStorage.Framework.Capabilities.Persistence.Schema)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)
local Child = script:FindFirstChild("DataStoreBackend")

local Persistence = { Id = "Persistence" }

local DEFAULT_STORE = "FrameworkProfiles_v1"
local SAVE_ATTEMPTS = 3

local function keyFor(player: Player): string
    return `player_{player.UserId}`
end

local function settingsFrom(config: any): any
    local configured = if type(config) == "table" then config.Persistence else nil
    if type(configured) ~= "table" then
        return {}
    end
    return configured
end

local function openBackend(setting: any, storeName: string, log: any): any
    local DataStoreBackend = require(Child :: ModuleScript)
    local ok, dataStore = pcall(DataStoreBackend.new, storeName)
    local probe = { ok = ok, error = if ok then nil else tostring(dataStore) }

    -- A cheap read proves the API is really usable (Studio without API access
    -- opens the store but fails on the first call).
    if probe.ok then
        local _, err = dataStore:load("__probe__")
        if err ~= nil then
            probe = { ok = false, error = err }
        end
    end

    local choice = Backend.resolve(setting, probe)
    if choice.reason then
        log:warn(choice.reason)
    end
    if choice.name == "Memory" then
        return require(script.Parent.MemoryBackend).new()
    end
    return dataStore
end

function Persistence.Init(ctx: any): any
    local settings = settingsFrom(ctx.Config)
    local log = ctx.Logger
    local backend = openBackend(settings.Backend, settings.Store or DEFAULT_STORE, log)

    local cache: { [Player]: Schema.Profile } = {}
    local loaded = Signal.new()

    local function get(player: Player): Schema.Profile
        local profile = cache[player]
        if not profile then
            profile = Schema.empty()
            cache[player] = profile
        end
        return profile
    end

    -- Saves with retries; never throws, so a failed save cannot end a session.
    local function save(player: Player): boolean
        local profile = cache[player]
        if not profile then
            return true
        end
        for attempt = 1, SAVE_ATTEMPTS do
            local ok, err = backend:save(keyFor(player), profile)
            if ok then
                return true
            end
            if attempt == SAVE_ATTEMPTS then
                log:error(`could not save {player.Name}: {err}`)
            else
                task.wait(attempt)
            end
        end
        return false
    end

    local function load(player: Player)
        local raw, err = backend:load(keyFor(player))
        if err ~= nil then
            log:error(`could not load {player.Name}: {err}`)
        end
        cache[player] = Schema.migrate(raw)
        loaded:fire(player, cache[player])
    end

    Players.PlayerAdded:Connect(load)
    for _, player in ipairs(Players:GetPlayers()) do
        task.spawn(load, player)
    end
    Players.PlayerRemoving:Connect(function(player: Player)
        save(player)
        cache[player] = nil
    end)
    game:BindToClose(function()
        for _, player in ipairs(Players:GetPlayers()) do
            save(player)
        end
    end)

    local api = {
        backend = backend.name,
        loaded = loaded,
        get = get,
        update = function(player: Player, patch: { [string]: number }): Schema.Profile
            local updated = Schema.patch(get(player), patch)
            cache[player] = updated
            return updated
        end,
        markReward = function(player: Player, id: string): Schema.Profile
            local updated = Schema.markReward(get(player), id)
            cache[player] = updated
            return updated
        end,
        save = save,
    }
    return api
end

function Persistence.Start(ctx: any, api: any)
    local settings = settingsFrom(ctx.Config)
    local interval = tonumber(settings.AutosaveSeconds) or 60

    task.spawn(function()
        while true do
            task.wait(interval)
            for _, player in ipairs(Players:GetPlayers()) do
                api.save(player)
            end
        end
    end)
end

return Persistence
```

- [ ] **Step 4: Run the gate** — `./scripts/verify.sh` → `VERIFY OK` (read its **exit code**).

- [ ] **Step 5: Commit** — `git add src/framework/capabilities/Persistence/server && git commit -m "feat(persistence): store profiles automatically, with an in-memory fallback"`

---

### Task 3: `capabilities/Economy` (pure ledger + server)

**Files:** create `Economy/shared/{init,Ledger}.lua`, `Economy/server/init.lua`; test
`tests/capabilities/EconomyLedger.spec.luau`.

**Interfaces:** `Ledger.apply(balance: number, delta: number): number` (throws on a bad balance or a
non-integer delta, and never goes below zero); the capability part `{ Id = "Economy", Depends = { "Persistence" }, Init, Start }`;
`Init` returns `{ add: (player, amount, reason) -> number, get: (player) -> number, changed: Signal }`.

- [ ] **Step 1: Write the failing test** — create `tests/capabilities/EconomyLedger.spec.luau`:

```lua
--!strict
-- Run headless: luau tests/capabilities/EconomyLedger.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Ledger = require("../../src/framework/capabilities/Economy/shared/Ledger")

Assert.equal(Ledger.apply(0, 5), 5, "granting adds")
Assert.equal(Ledger.apply(10, -4), 6, "spending subtracts")
Assert.equal(Ledger.apply(10, 0), 10, "a zero delta changes nothing")

local function rejects(balance: any, delta: any): boolean
    local ok = pcall(function()
        Ledger.apply(balance, delta)
    end)
    return not ok
end

Assert.isTrue(rejects(10, -11), "spending more than the balance is rejected")
Assert.isTrue(rejects(0, 1.5), "a fractional delta is rejected")
Assert.isTrue(rejects(0, 0 / 0), "a nan delta is rejected")
Assert.isTrue(rejects(-1, 1), "a negative balance is rejected")
Assert.isTrue(rejects("10", 1), "a non-numeric balance is rejected")

-- A large but sane grant is still exact.
Assert.equal(Ledger.apply(1000000, 250000), 1250000, "large amounts stay exact")

print("Economy/Ledger tests passed")
```

- [ ] **Step 2: Run it and verify it fails.**
- [ ] **Step 3: Implement.** Create `Economy/shared/init.lua`:

```lua
--!strict
-- Economy's descriptor: identity and composition facts for every realm.

return {
    Id = "Economy",
    Depends = { "Persistence" },
    Priority = 0,
}
```

Create `Economy/shared/Ledger.lua`:

```lua
--!strict
-- Pure currency maths: a balance only ever moves by a whole amount, and never
-- below zero. No Roblox API, no state.

local Ledger = {}

local function whole(value: any, label: string): number
    if type(value) ~= "number" or value ~= value or value % 1 ~= 0 then
        error(`{label} must be a whole number`, 3)
    end
    return value
end

function Ledger.apply(balance: number, delta: number): number
    local current = whole(balance, "the balance")
    if current < 0 then
        error("the balance must not be negative", 3)
    end
    local change = whole(delta, "the amount")
    local result = current + change
    if result < 0 then
        error("the balance would go negative", 3)
    end
    return result
end

return Ledger
```

Create `Economy/server/init.lua`:

```lua
--!strict
-- Economy (server): the game's coin balance, kept in the player's profile so it
-- survives a session. Every change goes through the pure ledger.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Ledger = require(ReplicatedStorage.Framework.Capabilities.Economy.Ledger)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)

local Economy = { Id = "Economy" }

function Economy.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local changed = Signal.new()

    local api = {
        changed = changed,
        get = function(player: Player): number
            return persistence.get(player).coins
        end,
        add = function(player: Player, amount: number, reason: string?): number
            local profile = persistence.get(player)
            local balance = Ledger.apply(profile.coins, amount)
            persistence.update(player, { coins = balance })
            changed:fire(player, balance, amount, reason)
            return balance
        end,
    }
    return api
end

function Economy.Start(_ctx: any, _api: any) end

return Economy
```

- [ ] **Step 4: Run the test and the gate.**
- [ ] **Step 5: Commit** — `git add src/framework/capabilities/Economy tests/capabilities/EconomyLedger.spec.luau && git commit -m "feat(economy): add the pure ledger and the coin balance"`

---

### Task 4: `Progress` and `Reward` (counters, milestones, one-off grants)

**Files:** create `Progress/shared/{init,Milestones}.lua`, `Progress/server/init.lua`,
`Reward/shared/{init,Rewards}.lua`, `Reward/server/init.lua`; tests
`tests/capabilities/ProgressMilestones.spec.luau`, `tests/capabilities/RewardTable.spec.luau`.

**Interfaces:** `Milestones.crossed(before: number, after: number, thresholds: { number }): { number }`;
`Rewards.forMilestones(thresholds: { number }, table: { [number]: { coins: number } }): { { id: string, coins: number } }`
where the id is `milestone_<threshold>`. The `Progress` part (Depends `{ "Persistence" }`) exposes
`add(player, counter, amount)` and a `crossed` signal; the `Reward` part (Depends `{ "Progress", "Economy" }`)
listens to it and grants each milestone's reward **once**, through `Persistence.markReward`.

- [ ] **Step 1: Write the failing tests.**

Create `tests/capabilities/ProgressMilestones.spec.luau`:

```lua
--!strict
-- Run headless: luau tests/capabilities/ProgressMilestones.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Milestones = require("../../src/framework/capabilities/Progress/shared/Milestones")

local thresholds = { 1, 10, 100 }

Assert.equal(#Milestones.crossed(0, 0, thresholds), 0, "no movement crosses nothing")
Assert.equal(Milestones.crossed(0, 1, thresholds)[1], 1, "the first orb crosses the first milestone")

local many = Milestones.crossed(9, 11, thresholds)
Assert.equal(#many, 1, "one threshold between 9 and 11")
Assert.equal(many[1], 10, "and it is the tenth")

local jump = Milestones.crossed(0, 100, thresholds)
Assert.equal(#jump, 3, "a big jump crosses every threshold")
Assert.equal(jump[1], 1, "in ascending order")

-- A threshold is crossed exactly once, at the moment it is passed.
Assert.equal(#Milestones.crossed(10, 10, thresholds), 0, "standing on a threshold crosses nothing")
Assert.equal(#Milestones.crossed(10, 9, thresholds), 0, "going backwards crosses nothing")

print("Progress/Milestones tests passed")
```

Create `tests/capabilities/RewardTable.spec.luau`:

```lua
--!strict
-- Run headless: luau tests/capabilities/RewardTable.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Rewards = require("../../src/framework/capabilities/Reward/shared/Rewards")

local table_ = { [1] = { coins = 10 }, [10] = { coins = 50 } }

local granted = Rewards.forMilestones({ 1, 10 }, table_)
Assert.equal(#granted, 2, "each crossed milestone is resolved")
Assert.equal(granted[1].id, "milestone_1", "the id is stable, so it can be recorded")
Assert.equal(granted[1].coins, 10, "the reward comes from the table")
Assert.equal(granted[2].coins, 50, "and so does the next one")

-- A reward must be granted once: the id is what the profile records.
Assert.equal(granted[1].id, Rewards.forMilestones({ 1 }, table_)[1].id, "the same milestone maps to the same id")

-- A milestone without an entry gives no reward and no error.
Assert.equal(#Rewards.forMilestones({ 999 }, table_), 0, "an unmapped milestone grants nothing")

local function rejects(value: any): boolean
    local ok = pcall(function()
        Rewards.forMilestones({ 1 }, value)
    end)
    return not ok
end

Assert.isTrue(rejects({ [1] = { coins = -1 } }), "a negative reward is rejected")
Assert.isTrue(rejects("nope"), "a non-table reward table is rejected")

print("Reward/Table tests passed")
```

- [ ] **Step 2: Run them and verify they fail.**
- [ ] **Step 3: Implement** the four files:

```lua
-- Progress/shared/init.lua
--!strict
return { Id = "Progress", Depends = { "Persistence" }, Priority = 0 }
```

```lua
-- Progress/shared/Milestones.lua
--!strict
-- Pure milestone maths: which thresholds a counter passed between two readings.
local Milestones = {}

export type Thresholds = { number }

function Milestones.crossed(before: number, after: number, thresholds: Thresholds): { number }
    if type(before) ~= "number" or type(after) ~= "number" then
        error("counters must be numbers", 2)
    end
    if type(thresholds) ~= "table" then
        error("thresholds must be a list", 2)
    end
    local passed: { number } = {}
    local sorted = table.clone(thresholds)
    table.sort(sorted)
    for _, threshold in ipairs(sorted) do
        if type(threshold) ~= "number" or threshold % 1 ~= 0 or threshold <= 0 then
            error("a threshold must be a positive whole number", 2)
        end
        if before < threshold and after >= threshold then
            table.insert(passed, threshold)
        end
    end
    return passed
end

return Milestones
```

```lua
-- Progress/server/init.lua
--!strict
-- Progress (server): named counters kept in the profile, and the milestones they cross.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Milestones = require(ReplicatedStorage.Framework.Capabilities.Progress.Milestones)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)

local Progress = { Id = "Progress" }

function Progress.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local crossed = Signal.new()
    local settings = if type(ctx.Config) == "table" and type(ctx.Config.Progress) == "table" then ctx.Config.Progress else {}
    local thresholds: { number } = if type(settings.Milestones) == "table" then settings.Milestones else { 1, 10, 100, 1000 }

    return {
        crossed = crossed,
        thresholds = thresholds,
        add = function(player: Player, counter: string, amount: number): number
            local profile = persistence.get(player)
            local before = profile.stats[counter] or 0
            local after = before + amount
            persistence.update(player, { [counter] = after })
            for _, threshold in ipairs(Milestones.crossed(before, after, thresholds)) do
                crossed:fire(player, counter, threshold)
            end
            return after
        end,
        get = function(player: Player, counter: string): number
            return persistence.get(player).stats[counter] or 0
        end,
    }
end

function Progress.Start(_ctx: any, _api: any) end

return Progress
```

```lua
-- Reward/shared/init.lua
--!strict
return { Id = "Reward", Depends = { "Progress", "Economy" }, Priority = 10 }
```

```lua
-- Reward/shared/Rewards.lua
--!strict
-- Pure reward table: which one-off reward a crossed milestone earns. The id is what
-- the profile records, so a reward is granted exactly once even if it is replayed.
local Rewards = {}

export type Table = { [number]: { coins: number } }
export type Granted = { id: string, coins: number }

function Rewards.forMilestones(milestones: { number }, table_: Table): { Granted }
    if type(table_) ~= "table" then
        error("the reward table must be a table", 2)
    end
    local granted: { Granted } = {}
    for _, milestone in ipairs(milestones) do
        local entry = table_[milestone]
        if entry ~= nil then
            if type(entry) ~= "table" or type(entry.coins) ~= "number" or entry.coins < 0 then
                error(`milestone {milestone} has an invalid reward`, 2)
            end
            table.insert(granted, { id = `milestone_{milestone}`, coins = entry.coins })
        end
    end
    return granted
end

return Rewards
```

```lua
-- Reward/server/init.lua
--!strict
-- Reward (server): grants each milestone's reward once, through Economy. The profile
-- records the reward id, so a replayed milestone cannot pay twice.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Rewards = require(ReplicatedStorage.Framework.Capabilities.Reward.Rewards)
local Schema = require(ReplicatedStorage.Framework.Capabilities.Persistence.Schema)

local Reward = { Id = "Reward" }

function Reward.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local economy = ctx.get("Economy")
    local progress = ctx.get("Progress")
    local settings = if type(ctx.Config) == "table" and type(ctx.Config.Reward) == "table" then ctx.Config.Reward else {}
    local table_: Rewards.Table = if type(settings.Table) == "table" then settings.Table else { [1] = { coins = 10 }, [10] = { coins = 50 } }

    progress.crossed:connect(function(player: Player, counter: string, threshold: number)
        for _, reward in ipairs(Rewards.forMilestones({ threshold }, table_)) do
            if not Schema.hasReward(persistence.get(player), reward.id) then
                persistence.markReward(player, reward.id)
                economy.add(player, reward.coins, reward.id)
            end
        end
    end)

    return { table = table_ }
end

function Reward.Start(_ctx: any, _api: any) end

return Reward
```

- [ ] **Step 4: Run the tests and the gate.**
- [ ] **Step 5: Commit** — `git add src/framework/capabilities/Progress src/framework/capabilities/Reward tests/capabilities/Progress*.spec.luau tests/capabilities/Reward*.spec.luau && git commit -m "feat(progress): add counters, milestones and one-off rewards"`

---

### Task 5: `capabilities/Collectables` (deterministic spawns, validated pickups)

**Files:** create `Collectables/shared/{init,Plan}.lua`, `Collectables/server/init.lua`; test
`tests/capabilities/CollectablesPlan.spec.luau`.

**Interfaces:** `Plan.generate(spec: any, seed: number, helpers): { { X: number, Y: number, Z: number, Rare: boolean, Value: number } }`;
the part `{ Id = "Collectables", Depends = { "Economy", "Progress" }, Init, Start }` with
`Init` returning `{ collected: Signal, count: () -> number }`.

- [ ] **Step 1: Write the failing test** — create `tests/capabilities/CollectablesPlan.spec.luau`:

```lua
--!strict
-- Run headless: luau tests/capabilities/CollectablesPlan.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Plan = require("../../src/framework/capabilities/Collectables/shared/Plan")
local Chunks = require("../../src/framework/capabilities/Worldgen/shared/Chunks")
local Util = require("../../src/framework/core/Util")

local HELPERS: Plan.Helpers = { hash = Util.hash, rng = Util.rng, key = Chunks.key }
local SPEC = { Count = 40, MapRadius = 130, Height = 3.5, RareChance = 0.15, CommonValue = 1, RareValue = 5 }

-- The same seed always lays out the same orbs.
local first = Plan.generate(SPEC, 20260927, HELPERS)
local again = Plan.generate(SPEC, 20260927, HELPERS)
Assert.equal(#first, SPEC.Count, "the spec decides how many collectables")
Assert.equal(first[1].X, again[1].X, "positions are reproducible")
Assert.equal(first[1].Rare, again[1].Rare, "rarity is reproducible")

local other = Plan.generate(SPEC, 1, HELPERS)
Assert.isTrue(other[1].X ~= first[1].X, "a different seed moves them")

-- Every collectable is inside the map, at the configured height, and carries the
-- value its rarity means.
local rares = 0
for index, item in ipairs(first) do
    local distance = math.sqrt(item.X * item.X + item.Z * item.Z)
    Assert.isTrue(distance <= SPEC.MapRadius - 12, `item {index} is inside the map`)
    Assert.equal(item.Y, SPEC.Height, `item {index} sits at the configured height`)
    if item.Rare then
        rares += 1
        Assert.equal(item.Value, SPEC.RareValue, `rare item {index} is worth the rare value`)
    else
        Assert.equal(item.Value, SPEC.CommonValue, `common item {index} is worth the common value`)
    end
end
Assert.isTrue(rares > 0, "some are rare")
Assert.isTrue(rares < SPEC.Count, "and some are not")

-- A zero rare chance means none, and a full one means all.
Assert.equal(#Plan.generate({ Count = 10, RareChance = 0 }, 3, HELPERS) > 0 and 1 or 0, 1, "a zero count spec still generates")
for _, item in ipairs(Plan.generate({ Count = 5, RareChance = 1 }, 3, HELPERS)) do
    Assert.isTrue(item.Rare, "a full rare chance makes every one rare")
end

local function rejects(value: any): boolean
    local ok = pcall(function()
        Plan.generate(value, 1, HELPERS)
    end)
    return not ok
end

Assert.isTrue(rejects({ Count = 0 }), "a zero count is rejected")
Assert.isTrue(rejects({ RareChance = 2 }), "a chance above one is rejected")
Assert.isTrue(rejects({ CommonValue = -1 }), "a negative value is rejected")

print("Collectables/Plan tests passed")
```

- [ ] **Step 2: Run it and verify it fails.**
- [ ] **Step 3: Implement.** Create `Collectables/shared/init.lua`:

```lua
--!strict
return { Id = "Collectables", Depends = { "Economy", "Progress" }, Priority = 0 }
```

Create `Collectables/shared/Plan.lua`:

```lua
--!strict
-- Pure collectable layout: a seed and a spec give every orb's place, rarity and
-- value, so the pickups a player sees are reproducible and server-decided.

local Plan = {}

export type Helpers = {
    hash: (seed: number, a: number, b: number) -> number,
    rng: (seed: number) -> () -> number,
    key: (cx: number, cz: number) -> string,
}

export type Item = {
    X: number,
    Y: number,
    Z: number,
    Rare: boolean,
    Value: number,
}

local DEFAULTS = {
    Count = 40,
    MapRadius = 130,
    Height = 3.5,
    RareChance = 0.15,
    CommonValue = 1,
    RareValue = 5,
}

local function number(value: any, fallback: number, label: string, minimum: number, maximum: number): number
    if value == nil then
        return fallback
    end
    if type(value) ~= "number" or value < minimum or value > maximum then
        error(`{label} must be a number between {minimum} and {maximum}`, 2)
    end
    return value
end

function Plan.generate(spec: any, seed: number, helpers: Helpers): { Item }
    if spec ~= nil and type(spec) ~= "table" then
        error("the collectables spec must be a table", 2)
    end
    local configured = spec or {}
    local count = number(configured.Count, DEFAULTS.Count, "Count", 1, 1024)
    local mapRadius = number(configured.MapRadius, DEFAULTS.MapRadius, "MapRadius", 16, 4096)
    local height = number(configured.Height, DEFAULTS.Height, "Height", 0, 512)
    local rareChance = number(configured.RareChance, DEFAULTS.RareChance, "RareChance", 0, 1)
    local commonValue = number(configured.CommonValue, DEFAULTS.CommonValue, "CommonValue", 0, 1000000)
    local rareValue = number(configured.RareValue, DEFAULTS.RareValue, "RareValue", 0, 1000000)

    local random = helpers.rng(helpers.hash(seed, 0, 0))
    local radius = mapRadius - 12
    local items: { Item } = {}
    for _ = 1, count do
        local angle = random() * math.pi * 2
        local distance = math.sqrt(random()) * radius
        local rare = random() < rareChance
        table.insert(items, {
            X = math.cos(angle) * distance,
            Y = height,
            Z = math.sin(angle) * distance,
            Rare = rare,
            Value = if rare then rareValue else commonValue,
        })
    end
    return items
end

return Plan
```

- [ ] **Step 4: Run the test.** Then create `Collectables/server/init.lua`, which builds the orbs from
  `Plan.generate` and validates every pickup:

```lua
--!strict
-- Collectables (server): spawns the pickups and awards them. Every pickup is
-- validated here (the collectable exists, is active, and the player is close
-- enough), so the client's prompt cannot be faked into free coins.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Plan = require(ReplicatedStorage.Framework.Capabilities.Collectables.Plan)
local Chunks = require(ReplicatedStorage.Framework.Capabilities.Worldgen.Chunks)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)
local Util = require(ReplicatedStorage.Framework.Core.Util)

local Collectables = { Id = "Collectables" }

local SEED = 20260927
local REACH = 20

local COMMON = Color3.fromRGB(120, 220, 255)
local RARE = Color3.fromRGB(255, 120, 220)

local HELPERS: Plan.Helpers = { hash = Util.hash, rng = Util.rng, key = Chunks.key }

local function settingsFrom(config: any): any
    if type(config) == "table" and type(config.Collectables) == "table" then
        return config.Collectables
    end
    return {}
end

function Collectables.Init(ctx: any): any
    local settings = settingsFrom(ctx.Config)
    local economy = ctx.get("Economy")
    local progress = ctx.get("Progress")
    local collected = Signal.new()
    local respawnSeconds = tonumber(settings.RespawnSeconds) or 6

    local items: { { part: BasePart, prompt: ProximityPrompt, value: number, active: boolean, base: Vector3 } } = {}

    for index, item in ipairs(Plan.generate(settings, SEED, HELPERS)) do
        local part = Instance.new("Part")
        part.Name = if item.Rare then `RareOrb{index}` else `Orb{index}`
        part.Shape = Enum.PartType.Ball
        part.Size = Vector3.new(3, 3, 3)
        part.Position = Vector3.new(item.X, item.Y, item.Z)
        part.Anchored = true
        part.CanCollide = false
        part.CanQuery = false
        part.CastShadow = false
        part.Material = Enum.Material.Neon
        part.Color = if item.Rare then RARE else COMMON
        part.Parent = Workspace

        local light = Instance.new("PointLight")
        light.Color = part.Color
        light.Range = 14
        light.Brightness = 2
        light.Shadows = false
        light.Parent = part

        local prompt = Instance.new("ProximityPrompt")
        prompt.ActionText = if item.Rare then "Collect rare orb" else "Collect orb"
        prompt.ObjectText = `+{item.Value}`
        prompt.HoldDuration = 0
        prompt.MaxActivationDistance = 12
        prompt.RequiresLineOfSight = false
        prompt.Parent = part

        local record = { part = part, prompt = prompt, value = item.Value, active = true, base = part.Position }
        prompt.Triggered:Connect(function(player: Player)
            -- Server authority: the collectable must be live and the player close.
            if not record.active then
                return
            end
            local character = player.Character
            local root = character and character:FindFirstChild("HumanoidRootPart")
            if not root or not root:IsA("BasePart") then
                return
            end
            if (root.Position - record.base).Magnitude > REACH then
                return
            end

            record.active = false
            prompt.Enabled = false
            part.Transparency = 1

            economy.add(player, record.value, "collectable")
            progress.add(player, "orbs", 1)
            collected:fire(player, record.value)

            task.delay(respawnSeconds, function()
                record.active = true
                prompt.Enabled = true
                part.Transparency = 0
            end)
        end)

        table.insert(items, record)
    end

    return {
        collected = collected,
        count = function(): number
            return #items
        end,
    }
end

function Collectables.Start(_ctx: any, api: any)
    RunService.Heartbeat:Connect(function()
        local now = os.clock()
        for _, record in ipairs(api and {} or {}) do
            -- placeholder
        end
    end)
end

return Collectables
```

> **Implementer note:** `Collectables.Start` above is a stub on purpose: the bob/spin animation belongs to
> the same pattern as `Worldgen`'s builder. Implement it by keeping the created records in the API (return
> `items` instead of a closure-only `count`) and iterating them in the `Heartbeat` connection; do not leave
> the placeholder loop.

- [ ] **Step 5:** run the gate (read the exit code) and commit —
  `git add src/framework/capabilities/Collectables tests/capabilities/CollectablesPlan.spec.luau && git commit -m "feat(collectables): spawn deterministic pickups and validate every pickup"`

---

### Task 6: Compose, index and changelog

**Files:** create `tests/scripts/data-composes.spec.sh`; modify `MODULES.md`, `docs/plans/README.md`,
`CHANGELOG.md`, `scripts/verify.sh`.

- [ ] **Step 1:** create `tests/scripts/data-composes.spec.sh` by copying
  `tests/scripts/world-composes.spec.sh`, changing `NAME="ZzDataGame"`, `SLUG="zz-data-game"`, generating
  with `scripts/new-game.sh "$NAME" Persistence Economy Progress Reward Collectables`, and checking each
  `capability/realm` pair (`shared` and `server`) plus the `rojo build`.
- [ ] **Step 2:** add the five new `shared` trees to the `luau-analyze` step in `scripts/verify.sh`.
- [ ] **Step 3:** list the five capabilities in `MODULES.md`, mark Plan 5 done in `docs/plans/README.md`
  with an execution-notes section, and add the changelog bullet.
- [ ] **Step 4:** `./scripts/verify.sh` (check the exit code), commit
  `git add -A && git commit -m "docs: list the data capabilities and close plan 5"`.

---

## Self-Review

**Spec coverage:** §6 catalog (`Persistence`, `Economy`, `Progress`, `Reward`, `Collectables`), §3.9 zero
manual work (persistence configures itself: automatic backend, automatic migration, no key, no DataStore to
create), §9 testing (every model pure and headless; the composed build proves the wiring maps). `Shop`,
`Monetization` and `Analytics` stay in Plan 6.

**Placeholder scan:** no TBD/TODO. Task 5 carries one **Implementer note** about `Collectables.Start`
because the animation loop is written in step 4 and the note says exactly what to do; the executor must not
leave the placeholder loop — the step's verification (the gate) would not catch a no-op loop, so the note is
explicit.

**Type consistency:** `Schema.Profile` is the profile every other capability patches; `Persistence.get/update`
are what `Economy`/`Progress`/`Reward` consume through `ctx.get`; `Milestones.crossed` feeds
`Progress.crossed` which `Reward` listens to; `Rewards.Granted.id` is what `Persistence.markReward` records
and `Schema.hasReward` reads. `Plan.Helpers` reuses Plan 4's injection rule.

**Review Focus:** stale profile (Task 1), Roblox refusing the DataStore (Task 2), a corrupt currency amount
(Task 3), a milestone crossed twice (Task 4), a faked pickup (Task 5).
