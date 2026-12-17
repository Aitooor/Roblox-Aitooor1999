--!strict
-- Pure targeting and spread math for AutoAttack: no Roblox APIs, unit-tested.

local Targeting = {}

export type Point = {
    X: number,
    Y: number,
    Z: number,
}

export type Target = {
    id: number,
    X: number,
    Y: number,
    Z: number,
}

export type Settings = {
    BaseDamage: number,
    DamagePerLevel: number,
    FireIntervalSeconds: number,
    SpeedPerLevel: number,
    MinIntervalSeconds: number,
    Range: number,
    ProjectileSpeed: number,
    StandStillRequired: boolean,
}

local DEFAULTS: Settings = {
    BaseDamage = 20,
    DamagePerLevel = 8,
    FireIntervalSeconds = 0.65,
    SpeedPerLevel = 0.04,
    MinIntervalSeconds = 0.18,
    Range = 65,
    ProjectileSpeed = 85,
    StandStillRequired = true,
}

local function positiveNumber(value: any, fallback: number): number
    if type(value) == "number" and value > 0 then
        return value
    end
    return fallback
end

local function nonNegativeNumber(value: any, fallback: number): number
    if type(value) == "number" and value >= 0 then
        return value
    end
    return fallback
end

function Targeting.resolve(config: any): Settings
    local raw = if type(config) == "table" then config.AutoAttack else nil
    if type(raw) ~= "table" then
        return table.clone(DEFAULTS)
    end
    return {
        BaseDamage = positiveNumber(raw.BaseDamage, DEFAULTS.BaseDamage),
        DamagePerLevel = nonNegativeNumber(raw.DamagePerLevel, DEFAULTS.DamagePerLevel),
        FireIntervalSeconds = positiveNumber(raw.FireIntervalSeconds, DEFAULTS.FireIntervalSeconds),
        SpeedPerLevel = nonNegativeNumber(raw.SpeedPerLevel, DEFAULTS.SpeedPerLevel),
        MinIntervalSeconds = positiveNumber(raw.MinIntervalSeconds, DEFAULTS.MinIntervalSeconds),
        Range = positiveNumber(raw.Range, DEFAULTS.Range),
        ProjectileSpeed = positiveNumber(raw.ProjectileSpeed, DEFAULTS.ProjectileSpeed),
        StandStillRequired = if type(raw.StandStillRequired) == "boolean"
            then raw.StandStillRequired
            else DEFAULTS.StandStillRequired,
    }
end

function Targeting.pickNearest(origin: Point, targets: { Target }, maxRange: number): Target?
    if type(maxRange) ~= "number" or maxRange <= 0 then
        error("maxRange must be positive", 2)
    end
    local best: Target? = nil
    local bestDistSq = maxRange * maxRange
    for _, target in ipairs(targets) do
        local dx = target.X - origin.X
        local dy = target.Y - origin.Y
        local dz = target.Z - origin.Z
        local distSq = dx * dx + dy * dy + dz * dz
        if distSq <= bestDistSq then
            bestDistSq = distSq
            best = target
        end
    end
    return best
end

function Targeting.spreadAngles(count: number, spreadRadians: number): { number }
    if count <= 1 then
        return { 0 }
    end
    local angles: { number } = {}
    local step = spreadRadians / (count - 1)
    local start = -spreadRadians / 2
    for index = 1, count do
        table.insert(angles, start + (index - 1) * step)
    end
    return angles
end

return Targeting
