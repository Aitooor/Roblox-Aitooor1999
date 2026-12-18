--!strict
-- Infinite-mode chunk planner: pure function of (spec, seed, cx, cz).

local LayoutPlatform = require("./LayoutPlatform")
local LayoutSettings = require("./LayoutSettings")
local LayoutTypes = require("./LayoutTypes")

local ChunkLayout = {}

-- One chunk's content: at least one platform, inside the chunk's bounds, plus a
-- guaranteed walkable platform and a spawn point when the chunk is the origin.
function ChunkLayout.generate(
    spec: any,
    seed: number,
    cx: number,
    cz: number,
    helpers: LayoutTypes.Helpers
): LayoutTypes.ChunkPlan
    local resolved = LayoutSettings.resolve(spec)
    local chunkSeed = helpers.hash(seed, cx, cz)
    local random = helpers.rng(chunkSeed)

    local originX = cx * resolved.ChunkSize
    local originZ = cz * resolved.ChunkSize
    local margin = resolved.PlatformMaxRadius
    local spread = resolved.ChunkSize - margin * 2

    local count = math.floor(resolved.PlatformsMin + random() * (resolved.PlatformsMax - resolved.PlatformsMin + 1))
    local platforms: { LayoutTypes.Platform } = {}
    for _ = 1, count do
        platforms[#platforms + 1] = LayoutPlatform.build(
            random,
            resolved,
            originX + margin + random() * spread,
            originZ + margin + random() * spread
        )
    end

    local plan: LayoutTypes.ChunkPlan = {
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

return ChunkLayout
