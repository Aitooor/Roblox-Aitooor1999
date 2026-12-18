--!strict
-- Bounded-mode area planner: one fixed seeded area with a ring of islands.

local LayoutPlatform = require("./LayoutPlatform")
local LayoutSettings = require("./LayoutSettings")
local LayoutTypes = require("./LayoutTypes")

local BoundedLayout = {}

function BoundedLayout.generate(spec: any, seed: number, helpers: LayoutTypes.Helpers): LayoutTypes.Area
    local resolved = LayoutSettings.resolve(spec)
    local random = helpers.rng(helpers.hash(seed, 0, 0))

    local islands: { LayoutTypes.Platform } = {}
    for index = 1, resolved.IslandCount do
        local angle = (index - 1) / math.max(resolved.IslandCount, 1) * math.pi * 2 + random() * 0.4
        local distance = resolved.IslandDistance
            + random() * (resolved.MapRadius - resolved.IslandDistance - resolved.PlatformMaxRadius)
        islands[#islands + 1] =
            LayoutPlatform.build(random, resolved, math.cos(angle) * distance, math.sin(angle) * distance)
    end

    return {
        Seed = seed,
        Spawn = { X = 0, Y = 8, Z = 0 },
        Central = { Radius = resolved.CentralRadius, Height = resolved.CentralHeight },
        Islands = islands,
    }
end

return BoundedLayout
