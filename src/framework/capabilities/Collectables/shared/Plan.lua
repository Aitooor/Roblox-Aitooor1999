--!strict
-- Pure collectable layout: a seed and a spec give every item's place, rarity and
-- value, so the pickups are reproducible and decided by tested code. No Roblox API
-- and no cross-module require: the shared helpers are injected.

local PlanConfig = require("./PlanConfig")
local PlatformPlan = require("./PlatformPlan")

local Plan = {}

export type Helpers = PlanConfig.Helpers
export type Item = PlanConfig.Item
export type Platform = PlanConfig.Platform
export type Placement = PlanConfig.Placement

function Plan.generate(spec: any, seed: number, helpers: Helpers): { Item }
    if spec ~= nil and type(spec) ~= "table" then
        error("the collectables spec must be a table", 2)
    end
    local defaults = PlanConfig.DEFAULTS
    local configured = spec or {}
    local count = PlanConfig.number(configured.Count, defaults.Count, "Count", 1, 1024)
    local mapRadius = PlanConfig.number(configured.MapRadius, defaults.MapRadius, "MapRadius", 16, 4096)
    local height = PlanConfig.number(configured.Height, defaults.Height, "Height", 0, 512)
    local rewards = PlanConfig.readRewards(configured)

    local random = helpers.rng(helpers.hash(seed, 0, 0))
    local radius = mapRadius - 12
    local items: { Item } = {}
    for _ = 1, count do
        local angle = random() * math.pi * 2
        local distance = math.sqrt(random()) * radius
        local rare = random() < rewards.rareChance
        table.insert(items, {
            X = math.cos(angle) * distance,
            Y = height,
            Z = math.sin(angle) * distance,
            Rare = rare,
            Value = if rare then rewards.rareValue else rewards.commonValue,
        })
    end
    return items
end

Plan.forPlatform = PlatformPlan.forPlatform

return Plan
