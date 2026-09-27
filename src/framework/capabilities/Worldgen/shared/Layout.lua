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
    ViewChunks = 2,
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

-- The resolved numbers a spec actually means, with the mode's invariants applied.
-- Exported so the realm parts never re-derive (and never skip validation of) them.
function Layout.settings(spec: any): any
    if spec ~= nil and type(spec) ~= "table" then
        error("world spec must be a table", 2)
    end
    local configured = spec or {}
    local resolved = {
        ChunkSize = number(configured.ChunkSize, DEFAULTS.ChunkSize, "ChunkSize", 16, 4096),
        ViewChunks = number(configured.ViewChunks, DEFAULTS.ViewChunks, "ViewChunks", 0, 8),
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
    -- A platform must fit inside the chunk it belongs to.
    if resolved.PlatformMaxRadius * 2 > resolved.ChunkSize then
        error("PlatformMaxRadius must not exceed half the ChunkSize", 2)
    end
    -- The map-radius invariant only constrains a bounded area.
    if Layout.mode(spec) == "Bounded" and resolved.IslandDistance + resolved.PlatformMaxRadius > resolved.MapRadius then
        error("IslandDistance + PlatformMaxRadius must stay inside MapRadius", 2)
    end
    return resolved
end

local function platform(random: () -> number, resolved: any, x: number, z: number): Platform
    return {
        X = x,
        Y = resolved.PlatformMinY + random() * (resolved.PlatformMaxY - resolved.PlatformMinY),
        Z = z,
        Radius = resolved.PlatformMinRadius + random() * (resolved.PlatformMaxRadius - resolved.PlatformMinRadius),
        Height = resolved.PlatformMinHeight + random() * (resolved.PlatformMaxHeight - resolved.PlatformMinHeight),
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
    local resolved = Layout.settings(spec)
    local chunkSeed = helpers.hash(seed, cx, cz)
    local random = helpers.rng(chunkSeed)

    local originX = cx * resolved.ChunkSize
    local originZ = cz * resolved.ChunkSize
    local margin = resolved.PlatformMaxRadius
    local spread = resolved.ChunkSize - margin * 2

    local count = math.floor(resolved.PlatformsMin + random() * (resolved.PlatformsMax - resolved.PlatformsMin + 1))
    local platforms: { Platform } = {}
    for _ = 1, count do
        platforms[#platforms + 1] =
            platform(random, resolved, originX + margin + random() * spread, originZ + margin + random() * spread)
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
    local resolved = Layout.settings(spec)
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
