--!strict
-- Settings defaults and config resolution for AutoAttack.

local SettingsModule = {}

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

function SettingsModule.resolve(config: any): Settings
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

return SettingsModule
