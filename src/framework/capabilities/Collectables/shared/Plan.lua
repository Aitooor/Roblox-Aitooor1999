--!strict
-- Pure collectable layout: a seed and a spec give every item's place, rarity and
-- value, so the pickups are reproducible and decided by tested code. No Roblox API
-- and no cross-module require: the shared helpers are injected.

local Plan = {}

export type Helpers = {
    hash: (seed: number, a: number, b: number) -> number,
    rng: (seed: number) -> () -> number,
    key: (cx: number, cz: number) -> string,
}

export type Item = {
    X: number,
    Y: number,
    Z: number,
    Rare: boolean,
    Value: number,
}

local DEFAULTS = {
    Count = 40,
    MapRadius = 130,
    Height = 3.5,
    RareChance = 0.15,
    CommonValue = 1,
    RareValue = 5,
}

local function number(value: any, fallback: number, label: string, minimum: number, maximum: number): number
    if value == nil then
        return fallback
    end
    if type(value) ~= "number" or value ~= value or value < minimum or value > maximum then
        error(`{label} must be a number between {minimum} and {maximum}`, 2)
    end
    return value
end

function Plan.generate(spec: any, seed: number, helpers: Helpers): { Item }
    if spec ~= nil and type(spec) ~= "table" then
        error("the collectables spec must be a table", 2)
    end
    local configured = spec or {}
    local count = number(configured.Count, DEFAULTS.Count, "Count", 1, 1024)
    local mapRadius = number(configured.MapRadius, DEFAULTS.MapRadius, "MapRadius", 16, 4096)
    local height = number(configured.Height, DEFAULTS.Height, "Height", 0, 512)
    local rareChance = number(configured.RareChance, DEFAULTS.RareChance, "RareChance", 0, 1)
    local commonValue = number(configured.CommonValue, DEFAULTS.CommonValue, "CommonValue", 0, 1000000)
    local rareValue = number(configured.RareValue, DEFAULTS.RareValue, "RareValue", 0, 1000000)

    local random = helpers.rng(helpers.hash(seed, 0, 0))
    local radius = mapRadius - 12
    local items: { Item } = {}
    for _ = 1, count do
        local angle = random() * math.pi * 2
        local distance = math.sqrt(random()) * radius
        local rare = random() < rareChance
        table.insert(items, {
            X = math.cos(angle) * distance,
            Y = height,
            Z = math.sin(angle) * distance,
            Rare = rare,
            Value = if rare then rareValue else commonValue,
        })
    end
    return items
end

return Plan
