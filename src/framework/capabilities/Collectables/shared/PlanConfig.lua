--!strict
-- Shared types, defaults and validated spec readers for collectable planning.

local PlanConfig = {}

export type Helpers = {
    hash: (seed: number, a: number, b: number) -> number,
    rng: (seed: number) -> () -> number,
}

export type Item = {
    X: number,
    Y: number,
    Z: number,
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

export type Placement = {
    OffsetX: number,
    OffsetY: number,
    OffsetZ: number,
    Rare: boolean,
    Value: number,
}

export type Rewards = {
    rareChance: number,
    commonValue: number,
    rareValue: number,
}

PlanConfig.DEFAULTS = {
    Count = 40,
    MapRadius = 130,
    Height = 3.5,
    RareChance = 0.15,
    CommonValue = 1,
    RareValue = 5,
}

function PlanConfig.number(value: any, fallback: number, label: string, minimum: number, maximum: number): number
    if value == nil then
        return fallback
    end
    if type(value) ~= "number" or value ~= value or value < minimum or value > maximum then
        error(`{label} must be a number between {minimum} and {maximum}`, 2)
    end
    return value
end

function PlanConfig.readRewards(configured: { [string]: any }): Rewards
    local defaults = PlanConfig.DEFAULTS
    return {
        rareChance = PlanConfig.number(configured.RareChance, defaults.RareChance, "RareChance", 0, 1),
        commonValue = PlanConfig.number(configured.CommonValue, defaults.CommonValue, "CommonValue", 0, 1000000),
        rareValue = PlanConfig.number(configured.RareValue, defaults.RareValue, "RareValue", 0, 1000000),
    }
end

return PlanConfig
