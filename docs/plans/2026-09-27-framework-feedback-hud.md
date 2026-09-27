# Roblox GameFramework — Feedback Capability Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build the first real capability, `Feedback` (the HUD panel and the toast stack), and make the kernel tolerate a capability that only has a client part, so a client-only capability can be composed without breaking the server boot.

**Architecture:** `Feedback` is a capability folder with `shared/` (pure, headless-tested models: the toast queue and the panel spec) and `client/` (the Instances). There is no server part. The kernel's realm runners currently require a module per realm, so `Capability.assemble` is introduced: a declared capability resolves to its realm module when it exists, to a behaviour-less descriptor when only shared code exists, and to a clear error when it exists in neither. The capability exposes `notify`/`setStat` from `Init`, so a game drives it through `ctx.get("Feedback")`.

**Tech Stack:** Luau (`--!strict`), Rojo, Selene, StyLua, `luau` CLI for headless tests, the framework from Plans 1–2.

**Spec:** `docs/specs/2026-09-27-roblox-gameframework-design.md` (§5.1 capability contract, §5.2 boot and failure isolation, §6 catalog — `Feedback` = HUD/toasts)

## Global Constraints

- `--!strict` everywhere; English code/comments/docs; Conventional Commits; 4-space indent; double quotes.
- Pure trees (`src/framework/core`, `src/framework/platform/shared`, `src/test/testkit`) must not touch the
  Roblox API and must pass `luau-analyze`. `capabilities/*/shared` is pure too.
- Capability id = folder name, PascalCase (`Feedback`). A capability's `shared/` is a library; `server/`
  and `client/` are the realm parts. **A realm part is optional**; a declared capability must exist in the
  realm (as a realm part or as shared code) or boot fails naming it.
- Server authority is untouched: the HUD only reflects state.
- Numbers and copy live in config (`Config.Feedback`), not in logic.
- Do not touch the legacy Orb Rush code or `projects/orb-rush.project.json` in this plan; the HUD is
  migrated at cutover (Plan 7).

## Review Focus

Failure modes this plan's logic will meet and no happy-path run covers (each gets a test in the owning task):

1. **A capability declared with only shared code** (no realm part) → composing it must not crash the
   realm's boot; it contributes no behaviour there (Task 1).
2. **A capability absent from the realm and with no shared code** → boot fails with a message naming the
   id, instead of silently composing nothing (Task 1).
3. **A realm part whose `Id` does not match its folder** → still rejected (Task 1).
4. **A toast pushed while the queue is full** → the oldest is dropped, the queue never exceeds its
   capacity (Task 2).
5. **A game that composes `Feedback`** → its generated project maps the client part and still builds,
   because `Feedback` has no server part (Task 4).

---

## File Structure

| Path | Responsibility |
|---|---|
| `src/framework/core/Capability.lua` | Adds `assemble`; `Part.Init` becomes optional (descriptor-only parts). |
| `src/framework/platform/server/Runner.lua` | Loads through `assemble` with the shared + server lookups. |
| `src/framework/platform/client/Runner.lua` | Loads through `assemble` with the shared + client lookups. |
| `src/framework/capabilities/Feedback/shared/Toasts.lua` | Pure toast queue model (capacity, TTL, newest first). |
| `src/framework/capabilities/Feedback/shared/Panel.lua` | Pure panel spec normalisation (title, rows, defaults). |
| `src/framework/capabilities/Feedback/client/init.lua` | The capability part: builds the HUD and the toast stack, exposes `notify`/`setStat`. |
| `tests/core/Capability.spec.luau`, `tests/core/CapabilityBoot.spec.luau` | Cover `assemble` and descriptor-only parts. |
| `tests/capabilities/FeedbackToasts.spec.luau`, `tests/capabilities/FeedbackPanel.spec.luau` | Cover the pure models. |
| `tests/scripts/feedback-composes.spec.sh` | Generates a throwaway game composing `Feedback` and builds it. |
| `scripts/verify.sh` | Also analyses `src/framework/capabilities/*/shared` (pure). |
| `MODULES.md`, `docs/plans/README.md`, `CHANGELOG.md` | Index and history. |

---

### Task 1: Kernel — realm parts are optional

**Files:**
- Modify: `src/framework/core/Capability.lua`
- Modify: `src/framework/platform/server/Runner.lua`
- Modify: `src/framework/platform/client/Runner.lua`
- Test: `tests/core/Capability.spec.luau`, `tests/core/CapabilityBoot.spec.luau`

**Interfaces:**
- Consumes: `Capability.resolveModule`, `Capability.boot` from Plan 1.
- Produces: `Capability.assemble(ids, lookups)` where
  `lookups = { shared: (id) -> any, realm: (id) -> any }`, returning `{ Capability.Part }`;
  `Capability.Part.Init` is now optional.

- [ ] **Step 1: Write the failing tests**

Append to `tests/core/Capability.spec.luau`:

```lua
-- assemble: a capability that only has shared code contributes no behaviour.
local assembled = Capability.assemble({ "ClientOnly" }, {
    shared = function(id: string): any
        return { Depends = {} }
    end,
    realm = function(): any
        return nil
    end,
})
Assert.equal(#assembled, 1, "assemble returns one part")
Assert.equal(assembled[1].Id, "ClientOnly", "the part carries the id")
Assert.equal(assembled[1].Init, nil, "a shared-only capability has no Init")

-- assemble: a realm module is used when it exists and must satisfy the contract.
local withRealm = Capability.assemble({ "Server" }, {
    shared = function(): any
        return nil
    end,
    realm = function(): any
        return { Id = "Server", Init = function() end }
    end,
})
Assert.notNil(withRealm[1].Init, "a realm part keeps its Init")

-- assemble: absent from the realm and with no shared code is an error naming the id.
local absentOk, absentMessage = pcall(function()
    Capability.assemble({ "Ghost" }, {
        shared = function(): any
            return nil
        end,
        realm = function(): any
            return nil
        end,
    })
end)
Assert.isTrue(not absentOk, "an absent capability throws")
Assert.isTrue(string.find(tostring(absentMessage), "Ghost") ~= nil, "the error names the id")

-- assemble: a realm part whose Id does not match its folder is still rejected.
local mismatchOk = pcall(function()
    Capability.assemble({ "Foo" }, {
        shared = function(): any
            return nil
        end,
        realm = function(): any
            return { Id = "Bar", Init = function() end }
        end,
    })
end)
Assert.isTrue(not mismatchOk, "an Id mismatch is still rejected")
```

Append to `tests/core/CapabilityBoot.spec.luau`:

```lua
-- A descriptor-only capability boots (it just has nothing to run) and exposes nothing.
local apis4 = Capability.boot({
    { Id = "Silent" },
    {
        Id = "Talker",
        Init = function()
            return { ok = true }
        end,
    },
}, {})
Assert.notNil(apis4.Talker, "a capability with Init still boots")
Assert.equal(apis4.Silent, nil, "a descriptor-only capability exposes no API")
```

- [ ] **Step 2: Run the tests to verify they fail**

Run: `luau tests/core/Capability.spec.luau; luau tests/core/CapabilityBoot.spec.luau`
Expected: the Capability spec fails with `attempt to call a nil value` (no `assemble`); the boot spec fails
because `Capability.boot` calls `pcall(part.Init, ...)` with a missing `Init`.

- [ ] **Step 3: Make `Init` optional and add `assemble`**

In `src/framework/core/Capability.lua`, change `Part`:

```lua
export type Part = {
    Id: string,
    Depends: { string }?,
    Priority: number?,
    Init: ((ctx: any) -> any)?,
    Start: ((ctx: any) -> ())?,
    Destroy: (() -> ())?,
}
```

In `Capability.boot`, treat a part with no `Init` as present but behaviour-less:

```lua
    for _, composition in ipairs(ordered) do
        local part = byId[composition.Id]
        if part then
            if not part.Init then
                initialised[part.Id] = true
            else
                local ok, result = pcall(part.Init, context)
                if ok then
                    apis[part.Id] = result or true
                    initialised[part.Id] = true
                else
                    report(context, `capability {part.Id} failed to Init: {result}`)
                end
            end
        end
    end
```

Also pass each capability's public API to `Start`, so a capability can begin loops over the state its
`Init` built (and update `tests/core/CapabilityBoot.spec.luau` accordingly):

```lua
    for _, composition in ipairs(ordered) do
        local part = byId[composition.Id]
        if part and initialised[part.Id] and part.Start then
            local ok, err = pcall(part.Start, context, apis[part.Id])
            if not ok then
                report(context, `capability {part.Id} failed to Start: {err}`)
            end
        end
    end
```

Add to `tests/core/CapabilityBoot.spec.luau`:

```lua
-- Start receives the API that Init returned.
local seenApi: any = nil
Capability.boot({
    {
        Id = "A",
        Init = function()
            return { value = 7 }
        end,
        Start = function(_, api: any)
            seenApi = api
        end,
    },
}, {})
Assert.equal(seenApi.value, 7, "Start receives Init's API")
```

Add `assemble` after `resolveModule`:
```lua
-- Resolves the parts to boot in one realm. A capability is identified by its id
-- (its folder name). When the realm has a module for it, that module is the part
-- (and must satisfy the realm contract); when only shared code exists, the
-- capability contributes no behaviour here; when neither exists, boot fails
-- naming the id.
export type Lookups = {
    shared: (id: string) -> any,
    realm: (id: string) -> any,
}

function Capability.assemble(ids: { string }, lookups: Lookups): { Part }
    local parts: { Part } = {}
    for _, id in ipairs(ids) do
        local realmModule = lookups.realm(id)
        if realmModule ~= nil then
            parts[#parts + 1] = Capability.resolveModule(function()
                return realmModule
            end, id)
        else
            local sharedModule = lookups.shared(id)
            if sharedModule == nil then
                error(`capability {id} has no module in this realm`, 2)
            end
            if type(sharedModule) ~= "table" then
                error(`capability {id} shared module did not return a table`, 2)
            end
            parts[#parts + 1] = {
                Id = id,
                Depends = sharedModule.Depends,
                Priority = sharedModule.Priority,
            }
        end
    end
    return parts
end
```

- [ ] **Step 4: Use `assemble` in both runners**

In `src/framework/platform/server/Runner.lua`, replace `loadParts` with:

```lua
local function loadParts(capabilities: { string }): { Capability.Part }
    local frameworkFolder = ServerScriptService:FindFirstChild("Framework")
    local sharedFolder = ReplicatedStorage:FindFirstChild("Framework")
    local sharedCapabilities = sharedFolder and sharedFolder:FindFirstChild("Capabilities")
    local realmCapabilities = frameworkFolder and frameworkFolder:FindFirstChild("Capabilities")

    local function requireFrom(folder: Instance?): (string) -> any
        return function(id: string): any
            if not folder then
                return nil
            end
            local module = folder:FindFirstChild(id)
            if not module or not module:IsA("ModuleScript") then
                return nil
            end
            return require(module)
        end
    end

    return Capability.assemble(capabilities, {
        shared = requireFrom(sharedCapabilities),
        realm = requireFrom(realmCapabilities),
    })
end
```

In `src/framework/platform/client/Runner.lua`, replace `loadParts` with the same shape, reading the
replicated `ReplicatedStorage.Framework.Capabilities` for `shared` and
`PlayerScripts.Framework.Capabilities` for the client realm part (waiting with the existing timeout):

```lua
local REPLICATION_TIMEOUT_SECONDS = 10

local function loadParts(capabilities: { string }): { Capability.Part }
    local playerScripts = PlayersService.LocalPlayer:WaitForChild("PlayerScripts", REPLICATION_TIMEOUT_SECONDS)
    if not playerScripts then
        error("PlayerScripts did not replicate in time", 2)
    end
    local frameworkFolder = playerScripts:WaitForChild("Framework", REPLICATION_TIMEOUT_SECONDS)
    if not frameworkFolder then
        error("Framework did not replicate in time", 2)
    end
    local realmCapabilities = frameworkFolder:WaitForChild("Capabilities", REPLICATION_TIMEOUT_SECONDS)
    if not realmCapabilities then
        error("Framework.Capabilities did not replicate in time", 2)
    end
    local sharedFolder = ReplicatedStorage:WaitForChild("Framework", REPLICATION_TIMEOUT_SECONDS)
    local sharedCapabilities = sharedFolder and sharedFolder:WaitForChild("Capabilities", REPLICATION_TIMEOUT_SECONDS)

    local function requireFrom(folder: Instance?): (string) -> any
        return function(id: string): any
            if not folder then
                return nil
            end
            local module = folder:FindFirstChild(id)
            if not module or not module:IsA("ModuleScript") then
                return nil
            end
            return require(module)
        end
    end

    return Capability.assemble(capabilities, {
        shared = requireFrom(sharedCapabilities),
        realm = requireFrom(realmCapabilities),
    })
end
```

- [ ] **Step 5: Run the tests and the gate**

Run: `luau tests/core/Capability.spec.luau && luau tests/core/CapabilityBoot.spec.luau && ./scripts/verify.sh`
Expected: both specs pass (each prints its `... tests passed`), then `VERIFY OK`.

- [ ] **Step 6: Commit**

```bash
git add src/framework tests/core
git commit -m "feat(framework): make realm capability parts optional"
```

---

### Task 2: `Feedback/shared/Toasts` (pure toast queue)

**Files:**
- Create: `src/framework/capabilities/Feedback/shared/Toasts.lua`
- Test: `tests/capabilities/FeedbackToasts.spec.luau`

**Interfaces:**
- Consumes: nothing.
- Produces: `Toasts.new(options: { capacity: number, ttl: number }): Toasts`;
  `Toasts:push(text: string): number` (returns the toast id);
  `Toasts:tick(seconds: number)`; `Toasts:active(): { { id: number, text: string, remaining: number } }`
  (newest first, at most `capacity`, each `remaining > 0`).

- [ ] **Step 1: Write the failing test**

Create `tests/capabilities/FeedbackToasts.spec.luau`:

```lua
--!strict
-- Run headless: luau tests/capabilities/FeedbackToasts.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Toasts = require("../../src/framework/capabilities/Feedback/shared/Toasts")

local queue = Toasts.new({ capacity = 2, ttl = 3 })

local first = queue:push("first")
queue:push("second")
queue:push("third")

local active = queue:active()
Assert.equal(#active, 2, "the queue never exceeds its capacity")
Assert.equal(active[1].text, "third", "newest first")
Assert.equal(active[2].text, "second", "the oldest was dropped")
Assert.isTrue(first ~= queue:push("fourth"), "ids are unique")
Assert.equal(queue:active()[1].text, "fourth", "the newest push is on top")

-- Ticking expires toasts; the newest survive longest.
queue:tick(2.5)
Assert.equal(#queue:active(), 2, "still alive before the ttl")
queue:tick(1)
Assert.equal(#queue:active(), 1, "the oldest expired first")
queue:tick(10)
Assert.equal(#queue:active(), 0, "everything expired")

-- A rejected tick (0 or negative) does not expire anything.
queue:push("kept")
queue:tick(0)
Assert.equal(#queue:active(), 1, "a zero tick expires nothing")

print("Feedback/Toasts tests passed")
```

- [ ] **Step 2: Run the test to verify it fails**

Run: `luau tests/capabilities/FeedbackToasts.spec.luau`
Expected: FAIL — module `.../capabilities/Feedback/shared/Toasts` not found.

- [ ] **Step 3: Write the implementation**

Create `src/framework/capabilities/Feedback/shared/Toasts.lua`:

```lua
--!strict
-- Pure toast queue: bounded, newest first, expires over time. No Roblox API.

local Toasts = {}
Toasts.__index = Toasts

export type Options = {
    capacity: number,
    ttl: number,
}

export type Toast = {
    id: number,
    text: string,
    remaining: number,
}

export type Toasts = typeof(setmetatable(
    {} :: { capacity: number, ttl: number, nextId: number, items: { Toast } },
    Toasts
))

function Toasts.new(options: Options): Toasts
    if options.capacity < 1 then
        error("toast capacity must be at least 1", 2)
    end
    if options.ttl <= 0 then
        error("toast ttl must be positive", 2)
    end
    return setmetatable({
        capacity = options.capacity,
        ttl = options.ttl,
        nextId = 1,
        items = {},
    }, Toasts)
end

-- Adds a toast and returns its id. The oldest toast is dropped when full.
function Toasts.push(self: Toasts, text: string): number
    local toast: Toast = { id = self.nextId, text = text, remaining = self.ttl }
    self.nextId += 1
    table.insert(self.items, toast)
    while #self.items > self.capacity do
        table.remove(self.items, 1)
    end
    return toast.id
end

-- Advances time. Non-positive values expire nothing.
function Toasts.tick(self: Toasts, seconds: number)
    if seconds <= 0 then
        return
    end
    local alive: { Toast } = {}
    for _, toast in ipairs(self.items) do
        toast.remaining -= seconds
        if toast.remaining > 0 then
            table.insert(alive, toast)
        end
    end
    self.items = alive
end

-- Live toasts, newest first.
function Toasts.active(self: Toasts): { Toast }
    local result: { Toast } = {}
    for index = #self.items, 1, -1 do
        table.insert(result, self.items[index])
    end
    return result
end

return Toasts
```

- [ ] **Step 4: Run the test**

Run: `luau tests/capabilities/FeedbackToasts.spec.luau`
Expected: PASS — `Feedback/Toasts tests passed`.

- [ ] **Step 5: Commit**

```bash
git add src/framework/capabilities/Feedback/shared/Toasts.lua tests/capabilities/FeedbackToasts.spec.luau
git commit -m "feat(feedback): add the pure toast queue"
```

---

### Task 3: `Feedback/shared/Panel` (pure panel spec)

**Files:**
- Create: `src/framework/capabilities/Feedback/shared/Panel.lua`
- Test: `tests/capabilities/FeedbackPanel.spec.luau`

**Interfaces:**
- Consumes: nothing.
- Produces: `Panel.normalise(spec: any): PanelSpec` where
  `PanelSpec = { Title: string, Rows: { { Id: string, Label: string, Color: { number }, Size: number } } }`.
  Defaults: `Title = "GAME"`, `Color = { 230, 236, 255 }`, `Size = 18`. Invalid rows are an error.

- [ ] **Step 1: Write the failing test**

Create `tests/capabilities/FeedbackPanel.spec.luau`:

```lua
--!strict
-- Run headless: luau tests/capabilities/FeedbackPanel.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Panel = require("../../src/framework/capabilities/Feedback/shared/Panel")

-- Defaults when nothing is configured.
local empty = Panel.normalise(nil)
Assert.equal(empty.Title, "GAME", "title defaults")
Assert.equal(#empty.Rows, 0, "no rows by default")

-- Rows get their defaults, and the configured values win.
local spec = Panel.normalise({
    Title = "ORB RUSH",
    Rows = {
        { Id = "coins", Label = "coins", Color = { 255, 214, 92 }, Size = 22 },
        { Id = "orbs" },
    },
})
Assert.equal(spec.Title, "ORB RUSH", "configured title wins")
Assert.equal(spec.Rows[1].Size, 22, "configured size wins")
Assert.equal(spec.Rows[1].Color[2], 214, "configured colour wins")
Assert.equal(spec.Rows[2].Label, "orbs", "label defaults to the id")
Assert.equal(spec.Rows[2].Size, 18, "size defaults")

-- Invalid input is rejected instead of building a broken HUD.
local function rejects(value: any): boolean
    local ok = pcall(function()
        Panel.normalise(value)
    end)
    return not ok
end

Assert.isTrue(rejects({ Rows = { { Label = "no id" } } }), "a row without an id is rejected")
Assert.isTrue(rejects({ Rows = { { Id = "a" }, { Id = "a" } } }), "duplicate row ids are rejected")
Assert.isTrue(rejects({ Rows = { { Id = "a", Color = { 1, 2 } } } }), "a colour needs three channels")
Assert.isTrue(rejects({ Rows = "nope" }), "Rows must be a list")

print("Feedback/Panel tests passed")
```

- [ ] **Step 2: Run the test to verify it fails**

Run: `luau tests/capabilities/FeedbackPanel.spec.luau`
Expected: FAIL — module `.../Feedback/shared/Panel` not found.

- [ ] **Step 3: Write the implementation**

Create `src/framework/capabilities/Feedback/shared/Panel.lua`:

```lua
--!strict
-- Pure panel spec: validates the HUD's title and rows and fills their defaults.
-- No Roblox API: colours are plain { r, g, b } triples.

local Panel = {}

export type Row = {
    Id: string,
    Label: string,
    Color: { number },
    Size: number,
}

export type Spec = {
    Title: string,
    Rows: { Row },
}

local DEFAULT_TITLE = "GAME"
local DEFAULT_COLOR = { 230, 236, 255 }
local DEFAULT_SIZE = 18

local function normaliseColor(value: any, id: string): { number }
    if value == nil then
        return table.clone(DEFAULT_COLOR)
    end
    if type(value) ~= "table" or #value ~= 3 then
        error(`row {id}: Colour must be three channels`, 3)
    end
    return { value[1], value[2], value[3] }
end

function Panel.normalise(spec: any): Spec
    if spec == nil then
        return { Title = DEFAULT_TITLE, Rows = {} }
    end
    if type(spec) ~= "table" then
        error("panel spec must be a table", 2)
    end

    local title = spec.Title
    if title == nil then
        title = DEFAULT_TITLE
    elseif type(title) ~= "string" or title == "" then
        error("panel Title must be a non-empty string", 2)
    end

    local rows: { Row } = {}
    local configured = spec.Rows
    if configured == nil then
        configured = {}
    elseif type(configured) ~= "table" then
        error("panel Rows must be a list", 2)
    end

    local seen: { [string]: boolean } = {}
    for index, row in ipairs(configured) do
        if type(row) ~= "table" then
            error(`row #{index} must be a table`, 2)
        end
        local id = row.Id
        if type(id) ~= "string" or id == "" then
            error(`row #{index} needs a non-empty Id`, 2)
        end
        if seen[id] then
            error(`duplicate row id: {id}`, 2)
        end
        seen[id] = true

        local label = row.Label
        if label == nil then
            label = id
        elseif type(label) ~= "string" then
            error(`row {id}: Label must be a string`, 2)
        end

        local size = row.Size
        if size == nil then
            size = DEFAULT_SIZE
        elseif type(size) ~= "number" or size <= 0 then
            error(`row {id}: Size must be a positive number`, 2)
        end

        table.insert(rows, {
            Id = id,
            Label = label,
            Color = normaliseColor(row.Color, id),
            Size = size,
        })
    end

    return { Title = title, Rows = rows }
end

return Panel
```

- [ ] **Step 4: Run the test**

Run: `luau tests/capabilities/FeedbackPanel.spec.luau`
Expected: PASS — `Feedback/Panel tests passed`.

- [ ] **Step 5: Extend the analyser gate and commit**

Add `src/framework/capabilities/*/shared` to the `luau-analyze` step in `scripts/verify.sh`:

```bash
    luau-analyze src/framework/core src/test/testkit src/framework/platform/shared src/framework/capabilities/Feedback/shared || fail=1
```

```bash
./scripts/verify.sh
git add src/framework/capabilities/Feedback/shared/Panel.lua tests/capabilities/FeedbackPanel.spec.luau scripts/verify.sh
git commit -m "feat(feedback): add the pure panel spec"
```

---

### Task 4: `Feedback/client` (the HUD and the toast stack)

**Files:**
- Create: `src/framework/capabilities/Feedback/client/init.lua`
- Create: `tests/scripts/feedback-composes.spec.sh`

**Interfaces:**
- Consumes: `shared/Toasts`, `shared/Panel`, `ctx.Config`.
- Produces: the capability part `{ Id = "Feedback", Init = ..., Start = ... }` where `Init` returns
  `{ notify: (text: string) -> (), setStat: (id: string, value: number) -> () }`.

This task binds Instances, so it has **no Luau unit test**; it is verified by Selene, StyLua, the
`rojo build` of a game that composes it (Step 2) and the whole gate.

- [ ] **Step 1: Write the client part**

Create `src/framework/capabilities/Feedback/client/init.lua`:

```lua
--!strict
-- Feedback (client): builds the HUD panel and the toast stack from the game's
-- config, and exposes notify/setStat. It only reflects state; it never decides it.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Panel = require(ReplicatedStorage.Framework.Capabilities.Feedback.Panel)
local Toasts = require(ReplicatedStorage.Framework.Capabilities.Feedback.Toasts)
local Util = require(ReplicatedStorage.Framework.Core.Util)

local DEFAULT_SETTINGS = {
    Title = "GAME",
    Rows = {},
    Toasts = { Capacity = 4, Ttl = 3 },
    RefreshSeconds = 0.1,
}

local function settingsFrom(config: any): any
    if type(config) ~= "table" then
        return DEFAULT_SETTINGS
    end
    local feedback = config.Feedback
    if type(feedback) ~= "table" then
        return DEFAULT_SETTINGS
    end
    return feedback
end

local function newLabel(parent: Instance, order: number, size: number, color: Color3): TextLabel
    local label = Instance.new("TextLabel")
    label.LayoutOrder = order
    label.BackgroundTransparency = 1
    label.Size = UDim2.new(1, 0, 0, size + 4)
    label.Font = Enum.Font.GothamBold
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextYAlignment = Enum.TextYAlignment.Center
    label.TextSize = size
    label.TextColor3 = color
    label.Text = ""
    label.Parent = parent
    return label
end

local function newPanel(gui: ScreenGui, spec: Panel.Spec): Frame
    local panel = Instance.new("Frame")
    panel.Name = "Stats"
    panel.Position = UDim2.fromOffset(24, 24)
    panel.Size = UDim2.fromOffset(250, 40 + #spec.Rows * 26)
    panel.BackgroundColor3 = Color3.fromRGB(16, 18, 28)
    panel.BackgroundTransparency = 0.25
    panel.BorderSizePixel = 0
    panel.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = panel

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(90, 100, 140)
    stroke.Transparency = 0.4
    stroke.Parent = panel

    local padding = Instance.new("UIPadding")
    padding.PaddingLeft = UDim.new(0, 16)
    padding.PaddingTop = UDim.new(0, 12)
    padding.PaddingRight = UDim.new(0, 16)
    padding.PaddingBottom = UDim.new(0, 12)
    padding.Parent = panel

    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 6)
    layout.Parent = panel

    return panel
end

local function buildHud(spec: Panel.Spec): ({ [string]: TextLabel }, ScrollingFrame)
    local player = Players.LocalPlayer
    local gui = Instance.new("ScreenGui")
    gui.Name = "Feedback"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.Parent = player:WaitForChild("PlayerGui")

    local panel = newPanel(gui, spec)
    local title = newLabel(panel, 1, 18, Color3.fromRGB(230, 236, 255))
    title.Text = string.upper(spec.Title)

    local labels: { [string]: TextLabel } = {}
    for index, row in ipairs(spec.Rows) do
        local color = Color3.fromRGB(row.Color[1], row.Color[2], row.Color[3])
        local label = newLabel(panel, index + 1, row.Size, color)
        label.Text = `0 {row.Label}`
        labels[row.Id] = label
    end

    local stack = Instance.new("ScrollingFrame")
    stack.Name = "Toasts"
    stack.AnchorPoint = Vector2.new(0.5, 0)
    stack.Position = UDim2.new(0.5, 0, 0, 24)
    stack.Size = UDim2.fromOffset(360, 200)
    stack.BackgroundTransparency = 1
    stack.BorderSizePixel = 0
    stack.ScrollBarThickness = 0
    stack.CanvasSize = UDim2.new()
    stack.Parent = gui

    local stackLayout = Instance.new("UIListLayout")
    stackLayout.SortOrder = Enum.SortOrder.LayoutOrder
    stackLayout.Padding = UDim.new(0, 6)
    stackLayout.Parent = stack

    return labels, stack
end

local function Feedback()
    return {
        Id = "Feedback",
    }
end

function Feedback.Init(ctx: any): any
    local settings = settingsFrom(ctx.Config)
    local spec = Panel.normalise({
        Title = settings.Title,
        Rows = settings.Rows,
    })
    local labels, stack = buildHud(spec)
    local queue = Toasts.new({
        capacity = settings.Toasts.Capacity,
        ttl = settings.Toasts.Ttl,
    })

    local function setStat(id: string, value: number)
        local label = labels[id]
        if not label then
            return
        end
        for _, row in ipairs(spec.Rows) do
            if row.Id == id then
                label.Text = `{Util.formatNumber(value)} {row.Label}`
                return
            end
        end
    end

    return {
        notify = function(text: string)
            queue:push(text)
        end,
        setStat = setStat,
        _queue = queue,
        _stack = stack,
    }
end

function Feedback.Start(ctx: any, api: any)
    local queue = api._queue
    local stack = api._stack
    local rendered: { [number]: TextLabel } = {}
    task.spawn(function()
        while true do
            local dt = task.wait(0.1)
            queue:tick(dt)
            local liveIds: { [number]: boolean } = {}
            for index, toast in ipairs(queue:active()) do
                liveIds[toast.id] = true
                if not rendered[toast.id] then
                    local label = Instance.new("TextLabel")
                    label.Name = `Toast{toast.id}`
                    label.LayoutOrder = index
                    label.BackgroundColor3 = Color3.fromRGB(16, 18, 28)
                    label.BackgroundTransparency = 0.2
                    label.TextColor3 = Color3.fromRGB(230, 236, 255)
                    label.Font = Enum.Font.GothamBold
                    label.TextSize = 18
                    label.Size = UDim2.new(1, 0, 0, 34)
                    label.Text = toast.text
                    label.Parent = stack
                    rendered[toast.id] = label
                end
            end
            for id, label in pairs(rendered) do
                if not liveIds[id] then
                    label:Destroy()
                    rendered[id] = nil
                end
            end
        end
    end)
end

return Feedback
```

- [ ] **Step 2: Write the shell spec that composes it**

Create `tests/scripts/feedback-composes.spec.sh`:

```bash
#!/usr/bin/env bash
# Generates a throwaway game that composes Feedback (a client-only capability) and
# builds it, then removes every artefact.
set -uo pipefail
cd "$(dirname "$0")/../.."

NAME="ZzFeedbackGame"
SLUG="zz-feedback-game"
GAME_DIR="src/games/$SLUG"
PROJECT="projects/$SLUG.project.json"
fail=0

cleanup() {
    rm -rf "$GAME_DIR"
    rmdir "src/games" 2>/dev/null || true
    rm -f "$PROJECT" "build/$NAME.rbxlx"
}
trap cleanup EXIT
cleanup

ROJO="${ROJO:-}"
if [ -z "$ROJO" ] && [ -x "$HOME/.aftman/tool-storage/rojo-rbx/rojo/7.5.1/rojo" ]; then
    ROJO="$HOME/.aftman/tool-storage/rojo-rbx/rojo/7.5.1/rojo"
fi
if [ -z "$ROJO" ]; then
    ROJO="$(command -v rojo || true)"
fi

scripts/new-game.sh "$NAME" Feedback >/dev/null
if [ $? -eq 0 ]; then
    echo "ok   a game composes Feedback"
else
    echo "FAIL a game composes Feedback"
    fail=1
fi

if grep -q 'capabilities/Feedback/client' "$PROJECT"; then
    echo "ok   Feedback's client part is mapped"
else
    echo "FAIL Feedback's client part is mapped"
    fail=1
fi
if grep -q 'capabilities/Feedback/server' "$PROJECT"; then
    echo "FAIL Feedback has no server part but one was mapped"
    fail=1
else
    echo "ok   no server part is mapped (Feedback is client-only)"
fi

if [ -n "$ROJO" ]; then
    mkdir -p build
    "$ROJO" build "$PROJECT" -o "build/$NAME.rbxlx" >/dev/null 2>&1
    if [ $? -eq 0 ]; then
        echo "ok   the composed project builds"
    else
        echo "FAIL the composed project builds"
        fail=1
    fi
else
    echo "skip: rojo not found"
fi

if [ "$fail" -ne 0 ]; then
    echo "feedback-composes tests FAILED"
    exit 1
fi
echo "feedback-composes tests passed"
```

- [ ] **Step 3: Run the shell spec**

Run: `bash tests/scripts/feedback-composes.spec.sh`
Expected: `feedback-composes tests passed` (every line `ok` or `skip`).

- [ ] **Step 4: Run the whole gate**

Run: `./scripts/verify.sh`
Expected: `VERIFY OK`, including `--- tests/scripts/feedback-composes.spec.sh` → `feedback-composes tests passed`.

- [ ] **Step 5: Commit**

```bash
git add src/framework/capabilities/Feedback/client tests/scripts/feedback-composes.spec.sh
git commit -m "feat(feedback): add the client HUD and toast stack"
```

---

### Task 5: Index and changelog

**Files:**
- Modify: `MODULES.md`, `docs/plans/README.md`, `CHANGELOG.md`

**Interfaces:**
- Consumes: nothing.
- Produces: `Feedback` listed as a seed capability, Plan 3 marked done, the changelog updated.

- [ ] **Step 1: List `Feedback` in `MODULES.md`**

Add rows above `games/orb-rush`:

```markdown
| `capabilities/Feedback` | HUD panel + toast stack (client-only) | shared, client | `core/Util` | seed |
```

- [ ] **Step 2: Mark Plan 3 done in `docs/plans/README.md`**

Move Plan 3 into the completed table and add a short "Plan 3 — execution notes" section (same style as
Plans 1–2) recording the deviations and the closed review items.

- [ ] **Step 3: Changelog**

Under `## [Unreleased]` → `### Added`, add:

```markdown
- `capabilities/Feedback` (client-only): a pure toast queue and panel spec, plus the HUD/toast renderer;
  realm capability parts are now optional, so a capability without a server part composes cleanly.
```

- [ ] **Step 4: Verify and commit**

```bash
./scripts/verify.sh
git add MODULES.md docs/plans/README.md CHANGELOG.md
git commit -m "docs: list the Feedback capability and close plan 3"
```

---

## Self-Review

**Spec coverage (this plan's slice):** §5.1 contract (a capability is one folder with realm parts; `Init`
now optional so a realm part is genuinely optional), §5.2 boot + failure isolation (the absent-capability
error names the id; a shared-only capability does not crash the realm), §6 catalog (`Feedback` = HUD/toasts),
§9 testing (pure models tested headlessly; the analyser gate now covers `capabilities/*/shared`), §10 index.
Everything else belongs to Plans 4–8.

**Placeholder scan:** no TBD/TODO; every code step carries the actual code.

**Type consistency:** `Capability.Part.Init` is optional and `assemble` returns `{ Part }`; the client part
is `{ Id = "Feedback", Init, Start }`, and `Init` returns the public API. Task 1 also changes
`Capability.boot` to call `Start(context, apis[id])`, so `Feedback.Start(ctx, api)` receives what its `Init`
returned (covered by a new boot test).

**Review Focus:** unknown capability (Task 1 `assemble`), shared-only capability (Task 1), Id mismatch
(Task 1), toast capacity (Task 2), composed game builds (Task 4).
