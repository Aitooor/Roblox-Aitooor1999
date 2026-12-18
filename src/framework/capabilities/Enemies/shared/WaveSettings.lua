--!strict
-- Configuration resolution and defaults for Enemies waves.

local WaveTypes = require("./WaveTypes")

export type Settings = WaveTypes.Settings

local WaveSettings = {}

local DEFAULTS: Settings = {
    BaseCount = 4,
    CountPerWave = 2,
    BaseHp = 30,
    HpGrowth = 1.25,
    BaseSpeed = 9,
    SpeedPerWave = 0.4,
    RewardCoins = 10,
    ContactDamage = 15,
    WaveDelaySeconds = 2,
    SpawnRadius = 26,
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

function WaveSettings.resolve(config: any): Settings
    local raw = if type(config) == "table" then config.Enemies else nil
    if type(raw) ~= "table" then
        return table.clone(DEFAULTS)
    end
    return {
        BaseCount = math.max(1, math.floor(positiveNumber(raw.BaseCount, DEFAULTS.BaseCount))),
        CountPerWave = math.floor(nonNegativeNumber(raw.CountPerWave, DEFAULTS.CountPerWave)),
        BaseHp = positiveNumber(raw.BaseHp, DEFAULTS.BaseHp),
        HpGrowth = positiveNumber(raw.HpGrowth, DEFAULTS.HpGrowth),
        BaseSpeed = positiveNumber(raw.BaseSpeed, DEFAULTS.BaseSpeed),
        SpeedPerWave = nonNegativeNumber(raw.SpeedPerWave, DEFAULTS.SpeedPerWave),
        RewardCoins = math.floor(nonNegativeNumber(raw.RewardCoins, DEFAULTS.RewardCoins)),
        ContactDamage = positiveNumber(raw.ContactDamage, DEFAULTS.ContactDamage),
        WaveDelaySeconds = nonNegativeNumber(raw.WaveDelaySeconds, DEFAULTS.WaveDelaySeconds),
        SpawnRadius = positiveNumber(raw.SpawnRadius, DEFAULTS.SpawnRadius),
    }
end

return WaveSettings
