# Roblox GameFramework — Endless Collectables Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Close the gap between "the world can be endless" and "the game can be endless": `Worldgen` publishes what it generates (a `built`/`removed` signal plus each chunk's platforms), and `Collectables` learns to place its pickups **on the world** as it streams, instead of only in a fixed disc. Orb Rush then switches to the endless world.

**Architecture:** The world already generates chunks as a pure function of `(seed, cx, cz)`; what was missing is a **public seam** to observe it. `Worldgen/server` gains `platforms(cx, cz)`, a `built` signal and a `removed` signal — in both world modes, so a bounded area is just one plan. `Collectables` gains a **World mode**: it subscribes to `built`, asks the pure `Plan.forPlatform` how many orbs sit on each platform, and destroys them when the chunk goes. The old fixed-disc mode stays for a game that wants it.

**Tech Stack:** Luau (`--!strict`), Rojo, Selene, StyLua, `luau` CLI, the framework from Plans 1–8.

**Spec:** `docs/specs/2026-09-27-roblox-gameframework-design.md` (§5.5 the two world modes, §5.1 capability isolation — a capability reaches another only through its public API, §6 `Collectables`)

## Global Constraints

- `--!strict`; English code/comments/docs; Conventional Commits; 4-space indent; double quotes.
- Pure trees are pure and pass `luau-analyze`; a pure module never `require`s another (inject helpers).
- **Isolation:** `Collectables` may only use `Worldgen`'s **public API** (`ctx.get("Worldgen")`), never its
  internals; `Depends` must list it.
- Numbers live in the spec/config. Server authority: every pickup stays validated by `Claim`.
- Nothing may leak: an orb created for a chunk must be destroyed when that chunk unloads, and every
  subscription a capability opens must be closed when its player leaves.
- Zero cost and zero manual work stay in force.
- **A game's mode switch must stay one config line:** `Worldgen.Mode` picks bounded or infinite, and
  `Collectables.Mode` picks where the pickups live; the two are independent.

## Review Focus

Failure modes this plan's logic will meet and no happy-path run covers (each gets a test in the owning task):

1. **A pickup placed off its platform** → the pure rule keeps every orb inside the platform it belongs to,
   so nothing floats unreachable over the void (Task 1).
2. **Two identical platforms** → the same platform always yields the same orbs, so a re-entered chunk is
   the same world (Task 1).
3. **A chunk unloading with orbs still on it** → every orb of that chunk is destroyed with it, so an endless
   game does not accumulate Instances (Task 2).
4. **A player leaving** → their subscriptions and their pickups are gone, not left behind (Task 2).
5. **A bounded game switching modes** → bounded and infinite both publish plans, so `Collectables` needs no
   special case and a game's mode is still one line (Task 2).

---

## File Structure

| Path | Responsibility |
|---|---|
| `src/framework/capabilities/Worldgen/server/init.lua` | Publishes `platforms(cx, cz)`, a `built` signal and a `removed` signal, in both modes. |
| `src/framework/capabilities/Collectables/shared/Plan.lua` | Gains `Plan.forPlatform(...)`: the orbs that sit on one platform. |
| `src/framework/capabilities/Collectables/shared/init.lua` | Adds `Worldgen` to `Depends`. |
| `src/framework/capabilities/Collectables/server/init.lua` | Two modes: `World` (follow the generated world) and `Disc` (the old fixed ring). |
| `src/games/orb-rush/shared/Game.lua` | Switches Orb Rush to the endless world. |
| `tests/capabilities/CollectablesPlatform.spec.luau` | The pure coverage. |
| `docs/plans/README.md`, `MODULES.md`, `CHANGELOG.md`, the guides | Index and docs. |

---

### Task 1: `Collectables/shared/Plan.forPlatform` (pure)

**Files:** modify `src/framework/capabilities/Collectables/shared/Plan.lua`; test
`tests/capabilities/CollectablesPlatform.spec.luau`.

**Interfaces:** `Plan.forPlatform(spec: any, seed: number, index: number, platform: { X, Y, Z, Radius, Height }, helpers): { { OffsetX: number, OffsetY: number, OffsetZ: number, Rare: boolean, Value: number } }`
— offsets are relative to the platform's centre, and every orb sits within `Radius * 0.75` of it and above
its top face.

- [ ] **Step 1: Write the failing test** — create `tests/capabilities/CollectablesPlatform.spec.luau`:

```lua
--!strict
-- Run headless: luau tests/capabilities/CollectablesPlatform.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Plan = require("../../src/framework/capabilities/Collectables/shared/Plan")
local Util = require("../../src/framework/core/Util")

local HELPERS: Plan.Helpers = { hash = Util.hash, rng = Util.rng }
local SPEC = { PerPlatform = { 2, 4 }, RareChance = 0.25, CommonValue = 1, RareValue = 5 }

local platform = { X = 100, Y = 40, Z = -200, Radius = 20, Height = 6 }

-- The same platform always yields the same orbs, so a re-entered chunk is the same world.
local first = Plan.forPlatform(SPEC, 20260927, 3, platform, HELPERS)
local again = Plan.forPlatform(SPEC, 20260927, 3, platform, HELPERS)
Assert.equal(#first, #again, "the count is stable")
for index, orb in ipairs(first) do
    Assert.equal(orb.OffsetX, again[index].OffsetX, `orb {index} x is stable`)
    Assert.equal(orb.Rare, again[index].Rare, `orb {index} rarity is stable`)
end

-- A different platform differs, and the count respects the spec.
Assert.isTrue(#first >= SPEC.PerPlatform[1] and #first <= SPEC.PerPlatform[2], "the count respects the spec")
local other = Plan.forPlatform(SPEC, 20260927, 4, platform, HELPERS)
Assert.isTrue(#first ~= #other or first[1].OffsetX ~= other[1].OffsetX, "a different index differs")

-- Every orb stays on its platform, above the top face, so nothing floats unreachable.
for index, orb in ipairs(first) do
    local distance = math.sqrt(orb.OffsetX * orb.OffsetX + orb.OffsetZ * orb.OffsetZ)
    Assert.isTrue(distance <= platform.Radius * 0.75, `orb {index} is within the platform`)
    Assert.isTrue(orb.OffsetY > platform.Height / 2, `orb {index} floats above the platform`)
    if orb.Rare then
        Assert.equal(orb.Value, SPEC.RareValue, `rare orb {index} is worth the rare value`)
    else
        Assert.equal(orb.Value, SPEC.CommonValue, `common orb {index} is worth the common value`)
    end
end

-- A platform with a zero radius is refused rather than producing impossible offsets.
local function rejects(value: any): boolean
    local ok = pcall(function()
        Plan.forPlatform(SPEC, 1, 1, value, HELPERS)
    end)
    return not ok
end

Assert.isTrue(rejects({ X = 0, Y = 0, Z = 0, Radius = 0, Height = 4 }), "a zero radius is refused")
Assert.isTrue(rejects(nil), "a missing platform is refused")

print("Collectables/Platform tests passed")
```

- [ ] **Step 2: Run it and verify it fails.**

- [ ] **Step 3: Implement.** Add to `src/framework/capabilities/Collectables/shared/Plan.lua`:

```lua
export type Placement = {
    OffsetX: number,
    OffsetY: number,
    OffsetZ: number,
    Rare: boolean,
    Value: number,
}

export type Platform = {
    X: number,
    Y: number,
    Z: number,
    Radius: number,
    Height: number,
}

-- The pickups that sit on one platform of the generated world. Pure, so the same
-- platform (and seed) always yields the same orbs, whichever chunk they are in.
function Plan.forPlatform(spec: any, seed: number, index: number, platform: Platform, helpers: Helpers): { Placement }
    if type(platform) ~= "table" or type(platform.Radius) ~= "number" or platform.Radius <= 0 then
        error("a platform needs a positive radius", 2)
    end
    local configured = if type(spec) == "table" then spec else {}
    local range = configured.PerPlatform
    local minimum = 2
    local maximum = 4
    if type(range) == "table" then
        minimum = number(range[1], minimum, "PerPlatform[1]", 1, 64)
        maximum = number(range[2], maximum, "PerPlatform[2]", 1, 64)
        if minimum > maximum then
            error("PerPlatform[1] must not be above PerPlatform[2]", 2)
        end
    end
    local rareChance = number(configured.RareChance, DEFAULTS.RareChance, "RareChance", 0, 1)
    local commonValue = number(configured.CommonValue, DEFAULTS.CommonValue, "CommonValue", 0, 1000000)
    local rareValue = number(configured.RareValue, DEFAULTS.RareValue, "RareValue", 0, 1000000)

    local random = helpers.rng(helpers.hash(seed, index, math.floor(platform.X + platform.Z)))
    local count = math.floor(minimum + random() * (maximum - minimum + 1))
    local placements: { Placement } = {}
    for _ = 1, count do
        local angle = random() * math.pi * 2
        local distance = math.sqrt(random()) * platform.Radius * 0.75
        local rare = random() < rareChance
        table.insert(placements, {
            OffsetX = math.cos(angle) * distance,
            OffsetY = platform.Height / 2 + 2.5,
            OffsetZ = math.sin(angle) * distance,
            Rare = rare,
            Value = if rare then rareValue else commonValue,
        })
    end
    return placements
end
```

- [ ] **Step 4: Run the test** — PASS.
- [ ] **Step 5: Run the gate and commit** —
  `git add src/framework/capabilities/Collectables/shared tests/capabilities/CollectablesPlatform.spec.luau && git commit -m "feat(collectables): place pickups on a generated platform"`

---

### Task 2: `Worldgen` publishes its world, and `Collectables` follows it

**Files:** modify `src/framework/capabilities/Worldgen/server/init.lua`,
`src/framework/capabilities/Collectables/{shared/init.lua,server/init.lua}`.

**Interfaces:**
- `Worldgen`'s `Init` returns, in addition to what it did:
  - `platforms(cx, cz) -> { Layout.Platform }` — the platforms of a chunk, computed without building it
    (infinite mode) or the area's islands (bounded mode);
  - `mode` — `"Infinite"` or `"Bounded"`;
  - `built: Signal` firing `(cx, cz, platforms)` when a chunk (or the bounded area) is ready;
  - `removed: Signal` firing `(cx, cz)` when a chunk goes.
- `Collectables`'s config gains `Mode` (`"World"`, the default, or `"Disc"`), and it declares
  `Depends = { "Economy", "Progress", "Worldgen" }`.

This binds Roblox, so it has **no Luau unit test**; it is verified by the gate, by Task 3's endless run and
by the reviewer.

- [ ] **Step 1: Publish the world from `Worldgen`.** In `Worldgen/server/init.lua`, keep a `built` and a
  `removed` Signal, return `platforms` and fire the signals:

```lua
    local built = Signal.new()
    local removed = Signal.new()

    local function platformsOf(cx: number, cz: number): { Layout.Platform }
        if mode == "Bounded" then
            return areaIslands
        end
        return Layout.chunk(spec, SEED, cx, cz, HELPERS).Platforms
    end
```

  In `buildChunk`, after the folder exists: `built:fire(cx, cz, plan.Platforms)`. In the sweep's unload
  branch, before `folder:Destroy()`: `removed:fire(cx, cz)`. In the bounded mode, `Init` fires
  `built:fire(0, 0, areaIslands)` once the area is built. Return `{ mode = mode, platforms = platformsOf,
  built = built, removed = removed, chunks = chunks }`.

- [ ] **Step 2: Give `Collectables` a World mode.** In `Collectables/shared/init.lua`:

```lua
return { Id = "Collectables", Depends = { "Economy", "Progress", "Worldgen" }, Priority = 0 }
```

  In `Collectables/server/init.lua`, keep the current fixed-disc path as `Mode = "Disc"` and add the default
  world path:

```lua
    local mode = if type(settings.Mode) == "string" then settings.Mode else "World"
    if mode == "World" then
        local worldgen = ctx.get("Worldgen")
        local byChunk: { [string]: { Record } } = {}

        local function spawnFor(cx: number, cz: number, platforms: { any })
            local records: { Record } = {}
            for index, platform in ipairs(platforms) do
                for position, placement in ipairs(Plan.forPlatform(settings, SEED, index, platform, HELPERS)) do
                    records[#records + 1] = makeOrb({
                        X = platform.X + placement.OffsetX,
                        Y = platform.Y + placement.OffsetY,
                        Z = platform.Z + placement.OffsetZ,
                        Value = placement.Value,
                        Rare = placement.Rare,
                        Name = `Orb{cx}_{cz}_{index}_{position}`,
                    })
                end
            end
            byChunk[Chunks.key(cx, cz)] = records
        end

        worldgen.built:connect(function(cx: number, cz: number, platforms: { any })
            spawnFor(cx, cz, platforms)
        end)
        worldgen.removed:connect(function(cx: number, cz: number)
            local records = byChunk[Chunks.key(cx, cz)]
            if records then
                for _, record in ipairs(records) do
                    record.part:Destroy()
                end
                byChunk[Chunks.key(cx, cz)] = nil
            end
        end)
    end
```

  Extract the orb construction the current `Init` already does into a local `makeOrb(where)` used by both
  modes, so the two paths share one implementation and `Claim` still guards every pickup.

- [ ] **Step 3: Run the gate** (read its **exit code**) and commit —
  `git add src/framework/capabilities/Worldgen src/framework/capabilities/Collectables && git commit -m "feat(collectables): follow the generated world instead of a fixed ring"`

---

### Task 3: Orb Rush goes endless

**Files:** modify `src/games/orb-rush/shared/Game.lua`; modify `docs/plans/README.md`, `MODULES.md`,
`CHANGELOG.md`, `docs/guides/how-to-create-a-game.md`.

- [ ] **Step 1: Switch the game.** In `src/games/orb-rush/shared/Game.lua`, set the world to the endless mode
  and the pickups to follow it:

```lua
        Worldgen = {
            Mode = "Infinite",
            ChunkSize = 256,
            ViewChunks = 2,
            PlatformsMin = 1,
            PlatformsMax = 3,
        },

        Collectables = {
            Mode = "World",
            PerPlatform = { 2, 4 },
            RareChance = 0.15,
            CommonValue = 1,
            RareValue = 5,
            RespawnSeconds = 6,
        },
```

  Remove the keys the bounded mode used (`MapRadius`, `IslandCount`, `IslandDistance`, `CentralRadius`,
  `CentralHeight`, `Count`, `Height`) — they are not read in the new modes, and a config key nobody reads is
  a lie.

- [ ] **Step 2: Build it and run the gate.**

```bash
<rojo> build projects/orb-rush.project.json -o build/orb-rush.rbxlx
./scripts/verify.sh     # read the exit code
```

Expected: both green. `Worldgen` must be listed in the game's manifest before `Collectables` resolves its
dependency — the boot order comes from `Depends`, so the manifest order does not matter, but the capability
must be there.

- [ ] **Step 3: Update the docs.** `docs/plans/README.md` (Plan 9 done + notes), `MODULES.md`
  (`Collectables` now depends on `Worldgen`), `CHANGELOG.md`, and
  `docs/guides/how-to-create-a-game.md` (the world/pickup mode pair, and that an endless game is those two
  lines).

- [ ] **Step 4: Commit** —
  `git add -A && git commit -m "feat(orb-rush): play in the endless procedural world"`

---

## Self-Review

**Spec coverage:** §5.5 (both world modes, and an endless game is now genuinely reachable), §5.1 (isolation:
`Collectables` uses `Worldgen`'s public API and declares the dependency), §6 (`Collectables`), §12
(performance: pickups live and die with their chunk). This plan exists because the eight-plan series left
this seam open: the world could stream but nothing could live in it.

**Placeholder scan:** no TBD/TODO. Task 2 extracts the existing orb construction into `makeOrb`; the step
says so explicitly, because duplicating the orb builder between the two modes is the easy mistake here.

**Type consistency:** `Plan.forPlatform` takes the same `Helpers` shape as `Plan.generate` (so the same
injection rule holds) and returns `Placement`, consumed by the server; `Worldgen`'s `platforms`/`built`
shapes match what `Collectables` subscribes to; both use `Layout.Platform`.

**Review Focus:** an orb off its platform and a stable placement (Task 1), a chunk unloading its orbs and a
player leaving clean (Task 2), and a game flipping modes with no special case (Task 2 and Task 3).
