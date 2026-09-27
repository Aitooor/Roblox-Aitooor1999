--!strict
-- Run headless: luau tests/capabilities/WorldgenLayout.spec.luau
-- `Layout` is pure, so it takes its shared helpers by injection and the test builds
-- them from relative requires (which the headless CLI resolves).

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

local function rejectsSettings(value: any): boolean
    local ok = pcall(function()
        Layout.settings(value)
    end)
    return not ok
end

Assert.isTrue(rejects({ ChunkSize = 0 }), "a zero chunk size is rejected")
Assert.isTrue(rejects({ PlatformsMin = 3, PlatformsMax = 1 }), "an inverted range is rejected")
Assert.isTrue(rejects({ PlatformMinRadius = 24, PlatformMaxRadius = 12 }), "an inverted radius range is rejected")

-- A platform wider than half the chunk would escape its own chunk.
Assert.isTrue(rejects({ ChunkSize = 16, PlatformMaxRadius = 24 }), "a platform wider than half the chunk is rejected")

-- The bounded-only invariants do not constrain an endless world: an infinite spec
-- with a large platform is fine.
local openSpec = { Mode = "Infinite", ChunkSize = 512, PlatformMaxRadius = 200 }
local openPlan = Layout.chunk(openSpec, 5, 0, 1, HELPERS)
Assert.isTrue(#openPlan.Platforms >= 1, "an infinite spec with a large radius still generates")

-- The map-radius invariant still applies to a bounded area.
local function rejectsBounded(value: any): boolean
    local ok = pcall(function()
        Layout.bounded(value, 1, HELPERS)
    end)
    return not ok
end

Assert.isTrue(
    rejectsBounded({ Mode = "Bounded", MapRadius = 50, IslandDistance = 60 }),
    "a bounded area whose islands fall outside the map is rejected"
)

-- settings() is the single source of the resolved numbers (the server uses it too).
local resolved = Layout.settings({ ChunkSize = 128, ViewChunks = 3 })
Assert.equal(resolved.ChunkSize, 128, "settings resolves the chunk size")
Assert.equal(resolved.ViewChunks, 3, "settings resolves the view distance")
Assert.equal(Layout.settings({}).ViewChunks, 2, "the view distance has a default")
Assert.isTrue(rejectsSettings({ ViewChunks = -1 }), "a negative view distance is rejected")

-- The seed is data: two different seeds give two different worlds, and the plan reports
-- the chunk seed it used, so a game can change the world from its config.
local firstSeed = Layout.chunk({ ChunkSize = 256 }, 1, 4, 4, HELPERS)
local secondSeed = Layout.chunk({ ChunkSize = 256 }, 2, 4, 4, HELPERS)
Assert.isTrue(firstSeed.Platforms[1].X ~= secondSeed.Platforms[1].X, "the seed decides the world")
Assert.equal(firstSeed.Seed, Util.hash(1, 4, 4), "the plan reports the chunk seed it used")

print("Worldgen/Layout tests passed")
