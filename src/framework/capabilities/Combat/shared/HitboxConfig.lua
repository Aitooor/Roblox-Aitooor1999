--!strict
-- Resolves and validates Combat hitbox configuration against defaults.

local HitboxTypes = require("./HitboxTypes")

type Config = HitboxTypes.Config

local HitboxConfig = {}

local DEFAULTS: Config = {
    Damage = 25,
    Range = 9,
    ArcDegrees = 120,
    Cooldown = 0.45,
    Knockback = 42,
    KnockbackLift = 14,
    PvpEnabled = false,
}

local function positiveNumber(value: any, fallback: number): number
    if type(value) == "number" and value == value and value > 0 then
        return value
    end
    return fallback
end

local function nonNegativeNumber(value: any, fallback: number): number
    if type(value) == "number" and value == value and value >= 0 then
        return value
    end
    return fallback
end

function HitboxConfig.resolve(config: any): Config
    local raw = if type(config) == "table" then config.Combat else nil
    if type(raw) ~= "table" then
        return table.clone(DEFAULTS)
    end
    local arc = positiveNumber(raw.ArcDegrees, DEFAULTS.ArcDegrees)
    return {
        Damage = positiveNumber(raw.Damage, DEFAULTS.Damage),
        Range = positiveNumber(raw.Range, DEFAULTS.Range),
        ArcDegrees = math.clamp(arc, 1, 360),
        Cooldown = nonNegativeNumber(raw.Cooldown, DEFAULTS.Cooldown),
        Knockback = nonNegativeNumber(raw.Knockback, DEFAULTS.Knockback),
        KnockbackLift = nonNegativeNumber(raw.KnockbackLift, DEFAULTS.KnockbackLift),
        PvpEnabled = if type(raw.PvpEnabled) == "boolean" then raw.PvpEnabled else DEFAULTS.PvpEnabled,
    }
end

return HitboxConfig
