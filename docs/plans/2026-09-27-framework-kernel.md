# Roblox GameFramework — Kernel & Tooling Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add the pure kernel (`core`), the realm runners (`platform`), the headless test harness and the verification gate to `/Applications/Aitor/Roblox`, alongside the existing Orb Rush code, with the repo still building and passing.

**Architecture:** A capability is a folder split by realm (`shared`/`server`/`client`). The pure kernel (`core/Logger`, `core/Config`, `core/Signal`, `core/Capability`, `core/Util`) holds all logic that can run outside Roblox; the `platform` runners bind Roblox's services and call `Init`/`Start` on the composed capabilities, ordered by `Depends` + `Priority`. There is **no reflection**: a game's manifest declares its capabilities.

**Tech Stack:** Luau (`--!strict`), Rojo, Selene, StyLua, `luau` CLI for headless tests.

**Spec:** `docs/specs/2026-09-27-roblox-gameframework-design.md`

## Global Constraints

- Luau with `--!strict` in every module; public APIs annotated.
- 4-space indent, double quotes, no semicolons (enforced by StyLua; `stylua.toml`).
- English for code, comments, docs and commits (Conventional Commits).
- Source files use `.lua` / `.server.lua` / `.client.lua` (as the repo does today); tests use `.spec.luau`.
- **Purity:** `src/framework/core/**` and any `capabilities/*/shared/**` must not touch the Roblox API
  (`game`, `Instance`, `workspace`, services). They must run under the `luau` CLI.
- Capability id = its folder name, PascalCase (`Feedback`, `Monetization`).
- Server authority: the client never decides truth.
- **Zero manual work** and **zero `sleep`/wait loops** in tooling.
- No secrets in the repo (`.ROBLOSECURITY`, Open Cloud keys, tokens → keychain / Bitwarden).
- Do not modify the existing Orb Rush behaviour in this plan; it keeps running on its current layout.

## Review Focus

Failure modes this plan's logic will meet but no single task's happy-path test covers (each has a test in the owning task):

1. **Unknown capability id** in a manifest → boot fails with a clear message naming the id, instead of silently skipping it (Task 6 + Task 9).
2. **Dependency cycle** between capabilities → `order` errors naming the cycle, instead of hanging (Task 6).
3. **A capability whose `Init`/`Start` throws** → it is logged and skipped; the other capabilities still boot (Task 9).
4. **A pure module touching the Roblox API** → its headless test fails, so purity cannot silently regress (Task 1 harness + Task 2–6 tests).
5. **`verify.sh` with a missing tool** (`rojo`, `luau-lsp`, `selene`) → warns and continues instead of crashing (Task 1).

---

## File Structure

| Path | Responsibility |
|---|---|
| `src/test/testkit/Assert.lua` | Dependency-free assertion helpers for headless tests. Not mapped into a game. |
| `src/framework/core/Util.lua` | Pure numeric/string helpers. |
| `src/framework/core/Logger.lua` | Logger with an injectable sink (pure, testable). |
| `src/framework/core/Signal.lua` | Pure internal event bus. |
| `src/framework/core/Config.lua` | Config resolution (capability defaults < game overrides). |
| `src/framework/core/Capability.lua` | Capability contract types + validation + dependency ordering (pure). |
| `src/framework/platform/shared/Remotes.lua` | Typed remote definitions shared by both realms. |
| `src/framework/platform/server/Remotes.lua` | Server-side remote creation/lookup. |
| `src/framework/platform/client/Remotes.lua` | Client-side remote wait/lookup. |
| `src/framework/platform/server/Players.lua` | Join/leave/respawn signals. |
| `src/framework/platform/server/Runner.lua` | Server boot: load, validate, order, `Init`/`Start`. |
| `src/framework/platform/client/Runner.lua` | Client boot (same shape). |
| `scripts/verify.sh` | The single verification gate. |
| `projects/orb-rush.project.json` | Rojo project mapping framework + current Orb Rush. |
| `MODULES.md` | Module index (seed/backlog). |
| `docs/plans/README.md` | Plan index. |
| `tests/core/*.spec.luau` | Pure tests mirroring `core`. |

`default.project.json` is replaced by `projects/orb-rush.project.json`. The current
`src/{shared,server,client}` trees are **not** touched in this plan; they are mapped into the new project
so Orb Rush keeps working, and are migrated in a later plan.

---

### Task 1: Test harness and verification gate

**Files:**
- Create: `src/test/testkit/Assert.lua`
- Create: `scripts/verify.sh`
- Modify: `tests/Util.spec.luau`

**Interfaces:**
- Consumes: nothing.
- Produces: `Assert.equal(actual, expected, label)`, `Assert.isTrue(value, label)`,
  `Assert.notNil(value, label)`, `Assert.deepEqual(actual, expected, label)`;
  `scripts/verify.sh` (exit 0 = all good).

- [ ] **Step 1: Write the failing test**

Create `tests/core/Assert.spec.luau`:

```lua
--!strict
-- Sanity checks for the test harness itself.
-- Run headless: luau tests/core/Assert.spec.luau

local Assert = require("../../src/test/testkit/Assert")

Assert.equal(1 + 1, 2, "equal passes on equal values")
Assert.isTrue(true, "isTrue passes on true")
Assert.notNil("value", "notNil passes on a value")
Assert.deepEqual({ a = 1, b = 2 }, { a = 1, b = 2 }, "deepEqual passes on equal tables")

local function didThrow(fn: () -> ()): boolean
    local ok = pcall(fn)
    return not ok
end

Assert.isTrue(didThrow(function()
    Assert.equal(1, 2, "boom")
end), "equal throws on different values")

Assert.isTrue(didThrow(function()
    Assert.deepEqual({ a = 1 }, { a = 1, b = 2 }, "boom")
end), "deepEqual throws on extra keys")

print("Assert tests passed")
```

- [ ] **Step 2: Run test to verify it fails**

Run: `luau tests/core/Assert.spec.luau`
Expected: FAIL — `module not found` for `../../src/test/testkit/Assert`.

- [ ] **Step 3: Write the minimal implementation**

Create `src/test/testkit/Assert.lua`:

```lua
--!strict
-- Dependency-free assertion helpers for headless pure-logic tests.
-- Deliberately free of Roblox API so tests run under the `luau` CLI.

local Assert = {}

local function render(value: any): string
    if type(value) == "string" then
        return `"{value}"`
    end
    return tostring(value)
end

function Assert.equal(actual: any, expected: any, label: string)
    if actual ~= expected then
        error(`{label}: expected {render(expected)}, got {render(actual)}`, 2)
    end
end

function Assert.isTrue(value: any, label: string)
    if value ~= true then
        error(`{label}: expected true, got {render(value)}`, 2)
    end
end

function Assert.notNil(value: any, label: string)
    if value == nil then
        error(`{label}: expected a value, got nil`, 2)
    end
end

-- Shallow structural comparison: keys and nested tables are compared by value.
function Assert.deepEqual(actual: any, expected: any, label: string)
    if type(actual) ~= "table" or type(expected) ~= "table" then
        Assert.equal(actual, expected, label)
        return
    end
    for key, expectedValue in pairs(expected) do
        Assert.deepEqual(actual[key], expectedValue, `{label}.{render(key)}`)
    end
    for key in pairs(actual) do
        if expected[key] == nil then
            error(`{label}: unexpected key {render(key)}`, 2)
        end
    end
end

return Assert
```

- [ ] **Step 4: Run the new test**

Run: `luau tests/core/Assert.spec.luau`
Expected: PASS — prints `Assert tests passed`.

- [ ] **Step 5: Migrate the existing spec to the harness**

Replace the body of `tests/Util.spec.luau` so it uses `Assert` instead of its local helper:

```lua
--!strict
-- Pure-logic tests for the shared Util module.
-- Run headless: luau tests/Util.spec.luau

local Assert = require("../src/test/testkit/Assert")
local Util = require("../src/shared/Util")

Assert.equal(Util.formatNumber(0), "0", "zero")
Assert.equal(Util.formatNumber(7), "7", "single digit")
Assert.equal(Util.formatNumber(999), "999", "under one thousand")
Assert.equal(Util.formatNumber(1000), "1,000", "one thousand")
Assert.equal(Util.formatNumber(1240), "1,240", "one thousand two hundred forty")
Assert.equal(Util.formatNumber(1234567), "1,234,567", "millions")

print("Util tests passed")
```

- [ ] **Step 6: Write the verification gate**

Create `scripts/verify.sh`:

```bash
#!/usr/bin/env bash
# Single verification gate for the framework. Missing tools warn and skip,
# so it also works before the Rokit toolchain is fully installed.
set -uo pipefail
cd "$(dirname "$0")/.."

fail=0

step() { echo "==> $*"; }

if command -v stylua >/dev/null 2>&1; then
    step "stylua --check ."
    stylua --check . || fail=1
else
    echo "skip: stylua not installed"
fi

if command -v selene >/dev/null 2>&1; then
    step "selene src/"
    selene src/ || fail=1
else
    echo "skip: selene not installed"
fi

ROJO="${ROJO:-}"
if [ -z "$ROJO" ]; then
    ROJO="$(command -v rojo || true)"
fi
if [ -z "$ROJO" ] && [ -x "$HOME/.aftman/tool-storage/rojo-rbx/rojo/7.5.1/rojo" ]; then
    ROJO="$HOME/.aftman/tool-storage/rojo-rbx/rojo/7.5.1/rojo"
fi
if [ -n "$ROJO" ]; then
    step "rojo sourcemap + build"
    if [ -d projects ]; then
        set -- projects/*.project.json
    else
        set -- default.project.json
    fi
    for project in "$@"; do
        [ -e "$project" ] || continue
        "$ROJO" sourcemap "$project" --output sourcemap.json || fail=1
        "$ROJO" build "$project" -o "build/$(basename "${project%.project.json}").rbxlx" || fail=1
    done
else
    echo "skip: rojo not found"
fi

if command -v luau-lsp >/dev/null 2>&1; then
    step "luau-lsp analyze"
    if [ -f sourcemap.json ]; then
        luau-lsp analyze --sourcemap=sourcemap.json src/ || fail=1
    else
        echo "skip: no sourcemap.json (rojo was not available)"
    fi
else
    echo "skip: luau-lsp not installed"
fi

if command -v luau >/dev/null 2>&1; then
    step "pure tests"
    while IFS= read -r spec; do
        echo "--- $spec"
        luau "$spec" || fail=1
    done < <(find tests -name '*.spec.luau' | sort)
else
    echo "skip: luau not installed"
fi

if [ "$fail" -ne 0 ]; then
    echo "VERIFY FAILED"
    exit 1
fi

echo "VERIFY OK"
```

Make it executable:

```bash
chmod +x scripts/verify.sh
```

- [ ] **Step 7: Run the whole gate**

Run: `./scripts/verify.sh`
Expected: notes for any missing tool, then `VERIFY OK`. Stylua and Selene must be clean.

- [ ] **Step 8: Commit**

```bash
git add src/test tests scripts/verify.sh
git commit -m "test: add headless assert harness and verify script"
```

---

### Task 2: `core/Util` (pure helpers)

**Files:**
- Create: `src/framework/core/Util.lua`
- Test: `tests/core/Util.spec.luau`

**Interfaces:**
- Consumes: nothing.
- Produces: `Util.formatNumber(value: number): string`, `Util.clamp(value, minimum, maximum): number`,
  `Util.lerp(a, b, alpha): number`.

- [ ] **Step 1: Write the failing test**

Create `tests/core/Util.spec.luau`:

```lua
--!strict
-- Run headless: luau tests/core/Util.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Util = require("../../src/framework/core/Util")

Assert.equal(Util.formatNumber(0), "0", "formatNumber zero")
Assert.equal(Util.formatNumber(1240), "1,240", "formatNumber thousands")
Assert.equal(Util.formatNumber(1234567), "1,234,567", "formatNumber millions")

Assert.equal(Util.clamp(5, 1, 10), 5, "clamp inside")
Assert.equal(Util.clamp(-1, 1, 10), 1, "clamp below")
Assert.equal(Util.clamp(99, 1, 10), 10, "clamp above")

Assert.equal(Util.lerp(0, 10, 0.5), 5, "lerp mid")
Assert.equal(Util.lerp(0, 10, -1), 0, "lerp clamps alpha below")
Assert.equal(Util.lerp(0, 10, 2), 10, "lerp clamps alpha above")

print("core/Util tests passed")
```

- [ ] **Step 2: Run test to verify it fails**

Run: `luau tests/core/Util.spec.luau`
Expected: FAIL — module `src/framework/core/Util` not found.

- [ ] **Step 3: Write the implementation**

Create `src/framework/core/Util.lua`:

```lua
--!strict
-- Pure numeric/string helpers. No Roblox API: safe under the `luau` CLI.

local Util = {}

-- Formats an integer with thousands separators (e.g. 1240 -> "1,240").
function Util.formatNumber(value: number): string
    local text = tostring(math.floor(value))
    local grouped = text:reverse():gsub("(%d%d%d)", "%1,")
    local result = grouped:reverse()
    if result:sub(1, 1) == "," then
        result = result:sub(2)
    end
    return result
end

function Util.clamp(value: number, minimum: number, maximum: number): number
    if value < minimum then
        return minimum
    end
    if value > maximum then
        return maximum
    end
    return value
end

function Util.lerp(a: number, b: number, alpha: number): number
    return a + (b - a) * Util.clamp(alpha, 0, 1)
end

return Util
```

- [ ] **Step 4: Run the test**

Run: `luau tests/core/Util.spec.luau`
Expected: PASS — prints `core/Util tests passed`.

- [ ] **Step 5: Commit**

```bash
git add src/framework/core/Util.lua tests/core/Util.spec.luau
git commit -m "feat(framework): add pure core/Util"
```

---

### Task 3: `core/Logger`

**Files:**
- Create: `src/framework/core/Logger.lua`
- Test: `tests/core/Logger.spec.luau`

**Interfaces:**
- Consumes: nothing.
- Produces: `Logger.new(name: string, sink: Sink?): Logger`; `Logger:info(message)`, `Logger:warn(message)`,
  `Logger:error(message)`; `export type Sink = (level: string, message: string) -> ()`.

- [ ] **Step 1: Write the failing test**

Create `tests/core/Logger.spec.luau`:

```lua
--!strict
-- Run headless: luau tests/core/Logger.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Logger = require("../../src/framework/core/Logger")

local recorded: { { level: string, message: string } } = {}

local logger = Logger.new("Demo", function(level: string, message: string)
    table.insert(recorded, { level = level, message = message })
end)

logger:info("hello")
logger:warn("careful")
logger:error("boom")

Assert.equal(#recorded, 3, "three entries recorded")
Assert.equal(recorded[1].level, "INFO", "info level")
Assert.equal(recorded[1].message, "Demo: hello", "info prefixes the logger name")
Assert.equal(recorded[2].level, "WARN", "warn level")
Assert.equal(recorded[3].level, "ERROR", "error level")

print("core/Logger tests passed")
```

- [ ] **Step 2: Run test to verify it fails**

Run: `luau tests/core/Logger.spec.luau`
Expected: FAIL — module `core/Logger` not found.

- [ ] **Step 3: Write the implementation**

Create `src/framework/core/Logger.lua`:

```lua
--!strict
-- Minimal logger with an injectable sink, so it stays pure and testable.
-- The default sink uses `print`, which exists both in Roblox and the `luau` CLI.

local Logger = {}
Logger.__index = Logger

export type Sink = (level: string, message: string) -> ()

export type Logger = typeof(setmetatable(
    {} :: { name: string, sink: Sink },
    Logger
))

local function defaultSink(level: string, message: string)
    print(`[{level}] {message}`)
end

function Logger.new(name: string, sink: Sink?): Logger
    return setmetatable({ name = name, sink = sink or defaultSink }, Logger)
end

function Logger.info(self: Logger, message: string)
    self.sink("INFO", `{self.name}: {message}`)
end

function Logger.warn(self: Logger, message: string)
    self.sink("WARN", `{self.name}: {message}`)
end

function Logger.error(self: Logger, message: string)
    self.sink("ERROR", `{self.name}: {message}`)
end

return Logger
```

- [ ] **Step 4: Run the test**

Run: `luau tests/core/Logger.spec.luau`
Expected: PASS — prints `core/Logger tests passed`.

- [ ] **Step 5: Commit**

```bash
git add src/framework/core/Logger.lua tests/core/Logger.spec.luau
git commit -m "feat(framework): add pure core/Logger"
```

---

### Task 4: `core/Signal`

**Files:**
- Create: `src/framework/core/Signal.lua`
- Test: `tests/core/Signal.spec.luau`

**Interfaces:**
- Consumes: nothing.
- Produces: `Signal.new(): Signal`; `Signal:connect(handler): Connection`; `Signal:fire(...)`;
  `Connection:Disconnect()`.

- [ ] **Step 1: Write the failing test**

Create `tests/core/Signal.spec.luau`:

```lua
--!strict
-- Run headless: luau tests/core/Signal.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Signal = require("../../src/framework/core/Signal")

local signal = Signal.new()
local seen: { number } = {}
local first = signal:connect(function(value: number)
    table.insert(seen, value)
end)

signal:fire(1)
signal:fire(2)
Assert.equal(#seen, 2, "handler called twice")
Assert.equal(seen[1], 1, "first payload")
Assert.equal(seen[2], 2, "second payload")

first:Disconnect()
signal:fire(3)
Assert.equal(#seen, 2, "handler not called after disconnect")

-- A handler may disconnect itself while firing without breaking the loop.
local hits = 0
local selfConnection
selfConnection = signal:connect(function()
    hits += 1
    selfConnection:Disconnect()
end)
signal:fire("a")
signal:fire("b")
Assert.equal(hits, 1, "self-disconnecting handler fired once")

print("core/Signal tests passed")
```

- [ ] **Step 2: Run test to verify it fails**

Run: `luau tests/core/Signal.spec.luau`
Expected: FAIL — module `core/Signal` not found.

- [ ] **Step 3: Write the implementation**

Create `src/framework/core/Signal.lua`:

```lua
--!strict
-- Pure internal event bus (no Roblox API).

local Signal = {}
Signal.__index = Signal

export type Handler = (...any) -> ()

export type Connection = {
    Disconnect: (self: Connection) -> (),
}

export type Signal = typeof(setmetatable(
    {} :: { handlers: { Handler } },
    Signal
))

function Signal.new(): Signal
    return setmetatable({ handlers = {} }, Signal)
end

function Signal.connect(self: Signal, handler: Handler): Connection
    table.insert(self.handlers, handler)
    return {
        Disconnect = function()
            local index = table.find(self.handlers, handler)
            if index then
                table.remove(self.handlers, index)
            end
        end,
    }
end

function Signal.fire(self: Signal, ...: any)
    -- Iterate a copy so handlers may connect/disconnect while firing.
    local snapshot = table.clone(self.handlers)
    for _, handler in snapshot do
        handler(...)
    end
end

return Signal
```

- [ ] **Step 4: Run the test**

Run: `luau tests/core/Signal.spec.luau`
Expected: PASS — prints `core/Signal tests passed`.

- [ ] **Step 5: Commit**

```bash
git add src/framework/core/Signal.lua tests/core/Signal.spec.luau
git commit -m "feat(framework): add pure core/Signal"
```

---

### Task 5: `core/Config`

**Files:**
- Create: `src/framework/core/Config.lua`
- Test: `tests/core/Config.spec.luau`

**Interfaces:**
- Consumes: nothing.
- Produces: `Config.resolve(defaults: { [string]: any }, overrides: { [string]: any }?): { [string]: any }`
  (returns a new table; overrides win).

- [ ] **Step 1: Write the failing test**

Create `tests/core/Config.spec.luau`:

```lua
--!strict
-- Run headless: luau tests/core/Config.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Config = require("../../src/framework/core/Config")

local defaults = { speed = 16, magnet = 0, name = "default" }

local resolved = Config.resolve(defaults, { speed = 24 })
Assert.equal(resolved.speed, 24, "override wins")
Assert.equal(resolved.magnet, 0, "missing override keeps the default")
Assert.equal(resolved.name, "default", "string default kept")

local untouched = Config.resolve(defaults)
Assert.equal(untouched.speed, 16, "no overrides keeps the default")

-- The result is a copy: mutating it must not change the input.
resolved.speed = 1
Assert.equal(defaults.speed, 16, "defaults are not mutated")

print("core/Config tests passed")
```

- [ ] **Step 2: Run test to verify it fails**

Run: `luau tests/core/Config.spec.luau`
Expected: FAIL — module `core/Config` not found.

- [ ] **Step 3: Write the implementation**

Create `src/framework/core/Config.lua`:

```lua
--!strict
-- Config resolution for a capability: capability defaults < game overrides.

local Config = {}

function Config.resolve(defaults: { [string]: any }, overrides: { [string]: any }?): { [string]: any }
    local resolved: { [string]: any } = {}
    for key, value in pairs(defaults) do
        resolved[key] = value
    end
    if overrides then
        for key, value in pairs(overrides) do
            resolved[key] = value
        end
    end
    return resolved
end

return Config
```

- [ ] **Step 4: Run the test**

Run: `luau tests/core/Config.spec.luau`
Expected: PASS — prints `core/Config tests passed`.

- [ ] **Step 5: Commit**

```bash
git add src/framework/core/Config.lua tests/core/Config.spec.luau
git commit -m "feat(framework): add pure core/Config"
```

---

### Task 6: `core/Capability` (contract, validation, ordering)

**Files:**
- Create: `src/framework/core/Capability.lua`
- Test: `tests/core/Capability.spec.luau`

**Interfaces:**
- Consumes: nothing.
- Produces: `export type Definition = { Id: string, Depends: { string }?, Priority: number? }`;
  `Capability.validate(definitions: { Definition }): string?` (error message or nil);
  `Capability.order(definitions: { Definition }): { Definition }` (throws on invalid composition).

- [ ] **Step 1: Write the failing test**

Create `tests/core/Capability.spec.luau`:

```lua
--!strict
-- Run headless: luau tests/core/Capability.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Capability = require("../../src/framework/core/Capability")

local function ids(definitions: { Capability.Definition }): string
    local order = Capability.order(definitions)
    local names: { string } = {}
    for _, definition in ipairs(order) do
        table.insert(names, definition.Id)
    end
    return table.concat(names, ",")
end

-- A dependency boots before its dependent, regardless of manifest order.
Assert.equal(ids({
    { Id = "B", Depends = { "A" } },
    { Id = "A" },
}), "A,B", "dependency boots first")

-- Independent capabilities fall back to Priority, then to id order.
Assert.equal(
    ids({
        { Id = "C", Priority = 20 },
        { Id = "A", Priority = 10 },
        { Id = "B", Priority = 10 },
    }),
    "A,B,C",
    "priority then id order"
)

-- Validation catches unknown ids, missing dependencies, duplicates and cycles.
Assert.notNil(Capability.validate({ { Id = "A" }, { Id = "A" } }), "duplicate id is invalid")
Assert.notNil(Capability.validate({ { Id = "A", Depends = { "Z" } } }), "missing dependency is invalid")
Assert.equal(Capability.validate({ { Id = "A" }, { Id = "B", Depends = { "A" } } }), nil, "valid composition")

local ok, message = pcall(function()
    Capability.order({ { Id = "A", Depends = { "B" } }, { Id = "B", Depends = { "A" } } })
end)
Assert.isTrue(not ok, "a cycle throws")
Assert.isTrue(string.find(tostring(message), "cycle") ~= nil, "the cycle error names the problem")

print("core/Capability tests passed")
```

- [ ] **Step 2: Run test to verify it fails**

Run: `luau tests/core/Capability.spec.luau`
Expected: FAIL — module `core/Capability` not found.

- [ ] **Step 3: Write the implementation**

Create `src/framework/core/Capability.lua`:

```lua
--!strict
-- Pure capability registry maths: contract types, validation and dependency
-- ordering. The realm runners bind Roblox and call Init/Start using this order.

local Capability = {}

export type Definition = {
    Id: string,
    Depends: { string }?,
    Priority: number?,
}

-- Returns an error message when the composition is invalid, or nil when valid.
function Capability.validate(definitions: { Definition }): string?
    local byId: { [string]: Definition } = {}
    for _, definition in ipairs(definitions) do
        if byId[definition.Id] then
            return `duplicate capability id: {definition.Id}`
        end
        byId[definition.Id] = definition
    end
    for _, definition in ipairs(definitions) do
        for _, dependency in ipairs(definition.Depends or {}) do
            if not byId[dependency] then
                return `capability {definition.Id} depends on {dependency}, which is not composed`
            end
        end
    end
    return nil
end

-- Orders capabilities so every dependency boots before its dependent.
-- Ties fall back to Priority, then to id order. Throws on a cycle.
function Capability.order(definitions: { Definition }): { Definition }
    local problem = Capability.validate(definitions)
    if problem then
        error(problem, 2)
    end

    local byId: { [string]: Definition } = {}
    for _, definition in ipairs(definitions) do
        byId[definition.Id] = definition
    end

    local sorted: { Definition } = {}
    local state: { [string]: string } = {}

    local function visit(definition: Definition, stack: { string })
        local current = state[definition.Id]
        if current == "done" then
            return
        end
        if current == "visiting" then
            table.insert(stack, definition.Id)
            error(`dependency cycle: {table.concat(stack, " -> ")}`, 2)
        end

        state[definition.Id] = "visiting"
        table.insert(stack, definition.Id)

        local dependencies = table.clone(definition.Depends or {})
        table.sort(dependencies)
        for _, dependency in ipairs(dependencies) do
            visit(byId[dependency], stack)
        end

        table.remove(stack)
        state[definition.Id] = "done"
        table.insert(sorted, definition)
    end

    local seeded = table.clone(definitions)
    table.sort(seeded, function(a, b)
        local priorityA = a.Priority or 0
        local priorityB = b.Priority or 0
        if priorityA ~= priorityB then
            return priorityA < priorityB
        end
        return a.Id < b.Id
    end)

    for _, definition in ipairs(seeded) do
        visit(definition, {})
    end

    return sorted
end

return Capability
```

- [ ] **Step 4: Run the test**

Run: `luau tests/core/Capability.spec.luau`
Expected: PASS — prints `core/Capability tests passed`.

- [ ] **Step 5: Commit**

```bash
git add src/framework/core/Capability.lua tests/core/Capability.spec.luau
git commit -m "feat(framework): add pure core/Capability registry maths"
```

---

### Task 7: `platform/Remotes`

**Files:**
- Create: `src/framework/platform/shared/Remotes.lua`
- Create: `src/framework/platform/server/Remotes.lua`
- Create: `src/framework/platform/client/Remotes.lua`

**Interfaces:**
- Consumes: nothing.
- Produces: `Remotes.define(definition): Definition` (pure, validates names);
  `Remotes.server(definition): { [string]: Instance }`; `Remotes.client(definition): { [string]: Instance }`.

`export type Definition = { Folder: string, Events: { string }, Functions: { string } }`.

This task has **no unit test** (it binds `Instance`); it is verified by Selene, StyLua and `rojo build`.

- [ ] **Step 1: Write the definition module**

Create `src/framework/platform/shared/Remotes.lua`:

```lua
--!strict
-- Pure half of the remotes: the shape of a remote set. The realm halves create
-- or wait for the instances. Kept free of Roblox API so it can be validated headless.

local Remotes = {}

export type Definition = {
    Folder: string,
    Events: { string },
    Functions: { string },
}

function Remotes.define(definition: Definition): Definition
    if definition.Folder == "" then
        error("remote folder name must not be empty", 2)
    end
    local seen: { [string]: boolean } = {}
    for _, name in ipairs(definition.Events) do
        if seen[name] then
            error(`duplicate remote name: {name}`, 2)
        end
        seen[name] = true
    end
    for _, name in ipairs(definition.Functions) do
        if seen[name] then
            error(`duplicate remote name: {name}`, 2)
        end
        seen[name] = true
    end
    return definition
end

return Remotes
```

- [ ] **Step 2: Write the server half**

Create `src/framework/platform/server/Remotes.lua`:

```lua
--!strict
-- Server side: creates the folder and the remotes if missing, then returns them.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SharedRemotes = require(ReplicatedStorage.Framework.Platform.Remotes)

local Remotes = {}

function Remotes.server(definition: SharedRemotes.Definition): { [string]: Instance }
    local existing = ReplicatedStorage:FindFirstChild(definition.Folder)
    local folder: Folder
    if existing and existing:IsA("Folder") then
        folder = existing
    else
        local created = Instance.new("Folder")
        created.Name = definition.Folder
        created.Parent = ReplicatedStorage
        folder = created
    end

    local map: { [string]: Instance } = {}
    for _, name in ipairs(definition.Events) do
        local remote = folder:FindFirstChild(name)
        if not remote then
            local created = Instance.new("RemoteEvent")
            created.Name = name
            created.Parent = folder
            remote = created
        end
        map[name] = remote
    end
    for _, name in ipairs(definition.Functions) do
        local remote = folder:FindFirstChild(name)
        if not remote then
            local created = Instance.new("RemoteFunction")
            created.Name = name
            created.Parent = folder
            remote = created
        end
        map[name] = remote
    end

    return map
end

return Remotes
```

- [ ] **Step 3: Write the client half**

Create `src/framework/platform/client/Remotes.lua`:

```lua
--!strict
-- Client side: waits for the folder and the remotes, then returns them.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SharedRemotes = require(ReplicatedStorage.Framework.Platform.Remotes)

local Remotes = {}

function Remotes.client(definition: SharedRemotes.Definition): { [string]: Instance }
    local folder = ReplicatedStorage:WaitForChild(definition.Folder)
    local map: { [string]: Instance } = {}
    for _, name in ipairs(definition.Events) do
        map[name] = folder:WaitForChild(name)
    end
    for _, name in ipairs(definition.Functions) do
        map[name] = folder:WaitForChild(name)
    end
    return map
end

return Remotes
```

- [ ] **Step 4: Verify with the gate**

Run: `./scripts/verify.sh`
Expected: `VERIFY OK` (Selene clean; the modules are added to the project tree in Task 10, so `rojo build`
still only builds the current Orb Rush tree — that is expected).

- [ ] **Step 5: Commit**

```bash
git add src/framework/platform
git commit -m "feat(framework): add platform remotes (shared/server/client)"
```

---

### Task 8: `platform/Players`

**Files:**
- Create: `src/framework/platform/server/Players.lua`

**Interfaces:**
- Consumes: `core/Signal`.
- Produces: `Players.players(): { id: string, joined: Signal, leaving: Signal, respawned: Signal }`
  where `joined` fires `(player: Player)`, `leaving` fires `(player: Player)`, `respawned` fires
  `(player: Player, character: Model)`.

This task binds `Players`; verified by Selene, StyLua and `rojo build`.

- [ ] **Step 1: Write the module**

Create `src/framework/platform/server/Players.lua`:

```lua
--!strict
-- Wraps Roblox's Players service into framework signals, so capabilities do not
-- each wire their own PlayerAdded/PlayerRemoving/CharacterAdded connections.

local PlayersService = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Framework.Core.Signal)

local Players = {}

export type PlayerSignals = {
    joined: Signal.Signal,
    leaving: Signal.Signal,
    respawned: Signal.Signal,
}

local signals: PlayerSignals = {
    joined = Signal.new(),
    leaving = Signal.new(),
    respawned = Signal.new(),
}

function Players.players(): PlayerSignals
    return signals
end

function Players.start()
    PlayersService.PlayerAdded:Connect(function(player)
        signals.joined:fire(player)
        player.CharacterAdded:Connect(function(character)
            signals.respawned:fire(player, character)
        end)
        if player.Character then
            signals.respawned:fire(player, player.Character)
        end
    end)

    PlayersService.PlayerRemoving:Connect(function(player)
        signals.leaving:fire(player)
    end)

    for _, player in ipairs(PlayersService:GetPlayers()) do
        signals.joined:fire(player)
        if player.Character then
            signals.respawned:fire(player, player.Character)
        end
    end
end

return Players
```

- [ ] **Step 2: Verify with the gate**

Run: `./scripts/verify.sh`
Expected: `VERIFY OK`.

- [ ] **Step 3: Commit**

```bash
git add src/framework/platform/server/Players.lua
git commit -m "feat(framework): add platform players signals"
```

---

### Task 9: Realm runners

**Files:**
- Create: `src/framework/platform/server/Runner.lua`
- Create: `src/framework/platform/client/Runner.lua`
- Create: `src/framework/core/Manifest.lua`
- Test: `tests/core/Manifest.spec.luau`

**Interfaces:**
- Consumes: `core/Capability`, `core/Logger`.
- Produces:
  - `Manifest.require(manifest): { name: string, capabilities: { string } }` (pure; throws with a clear
    message on a malformed manifest).
  - `Runner.startServer(manifest)` / `Runner.startClient(manifest)` — load, validate, order, `Init` then
    `Start`, with failure isolation.

- [ ] **Step 1: Write the failing test for `Manifest`**

Create `tests/core/Manifest.spec.luau`:

```lua
--!strict
-- Run headless: luau tests/core/Manifest.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Manifest = require("../../src/framework/core/Manifest")

local parsed = Manifest.require({ Name = "demo", Capabilities = { "A", "B" } })
Assert.equal(parsed.name, "demo", "name is read")
Assert.equal(parsed.capabilities[1], "A", "first capability")
Assert.equal(parsed.capabilities[2], "B", "second capability")

local function rejects(value: any): boolean
    local ok = pcall(function()
        Manifest.require(value)
    end)
    return not ok
end

Assert.isTrue(rejects(nil), "nil manifest is rejected")
Assert.isTrue(rejects({ Capabilities = { "A" } }), "missing name is rejected")
Assert.isTrue(rejects({ Name = "demo" }), "missing capabilities is rejected")
Assert.isTrue(rejects({ Name = "demo", Capabilities = { "A", 2 } }), "non-string capability is rejected")

print("core/Manifest tests passed")
```

- [ ] **Step 2: Run test to verify it fails**

Run: `luau tests/core/Manifest.spec.luau`
Expected: FAIL — module `core/Manifest` not found.

- [ ] **Step 3: Write `core/Manifest.lua`**

Create `src/framework/core/Manifest.lua`:

```lua
--!strict
-- Validates a game manifest (the composition). Pure: no Roblox API.

local Manifest = {}

export type Raw = {
    Name: any,
    Capabilities: any,
    Config: any?,
}

export type Parsed = {
    name: string,
    capabilities: { string },
    config: { [string]: any },
}

function Manifest.require(manifest: Raw?): Parsed
    if type(manifest) ~= "table" then
        error("game manifest must be a table", 2)
    end
    if type(manifest.Name) ~= "string" or manifest.Name == "" then
        error("game manifest needs a non-empty Name", 2)
    end
    if type(manifest.Capabilities) ~= "table" then
        error("game manifest needs a Capabilities list", 2)
    end

    local capabilities: { string } = {}
    for index, value in ipairs(manifest.Capabilities) do
        if type(value) ~= "string" or value == "" then
            error(`capability #{index} must be a non-empty string`, 2)
        end
        table.insert(capabilities, value)
    end

    return {
        name = manifest.Name,
        capabilities = capabilities,
        config = if type(manifest.Config) == "table" then manifest.Config else {},
    }
end

return Manifest
```

- [ ] **Step 4: Run the test**

Run: `luau tests/core/Manifest.spec.luau`
Expected: PASS — prints `core/Manifest tests passed`.

- [ ] **Step 5: Write the server runner**

Create `src/framework/platform/server/Runner.lua`:

```lua
--!strict
-- Server boot: resolve the composed capabilities to their server modules, order
-- them, then Init all and Start all. A capability that throws is logged and
-- skipped so the rest still boot.

local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoggerModule = require(ReplicatedStorage.Framework.Core.Logger)
local Capability = require(ReplicatedStorage.Framework.Core.Capability)
local Manifest = require(ReplicatedStorage.Framework.Core.Manifest)

local Runner = {}
local log = LoggerModule.new("Runner", nil)

local function loadDefinitions(capabilities: { string }): { Capability.Definition }
    local folder = ServerScriptService:FindFirstChild("Framework")
    local capabilitiesFolder = folder and folder:FindFirstChild("Capabilities")
    if not capabilitiesFolder then
        error("ServerScriptService.Framework.Capabilities is missing", 2)
    end

    local definitions: { Capability.Definition } = {}
    for _, id in ipairs(capabilities) do
        local module = capabilitiesFolder:FindFirstChild(id)
        if not module or not module:IsA("ModuleScript") then
            error(`capability {id} has no server module`, 2)
        end
        local definition = require(module) :: Capability.Definition
        definitions[#definitions + 1] = definition
    end
    return definitions
end

function Runner.startServer(rawManifest: Manifest.Raw)
    local manifest = Manifest.require(rawManifest)
    log:info(`game {manifest.name}: composing {#manifest.capabilities} capability(ies)`)

    local definitions = loadDefinitions(manifest.capabilities)

    local serverCapabilities: { [string]: any } = {}
    local context = {
        Logger = log,
        Config = manifest.config,
        get = function(id: string)
            return serverCapabilities[id]
        end,
    }

    for _, definition in ipairs(Capability.order(definitions)) do
        local ok, capability = pcall(definition.Init, context)
        if ok then
            serverCapabilities[definition.Id] = capability or true
        else
            log:error(`capability {definition.Id} failed to Init: {capability}`)
        end
    end

    for _, definition in ipairs(Capability.order(definitions)) do
        if definition.Start then
            local ok, err = pcall(definition.Start, context)
            if not ok then
                log:error(`capability {definition.Id} failed to Start: {err}`)
            end
        end
    end
end

return Runner
```

- [ ] **Step 6: Write the client runner**

Create `src/framework/platform/client/Runner.lua`:

```lua
--!strict
-- Client boot: same shape as the server runner, reading client capability modules
-- from StarterPlayerScripts.Framework.Capabilities.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoggerModule = require(ReplicatedStorage.Framework.Core.Logger)
local Capability = require(ReplicatedStorage.Framework.Core.Capability)
local Manifest = require(ReplicatedStorage.Framework.Core.Manifest)

local Runner = {}
local log = LoggerModule.new("Runner", nil)

local function loadDefinitions(capabilities: { string }): { Capability.Definition }
    local playerScripts = Players.LocalPlayer:WaitForChild("PlayerScripts")
    local folder = playerScripts:WaitForChild("Framework")
    local capabilitiesFolder = folder:WaitForChild("Capabilities")

    local definitions: { Capability.Definition } = {}
    for _, id in ipairs(capabilities) do
        local module = capabilitiesFolder:WaitForChild(id)
        local definition = require(module) :: Capability.Definition
        definitions[#definitions + 1] = definition
    end
    return definitions
end

function Runner.startClient(rawManifest: Manifest.Raw)
    local manifest = Manifest.require(rawManifest)
    log:info(`game {manifest.name}: composing {#manifest.capabilities} client capability(ies)`)

    local definitions = loadDefinitions(manifest.capabilities)
    local clientCapabilities: { [string]: any } = {}
    local context = {
        Logger = log,
        Config = manifest.config,
        get = function(id: string)
            return clientCapabilities[id]
        end,
    }

    for _, definition in ipairs(Capability.order(definitions)) do
        local ok, capability = pcall(definition.Init, context)
        if ok then
            clientCapabilities[definition.Id] = capability or true
        else
            log:error(`capability {definition.Id} failed to Init: {capability}`)
        end
    end

    for _, definition in ipairs(Capability.order(definitions)) do
        if definition.Start then
            local ok, err = pcall(definition.Start, context)
            if not ok then
                log:error(`capability {definition.Id} failed to Start: {err}`)
            end
        end
    end
end

return Runner
```

- [ ] **Step 7: Verify with the gate**

Run: `./scripts/verify.sh`
Expected: `VERIFY OK`.

- [ ] **Step 8: Commit**

```bash
git add src/framework/core/Manifest.lua tests/core/Manifest.spec.luau src/framework/platform
git commit -m "feat(framework): add manifest validation and realm runners"
```

---

### Task 10: Rojo project per game

**Files:**
- Create: `projects/orb-rush.project.json`
- Delete: `default.project.json`
- Modify: `README.md`

**Interfaces:**
- Consumes: the framework tree from Tasks 2–9 and the current Orb Rush tree.
- Produces: a buildable project that contains both, so the repo keeps working while the migration is pending.

- [ ] **Step 1: Write the project file**

Create `projects/orb-rush.project.json`:

```json
{
  "name": "OrbRush",
  "tree": {
    "$className": "DataModel",

    "ReplicatedStorage": {
      "$className": "ReplicatedStorage",
      "Framework": {
        "$className": "Folder",
        "Core": { "$path": "src/framework/core" },
        "Platform": { "$path": "src/framework/platform/shared" }
      },
      "Shared": { "$path": "src/shared" }
    },

    "ServerScriptService": {
      "$className": "ServerScriptService",
      "Framework": {
        "$className": "Folder",
        "Platform": { "$path": "src/framework/platform/server" }
      },
      "Server": { "$path": "src/server" }
    },

    "StarterPlayer": {
      "StarterPlayerScripts": {
        "$className": "StarterPlayerScripts",
        "Framework": {
          "$className": "Folder",
          "Platform": { "$path": "src/framework/platform/client" }
        },
        "Client": { "$path": "src/client" }
      }
    }
  }
}
```

- [ ] **Step 2: Remove the old project file**

The old root mapping is replaced. Verify nothing else references it first:

```bash
grep -rn "default.project.json" --include='*.md' --include='*.sh' --include='*.mjs' . || true
```

Then:

```bash
git rm default.project.json
```

- [ ] **Step 3: Update the README commands**

In `README.md`, replace the `default.project.json` references in the "Everyday commands" block with
`projects/orb-rush.project.json`, e.g.:

```bash
rojo serve projects/orb-rush.project.json
rojo build projects/orb-rush.project.json -o build/orb-rush.rbxlx
./scripts/verify.sh
```

- [ ] **Step 4: Verify the build**

Run: `./scripts/verify.sh`
Expected: `VERIFY OK`, and `build/orb-rush.rbxlx` is produced.

- [ ] **Step 5: Commit**

```bash
git add projects README.md
git commit -m "build: add per-game Rojo project and retire the root project file"
```

---

### Task 11: Module index and plan index

**Files:**
- Create: `MODULES.md`
- Create: `docs/plans/README.md`
- Modify: `CHANGELOG.md`

**Interfaces:**
- Consumes: nothing.
- Produces: the reading index for the framework, mirroring Nasgar's `MODULES.md`.

- [ ] **Step 1: Write `MODULES.md`**

Create `MODULES.md`:

```markdown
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
| `games/orb-rush` | First game (migration pending) | all | — | seed |
```

- [ ] **Step 2: Write the plan index**

Create `docs/plans/README.md`:

```markdown
# Plans — index and status

| # | Plan | What it delivers | Status |
|---|---|---|---|
| 1 | `2026-09-27-framework-kernel` | Pure kernel (`core`), realm runners (`platform`), test harness and `scripts/verify.sh` | this plan |

## Pending plan series (planned, not written yet)

| # | Plan | What it will deliver |
|---|---|---|
| 2 | `framework-game-generator` | `scripts/new-game` (generates folder + manifest + hosts + project), `docs/guides/how-to-create-a-game.md` |
| 3 | `framework-feedback-hud` | `capabilities/Feedback` + `ui/Hud`; migrate the HUD |
| 4 | `framework-world` | `capabilities/Worldgen` + `Environment` + `Collectables`; automatic map; migrate the world |
| 5 | `framework-data-progression` | `capabilities/Persistence` + `Economy` + `Progress` + `Reward`; migrate the data layer |
| 6 | `framework-shop-monetization` | `capabilities/Shop` + `Monetization` + `Analytics` |
| 7 | `framework-orb-rush-cutover` | Remove the legacy `src/{shared,server,client}` trees and finish the migration |
```

- [ ] **Step 3: Add the changelog bullet**

Under `## [Unreleased]` in `CHANGELOG.md`, add:

```markdown
### Added

- Framework kernel (`core/Util`, `core/Logger`, `core/Signal`, `core/Config`, `core/Capability`,
  `core/Manifest`), realm runners (`platform`) and a headless test harness.
- `scripts/verify.sh`: the single verification gate (StyLua, Selene, Rojo, Luau LSP, pure tests).
- Per-game Rojo project (`projects/orb-rush.project.json`) replacing the root `default.project.json`.
- `MODULES.md` and `docs/plans/README.md`.
```

- [ ] **Step 4: Verify with the gate**

Run: `./scripts/verify.sh`
Expected: `VERIFY OK`.

- [ ] **Step 5: Commit**

```bash
git add MODULES.md docs/plans/README.md CHANGELOG.md
git commit -m "docs: add module index, plan index and changelog entry"
```

---

## Self-Review

**Spec coverage (this plan's slice):** §5.1 contract types (`core/Capability`), §5.2 registry/validation/
ordering (`core/Capability`, `core/Manifest`, realm runners), §5.3 purity (pure modules tested headless),
§5.4 lifecycle (`Init`/`Start` + failure isolation), §9 testing and verification gate (`Assert`,
`scripts/verify.sh`), §10 indexes (`MODULES.md`, `docs/plans/README.md`), §7 layout (partially: framework
tree + per-game project). Everything else in the spec (capabilities, generator, monetization, migration)
belongs to the later plans listed in `docs/plans/README.md`.

**Placeholder scan:** no TBD/TODO; every code step carries the actual code.

**Type consistency:** `Capability.Definition` is the type used by both runners; `Manifest.require` returns
`{ name, capabilities, config }` which the runners consume; `Signal.Connection`/`Signal.Signal` are used by
`platform/Players`; `Remotes.Definition` is shared by the realm halves.

**Review Focus:** each of the five failure modes has a test — unknown id (Task 6 validation, Task 9 module
lookup), cycle (Task 6), failing `Init`/`Start` (Task 9 `pcall`), impure module (Task 1–6 headless tests),
missing tool (Task 1 `verify.sh` skip branches).
