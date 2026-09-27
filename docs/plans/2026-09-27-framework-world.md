# Roblox GameFramework — Procedural World Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Make the world **procedural**: `capabilities/Worldgen` generates it from a seed in two modes — **infinite** (chunks streamed around the players, so the game has no edge) and **bounded** (one fixed area) — and `capabilities/Environment` sets lighting, atmosphere, post-processing and the day/night cycle. Nothing is placed by hand.

**Architecture:** The world is a **pure function of a seed**, split from its application. `Worldgen/shared/Chunks.lua` says which chunks exist around a position; `Worldgen/shared/Layout.lua` turns `(seed, cx, cz)` into a chunk's content (platforms, trees, the guaranteed spawn platform) and, in bounded mode, into one fixed area. Both are pure and headlessly tested. `Worldgen/server/init.lua` only turns a plan into anchored Instances: infinite mode keeps the chunks around the players built within a per-tick budget and unloads the rest. `Environment` is pure maths plus a `Lighting` application.

**Tech Stack:** Luau (`--!strict`), Rojo, Selene, StyLua, `luau` CLI for headless tests, the framework from Plans 1–3.

**Spec:** `docs/specs/2026-09-27-roblox-gameframework-design.md` (§5.5 world modes — infinite vs bounded; §6 catalog — `Worldgen`, `Environment`; §3.9 zero manual work)

## Global Constraints

- `--!strict`; English code/comments/docs; Conventional Commits; 4-space indent; double quotes.
- Pure trees (`src/framework/core`, `src/framework/platform/shared`, `src/framework/capabilities/*/shared`)
  must not touch the Roblox API and must pass `luau-analyze`.
- **Pure modules never `require` each other.** Roblox resolves `require` by instance path and the headless
  `luau` CLI by relative path; a shared helper that both must use is **injected** as a parameter (see Task 3).
- A capability folder has a mandatory `shared/init.lua` descriptor (`Id`, `Depends`, `Priority`) plus
  optional `server/` and `client/` parts (Plan 3).
- Numbers (chunk size, view distance, radii, counts, day length, colours) live in the spec/config.
- **Generation is a pure function of the seed and the coordinates**: chunk content never depends on the
  order chunks were built in nor on neighbouring chunks. That is what makes an endless world reproducible.
- The world has **no hard bound** in infinite mode: negative and very large coordinates must work.
- Everything generated is anchored; the chunk manager unloads what is no longer near a player, and the
  **spawn chunk is guaranteed walkable**, so a joining player never falls.
- Do not touch the legacy Orb Rush code or `projects/orb-rush.project.json`; the world migration is the
  cutover (Plan 7).
- `Collectables` is **not** in this plan: it moves to Plan 5 with `Economy`/`Reward`.

## Review Focus

Failure modes this plan's logic will meet and no happy-path run covers (each gets a test in the owning task):

1. **The same chunk reached in two different visit orders** → identical content, so streaming order can
   never change the world (Task 3).
2. **A world with no edge** → negative and very large chunk coordinates produce valid content instead of
   erroring or clamping (Task 3).
3. **The chunk a player spawns in** → always contains a walkable platform and a spawn point, so a joining
   player never falls into the void (Task 3).
4. **A chunk's content leaking outside its own bounds** → every platform sits inside its chunk (Task 3).
5. **Shared randomness** → the same seed replays the same sequence, and two different `(seed, chunk)`
   pairs do not collide in practice (Task 1).

---

## File Structure

| Path | Responsibility |
|---|---|
| `src/framework/core/Util.lua` | Gains `Util.rng(seed)` and `Util.hash(seed, a, b)`. |
| `src/framework/capabilities/Environment/shared/{init,Spec,DayCycle}.lua` | Descriptor, pure lighting spec, pure cycle maths. |
| `src/framework/capabilities/Environment/server/init.lua` | Applies the spec to `Lighting` and drives the cycle. |
| `src/framework/capabilities/Worldgen/shared/{init,Chunks,Layout}.lua` | Descriptor, pure chunk coordinates, pure chunk/bounded layout. |
| `src/framework/capabilities/Worldgen/server/init.lua` | Builds and unloads chunks (infinite) or builds the area once (bounded). |
| `tests/core/Util.spec.luau`, `tests/capabilities/Environment*.spec.luau`, `tests/capabilities/Worldgen*.spec.luau` | Pure coverage. |
| `tests/scripts/world-composes.spec.sh` | Generates a game composing both and builds it. |
| `scripts/verify.sh`, `MODULES.md`, `docs/plans/README.md`, `CHANGELOG.md` | Gate and index. |

---

### Task 1: `core/Util.rng` and `core/Util.hash`

**Files:** Modify `src/framework/core/Util.lua`; test `tests/core/Util.spec.luau`.

**Interfaces:**
- Produces `Util.rng(seed: number): () -> number` (values in `[0, 1)`);
  `Util.hash(seed: number, a: number, b: number): number` (a positive per-chunk seed).

- [ ] **Step 1: Write the failing test** — append to `tests/core/Util.spec.luau`:

```lua
-- Util.rng is deterministic: the same seed replays the same sequence.
local first = Util.rng(1234)
local second = Util.rng(1234)
local third = Util.rng(99)

local firstRun: { number } = {}
for index = 1, 5 do
    firstRun[index] = first()
end
for index = 1, 5 do
    Assert.equal(second(), firstRun[index], `seed 1234 replays value {index}`)
end
Assert.isTrue(third() ~= firstRun[1], "a different seed gives a different sequence")

local ranged = Util.rng(7)
for index = 1, 200 do
    local value = ranged()
    Assert.isTrue(value >= 0 and value < 1, `rng value {index} is in [0, 1)`)
end

local zero = Util.rng(0)
local zeroFirst = zero()
Assert.isTrue(zeroFirst >= 0 and zeroFirst < 1, "seed 0 still produces values")
Assert.isTrue(zero() ~= zeroFirst, "seed 0 does not get stuck")

-- Util.hash derives a per-chunk seed: stable, positive and coordinate-sensitive.
Assert.equal(Util.hash(20260927, 3, -7), Util.hash(20260927, 3, -7), "the same inputs hash the same")
Assert.isTrue(Util.hash(20260927, 3, -7) ~= Util.hash(20260927, -7, 3), "the coordinates are not symmetric")
Assert.isTrue(Util.hash(20260927, 4, -7) ~= Util.hash(20260927, 3, -7), "a neighbour hashes differently")
Assert.isTrue(Util.hash(20260927, 1000000, -1000000) > 0, "far coordinates still hash positive")
Assert.isTrue(Util.hash(1, 0, 0) ~= Util.hash(2, 0, 0), "the world seed matters")

local left = Util.rng(Util.hash(20260927, 0, 0))()
local right = Util.rng(Util.hash(20260927, 1, 0))()
Assert.isTrue(left ~= right, "neighbouring chunks do not start from the same value")

print("core/Util tests passed")
```

- [ ] **Step 2: Run it and verify it fails** — `luau tests/core/Util.spec.luau` → FAIL (`attempt to call a nil value`).

- [ ] **Step 3: Implement** — append to `src/framework/core/Util.lua`:

```lua
-- A pure Park–Miller generator: deterministic for a seed, values in [0, 1).
-- Used to build a chunk from a seed so the same seed always gives the same world.
function Util.rng(seed: number): () -> number
    local modulus = 2147483647
    local state = math.floor(seed) % modulus
    if state <= 0 then
        state += modulus - 1
    end
    return function(): number
        state = (state * 16807) % modulus
        return (state - 1) / (modulus - 1)
    end
end

-- A pure integer hash: turns a world seed and a pair of coordinates into a
-- per-chunk seed. The multipliers stay small enough to be exact in doubles, so
-- the result is identical on every machine.
function Util.hash(seed: number, a: number, b: number): number
    local modulus = 2147483647
    local value = math.floor(seed) % modulus
    value = (value * 48271 + math.floor(a) * 7919 + math.floor(b) * 104729) % modulus
    value = (value * 48271 + 1) % modulus
    if value <= 0 then
        value += modulus - 1
    end
    return value
end
```

- [ ] **Step 4: Run it** — `luau tests/core/Util.spec.luau` → PASS (`core/Util tests passed`).

- [ ] **Step 5: Commit** — `git add src/framework/core/Util.lua tests/core/Util.spec.luau && git commit -m "feat(framework): add a pure seeded rng and per-chunk hash"`

---

### Task 2: `capabilities/Environment` (pure spec + day cycle)

**Files:** create `src/framework/capabilities/Environment/shared/{init,Spec,DayCycle}.lua`; tests
`tests/capabilities/EnvironmentSpec.spec.luau`, `tests/capabilities/EnvironmentDayCycle.spec.luau`.

**Interfaces:** `Spec.normalise(config: any): Spec` (day length, day/night ambient, atmosphere, density,
bloom, correction); `DayCycle.phase(elapsed, dayLengthSeconds): { clockTime: number, nightness: number }`;
`DayCycle.mix(from, to, alpha): number`.

- [ ] **Step 1: Write the failing tests** — create `tests/capabilities/EnvironmentSpec.spec.luau`:

```lua
--!strict
-- Run headless: luau tests/capabilities/EnvironmentSpec.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Spec = require("../../src/framework/capabilities/Environment/shared/Spec")

local defaults = Spec.normalise(nil)
Assert.equal(defaults.DayLengthSeconds, 240, "a default day length")
Assert.equal(#defaults.Day.Ambient, 3, "day ambient is an rgb triple")
Assert.isTrue(defaults.Night.Density > defaults.Day.Density, "night is hazier by default")

local configured = Spec.normalise({
    Environment = {
        DayLengthSeconds = 600,
        Day = { Ambient = { 10, 20, 30 } },
        Night = { Density = 0.5 },
    },
})
Assert.equal(configured.DayLengthSeconds, 600, "configured day length wins")
Assert.equal(configured.Day.Ambient[2], 20, "configured day ambient wins")
Assert.equal(configured.Night.Density, 0.5, "configured night density wins")
Assert.equal(configured.Night.Ambient[1], defaults.Night.Ambient[1], "unset night ambient keeps its default")

local function rejects(value: any): boolean
    local ok = pcall(function()
        Spec.normalise(value)
    end)
    return not ok
end

Assert.isTrue(rejects({ Environment = { DayLengthSeconds = 0 } }), "a zero day length is rejected")
Assert.isTrue(rejects({ Environment = { DayLengthSeconds = -5 } }), "a negative day length is rejected")
Assert.isTrue(rejects({ Environment = { Day = { Ambient = { 1, 2 } } } }), "an ambient needs three channels")
Assert.isTrue(rejects({ Environment = { Night = { Density = 2 } } }), "density must be 0..1")

print("Environment/Spec tests passed")
```

and `tests/capabilities/EnvironmentDayCycle.spec.luau`:

```lua
--!strict
-- Run headless: luau tests/capabilities/EnvironmentDayCycle.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local DayCycle = require("../../src/framework/capabilities/Environment/shared/DayCycle")

local noon = DayCycle.phase(0, 240)
Assert.equal(noon.clockTime, 12, "the cycle starts at noon")
Assert.equal(noon.nightness, 0, "noon is fully day")

local midnight = DayCycle.phase(120, 240)
Assert.equal(midnight.clockTime, 0, "half a day later is midnight")
Assert.isTrue(math.abs(midnight.nightness - 1) < 0.0001, "midnight is fully night")

local evening = DayCycle.phase(60, 240)
Assert.equal(evening.clockTime, 18, "a quarter of a day later is 18:00")
Assert.isTrue(evening.nightness > 0.4 and evening.nightness < 0.6, "dusk sits in the middle")

local wrapped = DayCycle.phase(480, 240)
Assert.isTrue(math.abs(wrapped.clockTime - 12) < 0.0001, "two days later is noon again")

Assert.equal(DayCycle.mix(10, 20, 0.5), 15, "mix at half")
Assert.equal(DayCycle.mix(10, 20, -1), 10, "mix clamps below")
Assert.equal(DayCycle.mix(10, 20, 2), 20, "mix clamps above")

local function rejects(dayLength: number): boolean
    local ok = pcall(function()
        DayCycle.phase(0, dayLength)
    end)
    return not ok
end

Assert.isTrue(rejects(0), "a zero day length is rejected")
Assert.isTrue(rejects(-1), "a negative day length is rejected")

print("Environment/DayCycle tests passed")
```

- [ ] **Step 2: Run them and verify they fail** — both modules do not exist.

- [ ] **Step 3: Implement.** Create `src/framework/capabilities/Environment/shared/init.lua`:

```lua
--!strict
-- Environment's descriptor: identity and composition facts for every realm.

return {
    Id = "Environment",
    Depends = {},
    Priority = 0,
}
```

Create `src/framework/capabilities/Environment/shared/Spec.lua`:

```lua
--!strict
-- Pure lighting spec: day/night ambient and atmosphere, post-processing and the
-- length of a day. No Roblox API: colours are { r, g, b } triples.

local Spec = {}

export type Palette = {
    ClockTime: number,
    Ambient: { number },
    Atmosphere: { number },
    Density: number,
}

export type Spec = {
    DayLengthSeconds: number,
    Day: Palette,
    Night: Palette,
    Bloom: number,
    Correction: { Brightness: number, Contrast: number, Saturation: number },
}

local DEFAULTS: Spec = {
    DayLengthSeconds = 240,
    Day = { ClockTime = 12, Ambient = { 128, 128, 128 }, Atmosphere = { 199, 216, 255 }, Density = 0.30 },
    Night = { ClockTime = 0, Ambient = { 24, 28, 48 }, Atmosphere = { 12, 16, 34 }, Density = 0.44 },
    Bloom = 0.6,
    Correction = { Brightness = 0, Contrast = 0.05, Saturation = 0.12 },
}

local function channels(value: any, fallback: { number }, label: string): { number }
    if value == nil then
        return table.clone(fallback)
    end
    if type(value) ~= "table" or #value ~= 3 then
        error(`{label} must be three channels`, 3)
    end
    for index = 1, 3 do
        local channel = value[index]
        if type(channel) ~= "number" or channel < 0 or channel > 255 then
            error(`{label} channels must be numbers between 0 and 255`, 3)
        end
    end
    return { value[1], value[2], value[3] }
end

local function number(value: any, fallback: number, label: string, minimum: number, maximum: number): number
    if value == nil then
        return fallback
    end
    if type(value) ~= "number" or value < minimum or value > maximum then
        error(`{label} must be a number between {minimum} and {maximum}`, 3)
    end
    return value
end

local function palette(configured: any, fallback: Palette, label: string): Palette
    if configured == nil then
        return fallback
    end
    if type(configured) ~= "table" then
        error(`{label} must be a table`, 3)
    end
    return {
        ClockTime = number(configured.ClockTime, fallback.ClockTime, `{label}.ClockTime`, 0, 24),
        Ambient = channels(configured.Ambient, fallback.Ambient, `{label}.Ambient`),
        Atmosphere = channels(configured.Atmosphere, fallback.Atmosphere, `{label}.Atmosphere`),
        Density = number(configured.Density, fallback.Density, `{label}.Density`, 0, 1),
    }
end

function Spec.normalise(config: any): Spec
    local configured = if type(config) == "table" then config.Environment else nil
    if configured == nil then
        configured = {}
    elseif type(configured) ~= "table" then
        error("config.Environment must be a table", 2)
    end

    local correction = configured.Correction
    if correction == nil then
        correction = {}
    elseif type(correction) ~= "table" then
        error("Correction must be a table", 2)
    end

    return {
        DayLengthSeconds = number(
            configured.DayLengthSeconds,
            DEFAULTS.DayLengthSeconds,
            "DayLengthSeconds",
            1,
            86400
        ),
        Day = palette(configured.Day, DEFAULTS.Day, "Day"),
        Night = palette(configured.Night, DEFAULTS.Night, "Night"),
        Bloom = number(configured.Bloom, DEFAULTS.Bloom, "Bloom", 0, 10),
        Correction = {
            Brightness = number(correction.Brightness, DEFAULTS.Correction.Brightness, "Brightness", -1, 1),
            Contrast = number(correction.Contrast, DEFAULTS.Correction.Contrast, "Contrast", -1, 1),
            Saturation = number(correction.Saturation, DEFAULTS.Correction.Saturation, "Saturation", -1, 1),
        },
    }
end

return Spec
```

Create `src/framework/capabilities/Environment/shared/DayCycle.lua`:

```lua
--!strict
-- Pure day/night cycle maths. No Roblox API.

local DayCycle = {}

export type Phase = {
    clockTime: number,
    nightness: number,
}

-- `elapsed` seconds into a cycle of `dayLengthSeconds`. The cycle starts at noon
-- (nightness 0) and is fully night half a day later (nightness 1).
function DayCycle.phase(elapsed: number, dayLengthSeconds: number): Phase
    if dayLengthSeconds <= 0 then
        error("day length must be positive", 2)
    end
    local progress = (elapsed % dayLengthSeconds) / dayLengthSeconds
    local clockTime = (12 + progress * 24) % 24
    local nightness = (1 - math.cos(progress * math.pi * 2)) / 2
    return { clockTime = clockTime, nightness = nightness }
end

-- Linear interpolation with a clamped alpha.
function DayCycle.mix(from: number, to: number, alpha: number): number
    local clamped = math.clamp(alpha, 0, 1)
    return from + (to - from) * clamped
end

return DayCycle
```

- [ ] **Step 4: Run them** — both PASS.
- [ ] **Step 5: Commit** — `git add src/framework/capabilities/Environment/shared tests/capabilities/Environment*.spec.luau && git commit -m "feat(environment): add the pure lighting spec and day cycle"`

---

### Task 3: `capabilities/Worldgen/shared` (pure chunks and layout)

**Files:** create `src/framework/capabilities/Worldgen/shared/{init,Chunks,Layout}.lua`; tests
`tests/capabilities/WorldgenChunks.spec.luau`, `tests/capabilities/WorldgenLayout.spec.luau`.

**Interfaces:**
- `Chunks.of(x, z, chunkSize): { X: number, Z: number }`; `Chunks.around(cx, cz, viewChunks): { {X,Z} }`;
  `Chunks.key(cx, cz): string`.
- `Layout.mode(spec): "Infinite" | "Bounded"`.
- `Layout.chunk(spec, seed, cx, cz, helpers): ChunkPlan` and `Layout.bounded(spec, seed, helpers): Area`,
  where the pure module takes its shared helpers by injection:

```lua
export type Helpers = {
    hash: (seed: number, a: number, b: number) -> number,
    rng: (seed: number) -> () -> number,
    key: (cx: number, cz: number) -> string,
}
```

`ChunkPlan = { Key: string, X: number, Z: number, Seed: number, Platforms: { Platform }, Spawn: { X: number, Y: number, Z: number }? }`,
`Platform = { X, Y, Z, Radius, Height, Trees }`,
`Area = { Seed: number, Spawn: { X, Y, Z }, Central: { Radius, Height }, Islands: { Platform } }`.

- [ ] **Step 1: Write the failing tests** — create `tests/capabilities/WorldgenChunks.spec.luau`:

```lua
--!strict
-- Run headless: luau tests/capabilities/WorldgenChunks.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Chunks = require("../../src/framework/capabilities/Worldgen/shared/Chunks")

Assert.equal(Chunks.of(0, 0, 256).X, 0, "the origin is chunk 0")
Assert.equal(Chunks.of(255, 255, 256).X, 0, "the last stud of chunk 0 stays in chunk 0")
Assert.equal(Chunks.of(256, 256, 256).X, 1, "the first stud of chunk 1 is chunk 1")
Assert.equal(Chunks.of(-1, -1, 256).X, -1, "a negative position is the chunk before the origin")
Assert.equal(Chunks.of(-257, 0, 256).X, -2, "far negative positions keep counting down")

local view = Chunks.around(0, 0, 2)
Assert.equal(#view, 25, "a view distance of 2 is a 5x5 square")
local seen: { [string]: boolean } = {}
local hasCentre = false
for _, coord in ipairs(view) do
    local key = Chunks.key(coord.X, coord.Z)
    Assert.isTrue(seen[key] == nil, `{key} appears once`)
    seen[key] = true
    if coord.X == 0 and coord.Z == 0 then
        hasCentre = true
    end
end
Assert.isTrue(hasCentre, "the square contains the centre chunk")
Assert.isTrue(seen[Chunks.key(-2, 2)] == true, "the square reaches the far corner")
Assert.isTrue(seen[Chunks.key(3, 0)] == nil, "the square does not overshoot")

local far = Chunks.of(1000000, -1000000, 256)
Assert.isTrue(far.X > 0 and far.Z < 0, "far coordinates keep their sign")

print("Worldgen/Chunks tests passed")
```

and `tests/capabilities/WorldgenLayout.spec.luau`:

```lua
--!strict
-- Run headless: luau tests/capabilities/WorldgenLayout.spec.luau
-- `Layout` is pure, so it takes its helpers by injection and the test builds them
-- from relative requires (which the headless CLI resolves).

local Assert = require("../../src/test/testkit/Assert")
local Layout = require("../../src/framework/capabilities/Worldgen/shared/Layout")
local Chunks = require("../../src/framework/capabilities/Worldgen/shared/Chunks")
local Util = require("../../src/framework/core/Util")

local HELPERS: Layout.Helpers = { hash = Util.hash, rng = Util.rng, key = Chunks.key }

local SPEC = {
    Mode = "Infinite",
    ChunkSize = 256,
    PlatformsMin = 1,
    PlatformsMax = 3,
    PlatformMinRadius = 12,
    PlatformMaxRadius = 24,
    TreeMin = 2,
    TreeMax = 6,
}

-- A chunk is a pure function of (seed, cx, cz): the same chunk is identical
-- however it is reached.
local first = Layout.chunk(SPEC, 20260927, 3, -7, HELPERS)
local again = Layout.chunk(SPEC, 20260927, 3, -7, HELPERS)
Assert.equal(first.Key, again.Key, "the key is stable")
Assert.equal(#first.Platforms, #again.Platforms, "the platform count is stable")
for index, platform in ipairs(first.Platforms) do
    Assert.equal(platform.X, again.Platforms[index].X, `platform {index} x is stable`)
    Assert.equal(platform.Z, again.Platforms[index].Z, `platform {index} z is stable`)
    Assert.equal(platform.Trees, again.Platforms[index].Trees, `platform {index} trees are stable`)
end

-- Visiting neighbouring chunks in either order gives the same result.
local leftFirst = Layout.chunk(SPEC, 20260927, 1, 0, HELPERS)
Layout.chunk(SPEC, 20260927, 2, 0, HELPERS)
local leftSecond = Layout.chunk(SPEC, 20260927, 1, 0, HELPERS)
Assert.equal(leftFirst.Platforms[1].X, leftSecond.Platforms[1].X, "order of visits does not matter")

-- A different chunk differs.
local other = Layout.chunk(SPEC, 20260927, 4, -7, HELPERS)
Assert.isTrue(
    #other.Platforms ~= #first.Platforms or other.Platforms[1].X ~= first.Platforms[1].X,
    "a neighbour chunk has different content"
)

-- The world has no edge.
for _, coord in ipairs({ { -100000, 99999 }, { 0, 0 }, { 50000, -50000 } }) do
    local plan = Layout.chunk(SPEC, 20260927, coord[1], coord[2], HELPERS)
    Assert.equal(plan.X, coord[1], "the plan keeps the chunk coordinate")
    Assert.isTrue(#plan.Platforms >= 1, "every chunk has at least one platform")
end

-- Every platform stays inside its own chunk and respects the spec.
local originX = 3 * SPEC.ChunkSize
local originZ = -7 * SPEC.ChunkSize
for index, platform in ipairs(first.Platforms) do
    Assert.isTrue(platform.X >= originX and platform.X < originX + SPEC.ChunkSize, `platform {index} x is inside`)
    Assert.isTrue(platform.Z >= originZ and platform.Z < originZ + SPEC.ChunkSize, `platform {index} z is inside`)
    Assert.isTrue(
        platform.Radius >= SPEC.PlatformMinRadius and platform.Radius <= SPEC.PlatformMaxRadius,
        `platform {index} radius respects the spec`
    )
    Assert.isTrue(platform.Trees >= SPEC.TreeMin and platform.Trees <= SPEC.TreeMax, `platform {index} trees`)
end

-- The origin chunk is the spawn: always walkable.
local spawnChunk = Layout.chunk(SPEC, 20260927, 0, 0, HELPERS)
Assert.isTrue(#spawnChunk.Platforms >= 1, "the spawn chunk has a platform")
Assert.notNil(spawnChunk.Spawn, "the spawn chunk declares a spawn point")
Assert.isTrue(spawnChunk.Spawn.Y > 0, "the spawn point is above the void")

-- The bounded mode is one fixed area, still seeded and reproducible.
local boundedSpec = { Mode = "Bounded", MapRadius = 130, IslandCount = 8, IslandDistance = 60 }
local area = Layout.bounded(boundedSpec, 20260927, HELPERS)
local againArea = Layout.bounded(boundedSpec, 20260927, HELPERS)
Assert.equal(#area.Islands, 8, "the bounded spec decides the island count")
Assert.equal(area.Islands[1].X, againArea.Islands[1].X, "the bounded area is reproducible")
for index, island in ipairs(area.Islands) do
    local distance = math.sqrt(island.X * island.X + island.Z * island.Z)
    Assert.isTrue(distance + island.Radius <= boundedSpec.MapRadius, `island {index} is inside the map`)
end
Assert.equal(Layout.mode(SPEC), "Infinite", "the mode is read from the spec")
Assert.equal(Layout.mode({}), "Infinite", "infinite is the default mode")
Assert.equal(Layout.mode(boundedSpec), "Bounded", "a bounded spec reports bounded")

-- Invalid specs are rejected instead of building a broken world.
local function rejects(value: any): boolean
    local ok = pcall(function()
        Layout.chunk(value, 1, 0, 0, HELPERS)
    end)
    return not ok
end

Assert.isTrue(rejects({ ChunkSize = 0 }), "a zero chunk size is rejected")
Assert.isTrue(rejects({ PlatformsMin = 3, PlatformsMax = 1 }), "an inverted range is rejected")
Assert.isTrue(rejects({ PlatformMinRadius = 24, PlatformMaxRadius = 12 }), "an inverted radius range is rejected")

print("Worldgen/Layout tests passed")
```

- [ ] **Step 2: Run them and verify they fail** — the modules do not exist.

- [ ] **Step 3: Write the descriptor and `Chunks`.** Create
  `src/framework/capabilities/Worldgen/shared/init.lua`:

```lua
--!strict
-- Worldgen's descriptor: identity and composition facts for every realm.

return {
    Id = "Worldgen",
    Depends = {},
    Priority = 0,
}
```

Create `src/framework/capabilities/Worldgen/shared/Chunks.lua`:

```lua
--!strict
-- Pure chunk coordinates: which chunk a world position belongs to and which
-- chunks are near a position. No Roblox API and no bounds: the world is endless.

local Chunks = {}

export type Coord = {
    X: number,
    Z: number,
}

local function floorDiv(value: number, divisor: number): number
    return math.floor(value / divisor)
end

function Chunks.of(x: number, z: number, chunkSize: number): Coord
    if chunkSize <= 0 then
        error("chunk size must be positive", 2)
    end
    return { X = floorDiv(x, chunkSize), Z = floorDiv(z, chunkSize) }
end

function Chunks.key(cx: number, cz: number): string
    return `{cx}:{cz}`
end

-- The square of chunks around (cx, cz), including it, in a stable order.
function Chunks.around(cx: number, cz: number, viewChunks: number): { Coord }
    if viewChunks < 0 then
        error("view distance must not be negative", 2)
    end
    local coords: { Coord } = {}
    for dx = -viewChunks, viewChunks do
        for dz = -viewChunks, viewChunks do
            table.insert(coords, { X = cx + dx, Z = cz + dz })
        end
    end
    return coords
end

return Chunks
```

- [ ] **Step 4: Write `Layout`.** Create `src/framework/capabilities/Worldgen/shared/Layout.lua`. It is
  pure, so it **takes its helpers by injection** (it cannot `require` another module):

```lua
--!strict
-- Pure world layout. A chunk's content is a pure function of the world seed and the
-- chunk coordinates, so an endless world is reproducible and independent of the
-- order the chunks are visited in. No Roblox API and no cross-module require: the
-- shared helpers are injected (see `Helpers`).

local Layout = {}

export type Helpers = {
    hash: (seed: number, a: number, b: number) -> number,
    rng: (seed: number) -> () -> number,
    key: (cx: number, cz: number) -> string,
}

export type Platform = {
    X: number,
    Y: number,
    Z: number,
    Radius: number,
    Height: number,
    Trees: number,
}

export type ChunkPlan = {
    Key: string,
    X: number,
    Z: number,
    Seed: number,
    Platforms: { Platform },
    Spawn: { X: number, Y: number, Z: number }?,
}

export type Area = {
    Seed: number,
    Spawn: { X: number, Y: number, Z: number },
    Central: { Radius: number, Height: number },
    Islands: { Platform },
}

export type Mode = "Infinite" | "Bounded"

local DEFAULTS = {
    ChunkSize = 256,
    PlatformsMin = 1,
    PlatformsMax = 3,
    PlatformMinRadius = 12,
    PlatformMaxRadius = 24,
    PlatformMinHeight = 4,
    PlatformMaxHeight = 8,
    PlatformMinY = 30,
    PlatformMaxY = 70,
    TreeMin = 2,
    TreeMax = 6,
    MapRadius = 130,
    IslandCount = 8,
    IslandDistance = 60,
    CentralRadius = 70,
    CentralHeight = 6,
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

local function settings(spec: any): any
    if spec ~= nil and type(spec) ~= "table" then
        error("world spec must be a table", 2)
    end
    local configured = spec or {}
    local resolved = {
        ChunkSize = number(configured.ChunkSize, DEFAULTS.ChunkSize, "ChunkSize", 16, 4096),
        PlatformsMin = number(configured.PlatformsMin, DEFAULTS.PlatformsMin, "PlatformsMin", 1, 16),
        PlatformsMax = number(configured.PlatformsMax, DEFAULTS.PlatformsMax, "PlatformsMax", 1, 32),
        PlatformMinRadius = number(
            configured.PlatformMinRadius,
            DEFAULTS.PlatformMinRadius,
            "PlatformMinRadius",
            1,
            256
        ),
        PlatformMaxRadius = number(
            configured.PlatformMaxRadius,
            DEFAULTS.PlatformMaxRadius,
            "PlatformMaxRadius",
            1,
            512
        ),
        PlatformMinHeight = number(
            configured.PlatformMinHeight,
            DEFAULTS.PlatformMinHeight,
            "PlatformMinHeight",
            1,
            64
        ),
        PlatformMaxHeight = number(
            configured.PlatformMaxHeight,
            DEFAULTS.PlatformMaxHeight,
            "PlatformMaxHeight",
            1,
            128
        ),
        PlatformMinY = number(configured.PlatformMinY, DEFAULTS.PlatformMinY, "PlatformMinY", 0, 1024),
        PlatformMaxY = number(configured.PlatformMaxY, DEFAULTS.PlatformMaxY, "PlatformMaxY", 0, 2048),
        TreeMin = number(configured.TreeMin, DEFAULTS.TreeMin, "TreeMin", 0, 64),
        TreeMax = number(configured.TreeMax, DEFAULTS.TreeMax, "TreeMax", 0, 64),
        MapRadius = number(configured.MapRadius, DEFAULTS.MapRadius, "MapRadius", 32, 4096),
        IslandCount = number(configured.IslandCount, DEFAULTS.IslandCount, "IslandCount", 0, 64),
        IslandDistance = number(configured.IslandDistance, DEFAULTS.IslandDistance, "IslandDistance", 1, 4096),
        CentralRadius = number(configured.CentralRadius, DEFAULTS.CentralRadius, "CentralRadius", 8, 2048),
        CentralHeight = number(configured.CentralHeight, DEFAULTS.CentralHeight, "CentralHeight", 1, 256),
    }
    if resolved.PlatformsMin > resolved.PlatformsMax then
        error("PlatformsMin must not be above PlatformsMax", 2)
    end
    if resolved.PlatformMinRadius > resolved.PlatformMaxRadius then
        error("PlatformMinRadius must not be above PlatformMaxRadius", 2)
    end
    if resolved.PlatformMinHeight > resolved.PlatformMaxHeight then
        error("PlatformMinHeight must not be above PlatformMaxHeight", 2)
    end
    if resolved.PlatformMinY > resolved.PlatformMaxY then
        error("PlatformMinY must not be above PlatformMaxY", 2)
    end
    if resolved.TreeMin > resolved.TreeMax then
        error("TreeMin must not be above TreeMax", 2)
    end
    if resolved.IslandDistance + resolved.PlatformMaxRadius > resolved.MapRadius then
        error("IslandDistance + PlatformMaxRadius must stay inside MapRadius", 2)
    end
    return resolved
end

local function platform(random: () -> number, resolved: any, x: number, z: number): Platform
    return {
        X = x,
        Y = resolved.PlatformMinY + random() * (resolved.PlatformMaxY - resolved.PlatformMinY),
        Z = z,
        Radius = resolved.PlatformMinRadius
            + random() * (resolved.PlatformMaxRadius - resolved.PlatformMinRadius),
        Height = resolved.PlatformMinHeight
            + random() * (resolved.PlatformMaxHeight - resolved.PlatformMinHeight),
        Trees = math.floor(resolved.TreeMin + random() * (resolved.TreeMax - resolved.TreeMin + 1)),
    }
end

function Layout.mode(spec: any): Mode
    if type(spec) == "table" and spec.Mode == "Bounded" then
        return "Bounded"
    end
    return "Infinite"
end

-- One chunk's content: at least one platform, inside the chunk's bounds, plus a
-- guaranteed walkable platform and a spawn point when the chunk is the origin.
function Layout.chunk(spec: any, seed: number, cx: number, cz: number, helpers: Helpers): ChunkPlan
    local resolved = settings(spec)
    local chunkSeed = helpers.hash(seed, cx, cz)
    local random = helpers.rng(chunkSeed)

    local originX = cx * resolved.ChunkSize
    local originZ = cz * resolved.ChunkSize
    local margin = resolved.PlatformMaxRadius
    local spread = resolved.ChunkSize - margin * 2

    local count = math.floor(resolved.PlatformsMin + random() * (resolved.PlatformsMax - resolved.PlatformsMin + 1))
    local platforms: { Platform } = {}
    for _ = 1, count do
        platforms[#platforms + 1] = platform(
            random,
            resolved,
            originX + margin + random() * spread,
            originZ + margin + random() * spread
        )
    end

    local plan: ChunkPlan = {
        Key = helpers.key(cx, cz),
        X = cx,
        Z = cz,
        Seed = chunkSeed,
        Platforms = platforms,
    }

    if cx == 0 and cz == 0 then
        table.insert(platforms, 1, {
            X = 0,
            Y = 40,
            Z = 0,
            Radius = math.max(resolved.PlatformMaxRadius, 24),
            Height = resolved.PlatformMaxHeight,
            Trees = resolved.TreeMin,
        })
        plan.Spawn = { X = 0, Y = 40 + resolved.PlatformMaxHeight / 2 + 4, Z = 0 }
    end

    return plan
end

-- The bounded mode: one fixed area with a ring of islands, still seeded.
function Layout.bounded(spec: any, seed: number, helpers: Helpers): Area
    local resolved = settings(spec)
    local random = helpers.rng(helpers.hash(seed, 0, 0))

    local islands: { Platform } = {}
    for index = 1, resolved.IslandCount do
        local angle = (index - 1) / math.max(resolved.IslandCount, 1) * math.pi * 2 + random() * 0.4
        local distance = resolved.IslandDistance
            + random() * (resolved.MapRadius - resolved.IslandDistance - resolved.PlatformMaxRadius)
        islands[#islands + 1] = platform(random, resolved, math.cos(angle) * distance, math.sin(angle) * distance)
    end

    return {
        Seed = seed,
        Spawn = { X = 0, Y = 8, Z = 0 },
        Central = { Radius = resolved.CentralRadius, Height = resolved.CentralHeight },
        Islands = islands,
    }
end

return Layout
```

- [ ] **Step 5: Run the tests** — both PASS (`Worldgen/Chunks tests passed`, `Worldgen/Layout tests passed`).
- [ ] **Step 6: Commit** — `git add src/framework/capabilities/Worldgen/shared tests/capabilities/Worldgen*.spec.luau && git commit -m "feat(worldgen): add pure chunks and the deterministic layout"`

---

### Task 4: The server parts (Environment and the chunk manager)

**Files:** create `src/framework/capabilities/Environment/server/init.lua`,
`src/framework/capabilities/Worldgen/server/init.lua`, `tests/scripts/world-composes.spec.sh`.

**Interfaces:** the capability parts `{ Id = "Environment", Init, Start }` and `{ Id = "Worldgen", Init, Start }`
(`Init` returns the API, `Start` receives it — Plan 3's contract). The realm parts build the injected
`Layout.Helpers` from `ReplicatedStorage`.

Both bind Instances, so they have **no Luau unit test**; they are verified by Selene, StyLua, the
composed-game build (Step 3) and the whole gate.

- [ ] **Step 1: Write the Environment server part** — create
  `src/framework/capabilities/Environment/server/init.lua`:

```lua
--!strict
-- Environment (server): applies the lighting spec and drives the day/night cycle.
-- Everything it touches lives under Lighting, so no world part is hand-placed.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local DayCycle = require(ReplicatedStorage.Framework.Capabilities.Environment.DayCycle)
local Spec = require(ReplicatedStorage.Framework.Capabilities.Environment.Spec)

local Environment = { Id = "Environment" }

local function applyPhase(elapsed: number, spec: Spec.Spec)
    local phase = DayCycle.phase(elapsed, spec.DayLengthSeconds)
    Lighting.ClockTime = phase.clockTime

    local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
    if atmosphere then
        local daytime = 1 - phase.nightness
        atmosphere.Color = Color3.fromRGB(
            DayCycle.mix(spec.Night.Atmosphere[1], spec.Day.Atmosphere[1], daytime),
            DayCycle.mix(spec.Night.Atmosphere[2], spec.Day.Atmosphere[2], daytime),
            DayCycle.mix(spec.Night.Atmosphere[3], spec.Day.Atmosphere[3], daytime)
        )
        atmosphere.Density = DayCycle.mix(spec.Night.Density, spec.Day.Density, daytime)
    end
end

function Environment.Init(ctx: any): any
    local spec = Spec.normalise(ctx.Config)
    Lighting.LightingStyle = Enum.LightingStyle.Realistic
    Lighting.Brightness = 2

    local atmosphere = Instance.new("Atmosphere")
    atmosphere.Haze = 1.2
    atmosphere.Glare = 0.2
    atmosphere.Parent = Lighting

    local bloom = Instance.new("BloomEffect")
    bloom.Intensity = spec.Bloom
    bloom.Size = 24
    bloom.Threshold = 1.1
    bloom.Parent = Lighting

    local correction = Instance.new("ColorCorrectionEffect")
    correction.Brightness = spec.Correction.Brightness
    correction.Contrast = spec.Correction.Contrast
    correction.Saturation = spec.Correction.Saturation
    correction.Parent = Lighting

    local rays = Instance.new("SunRaysEffect")
    rays.Intensity = 0.08
    rays.Spread = 0.9
    rays.Parent = Lighting

    applyPhase(0, spec)

    return { spec = spec, started = os.clock() }
end

function Environment.Start(_ctx: any, api: any)
    local spec = api.spec
    local started = api.started
    RunService.Heartbeat:Connect(function()
        applyPhase(os.clock() - started, spec)
    end)
end

return Environment
```

- [ ] **Step 2: Write the Worldgen server part** — create
  `src/framework/capabilities/Worldgen/server/init.lua`:

```lua
--!strict
-- Worldgen (server): turns a pure plan into anchored Instances. Infinite mode keeps
-- the chunks around the players built (within a per-tick budget) and unloads the
-- rest; bounded mode builds the area once. Nothing here decides the world: the pure
-- layout does, so deleting the place regenerates it from the repo.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Chunks = require(ReplicatedStorage.Framework.Capabilities.Worldgen.Chunks)
local Layout = require(ReplicatedStorage.Framework.Capabilities.Worldgen.Layout)
local Util = require(ReplicatedStorage.Framework.Core.Util)

local Worldgen = { Id = "Worldgen" }

local SEED = 20260927
local BUILDS_PER_SWEEP = 4
local SWEEP_SECONDS = 1

local GRASS = Color3.fromRGB(96, 156, 84)
local BARK = Color3.fromRGB(110, 76, 48)
local LEAVES = Color3.fromRGB(70, 150, 80)

local HELPERS: Layout.Helpers = { hash = Util.hash, rng = Util.rng, key = Chunks.key }

local function newPart(parent: Instance, name: string, size: Vector3, position: Vector3, color: Color3): Part
    local part = Instance.new("Part")
    part.Name = name
    part.Anchored = true
    part.Size = size
    part.Position = position
    part.Color = color
    part.Material = Enum.Material.Grass
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Parent = parent
    return part
end

local function buildPlatform(parent: Instance, platform: Layout.Platform, name: string, seed: number)
    newPart(
        parent,
        name,
        Vector3.new(platform.Radius * 2, platform.Height, platform.Radius * 2),
        Vector3.new(platform.X, platform.Y, platform.Z),
        GRASS
    )

    local random = Util.rng(Util.hash(seed, math.floor(platform.X), math.floor(platform.Z)))
    for tree = 1, platform.Trees do
        local angle = random() * math.pi * 2
        local distance = random() * platform.Radius * 0.7
        local x = platform.X + math.cos(angle) * distance
        local z = platform.Z + math.sin(angle) * distance
        newPart(parent, `${name}Trunk{tree}`, Vector3.new(2, 10, 2),
            Vector3.new(x, platform.Y + platform.Height / 2 + 5, z), BARK)
        newPart(parent, `${name}Leaves{tree}`, Vector3.new(8, 8, 8),
            Vector3.new(x, platform.Y + platform.Height / 2 + 12, z), LEAVES)
    end
end

local function buildChunk(plan: Layout.ChunkPlan): Folder
    local folder = Instance.new("Folder")
    folder.Name = plan.Key
    folder:SetAttribute("ChunkX", plan.X)
    folder:SetAttribute("ChunkZ", plan.Z)
    folder.Parent = Workspace

    for index, platform in ipairs(plan.Platforms) do
        buildPlatform(folder, platform, `Platform{index}`, plan.Seed)
    end

    if plan.Spawn then
        local spawn = Instance.new("SpawnLocation")
        spawn.Name = "Spawn"
        spawn.Anchored = true
        spawn.Size = Vector3.new(8, 1, 8)
        spawn.Position = Vector3.new(plan.Spawn.X, plan.Spawn.Y, plan.Spawn.Z)
        spawn.Parent = folder
    end

    return folder
end

local function buildBounded(spec: any)
    local area = Layout.bounded(spec, SEED, HELPERS)
    local folder = Instance.new("Folder")
    folder.Name = "World"
    folder.Parent = Workspace

    newPart(
        folder,
        "Central",
        Vector3.new(area.Central.Radius * 2, area.Central.Height, area.Central.Radius * 2),
        Vector3.new(0, area.Spawn.Y - area.Central.Height / 2, 0),
        GRASS
    )
    for index, island in ipairs(area.Islands) do
        buildPlatform(folder, island, `Island{index}`, area.Seed)
    end

    local spawn = Instance.new("SpawnLocation")
    spawn.Name = "Spawn"
    spawn.Anchored = true
    spawn.Size = Vector3.new(8, 1, 8)
    spawn.Position = Vector3.new(area.Spawn.X, area.Spawn.Y, area.Spawn.Z)
    spawn.Parent = folder
end

function Worldgen.Init(ctx: any): any
    local spec = if type(ctx.Config) == "table" then ctx.Config.Worldgen else nil
    if Layout.mode(spec) == "Bounded" then
        buildBounded(spec)
        return { mode = "Bounded", chunks = {} }
    end
    return { mode = "Infinite", spec = spec, chunks = {} }
end

function Worldgen.Start(_ctx: any, api: any)
    if api.mode ~= "Infinite" then
        return
    end

    local spec = api.spec
    local chunks = api.chunks
    local chunkSize = (if type(spec) == "table" and type(spec.ChunkSize) == "number") and spec.ChunkSize or 256
    local viewChunks = (if type(spec) == "table" and type(spec.ViewChunks) == "number") and spec.ViewChunks or 2

    task.spawn(function()
        while true do
            local wanted: { [string]: boolean } = {}
            local queue: { Chunks.Coord } = {}

            for _, player in ipairs(Players:GetPlayers()) do
                local character = player.Character
                local root = character and character:FindFirstChild("HumanoidRootPart")
                if root and root:IsA("BasePart") then
                    local centre = Chunks.of(root.Position.X, root.Position.Z, chunkSize)
                    for _, coord in ipairs(Chunks.around(centre.X, centre.Z, viewChunks)) do
                        local key = Chunks.key(coord.X, coord.Z)
                        if not wanted[key] then
                            wanted[key] = true
                            table.insert(queue, coord)
                        end
                    end
                end
            end

            -- Build a bounded slice per sweep so a crowded server never stalls.
            local built = 0
            for _, coord in ipairs(queue) do
                if built >= BUILDS_PER_SWEEP then
                    break
                end
                local key = Chunks.key(coord.X, coord.Z)
                if not chunks[key] then
                    chunks[key] = buildChunk(Layout.chunk(spec, SEED, coord.X, coord.Z, HELPERS))
                    built += 1
                end
            end

            -- Unload what no player is near any more.
            for key, folder in pairs(chunks) do
                if not wanted[key] then
                    folder:Destroy()
                    chunks[key] = nil
                end
            end

            task.wait(SWEEP_SECONDS)
        end
    end)
end

return Worldgen
```

- [ ] **Step 3: Write the composition spec and run it.** Create `tests/scripts/world-composes.spec.sh` by
  copying `tests/scripts/feedback-composes.spec.sh` and changing only these values and checks:

```bash
NAME="ZzWorldGame"
SLUG="zz-world-game"
```

```bash
scripts/new-game.sh "$NAME" Environment Worldgen >/dev/null
```

```bash
for capability in Environment Worldgen; do
    for realm in shared server; do
        if grep -q "capabilities/$capability/$realm" "$PROJECT"; then
            echo "ok   $capability/$realm is mapped"
        else
            echo "FAIL $capability/$realm is mapped"
            fail=1
        fi
    done
done
```

Run: `bash tests/scripts/world-composes.spec.sh` → `world-composes tests passed`.

- [ ] **Step 4: Extend the analyser gate and run the whole gate.** In `scripts/verify.sh`:

```bash
    luau-analyze src/framework/core src/test/testkit src/framework/platform/shared \
        src/framework/capabilities/Feedback/shared src/framework/capabilities/Environment/shared \
        src/framework/capabilities/Worldgen/shared || fail=1
```

Run `./scripts/verify.sh` and read its **exit code** (not just the tail) → `VERIFY OK`.

- [ ] **Step 5: Commit** — `git add src/framework/capabilities/Environment/server src/framework/capabilities/Worldgen/server tests/scripts/world-composes.spec.sh scripts/verify.sh && git commit -m "feat(world): stream procedural chunks and apply the lighting"`

---

### Task 5: Index and changelog

**Files:** `MODULES.md`, `docs/plans/README.md`, `CHANGELOG.md`.

- [ ] **Step 1: List the two capabilities in `MODULES.md`:**

```markdown
| `capabilities/Environment` | Lighting, atmosphere, post FX and the day/night cycle | shared, server | — | seed |
| `capabilities/Worldgen` | Procedural world: deterministic chunks (infinite) or a bounded area | shared, server | `core/Util` | seed |
```

- [ ] **Step 2:** Move Plan 4 into the completed table in `docs/plans/README.md`, add a "Plan 4 —
  execution notes" section, and move `Collectables` to the Plan 5 row.
- [ ] **Step 3: Changelog** — under `Added`:

```markdown
- `capabilities/Environment` (lighting + day/night) and `capabilities/Worldgen` (**procedural**:
  deterministic chunks streamed around the players for an endless world, or a bounded area).
```

- [ ] **Step 4: Verify and commit** — `./scripts/verify.sh`, then
  `git add MODULES.md docs/plans/README.md CHANGELOG.md && git commit -m "docs: list the world capabilities and close plan 4"`

---

## Self-Review

**Spec coverage:** §5.5 both world modes (infinite procedural chunks + bounded), §6 catalog (`Worldgen`,
`Environment`), §3.9 zero manual work, §9 testing (pure chunks/layout/cycle maths tested headlessly; the
analyser covers the new pure trees). `Collectables` moved to Plan 5.

**Placeholder scan:** no TBD/TODO and no deliberately broken code: pure modules take their shared helpers
by **injection** (`Layout.Helpers`), which is the only scheme that works both in Roblox (instance-path
requires, no `.luaurc` aliases) and under the headless `luau` CLI.

**Type consistency:** `Layout.chunk` returns `Layout.ChunkPlan` and `Layout.bounded` returns `Layout.Area`,
both consumed by `Worldgen/server`; `Chunks.of/around/key` are used by the chunk manager;
`Spec.normalise`/`DayCycle.phase` are used by `Environment/server`. Both server parts return
`{ Id, Init, Start }` and rely on Plan 3's contract.

**Review Focus:** visit-order independence and unbounded coordinates (Task 3), the guaranteed spawn
platform (Task 3), platforms staying inside their chunk (Task 3), shared-seed determinism and
coordinate-sensitive hashing (Task 1).
