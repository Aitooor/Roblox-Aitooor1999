--!strict
-- Pure per-platform collectable placement: deterministic orbs on a world platform.

local PlanConfig = require("./PlanConfig")

local PlatformPlan = {}

export type Helpers = PlanConfig.Helpers
export type Platform = PlanConfig.Platform
export type Placement = PlanConfig.Placement

-- The pickups that sit on one platform of the generated world. Pure, so the same
-- platform (and seed) always yields the same orbs, whichever chunk they are in.
function PlatformPlan.forPlatform(
    spec: any,
    seed: number,
    index: number,
    platform: Platform,
    helpers: Helpers
): { Placement }
    if type(platform) ~= "table" or type(platform.Radius) ~= "number" or platform.Radius <= 0 then
        error("a platform needs a positive radius", 2)
    end

    local configured = if type(spec) == "table" then spec else {}
    local range = configured.PerPlatform
    local minimum = 2
    local maximum = 4
    if type(range) == "table" then
        minimum = PlanConfig.number(range[1], minimum, "PerPlatform[1]", 1, 64)
        maximum = PlanConfig.number(range[2], maximum, "PerPlatform[2]", 1, 64)
        if minimum > maximum then
            error("PerPlatform[1] must not be above PerPlatform[2]", 2)
        end
    end
    local rewards = PlanConfig.readRewards(configured)

    local random = helpers.rng(helpers.hash(seed, index, math.floor(platform.X + platform.Z)))
    local count = math.floor(minimum + random() * (maximum - minimum + 1))

    local placements: { Placement } = {}
    for _ = 1, count do
        local angle = random() * math.pi * 2
        local distance = math.sqrt(random()) * platform.Radius * 0.75
        local rare = random() < rewards.rareChance
        table.insert(placements, {
            OffsetX = math.cos(angle) * distance,
            OffsetY = platform.Height / 2 + 2.5,
            OffsetZ = math.sin(angle) * distance,
            Rare = rare,
            Value = if rare then rewards.rareValue else rewards.commonValue,
        })
    end
    return placements
end

return PlatformPlan
