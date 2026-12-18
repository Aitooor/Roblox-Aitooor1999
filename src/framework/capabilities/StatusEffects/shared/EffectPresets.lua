--!strict
-- EffectPresets: built-in buff/debuff presets and config normalisation.

local EffectTypes = require("./EffectTypes")

type EffectSpec = EffectTypes.EffectSpec
type Config = EffectTypes.Config

local function def(
    id: string,
    title: string,
    icon: string,
    kind: string,
    dur: number,
    maxS: number,
    stats: { [string]: number },
    dot: number,
    color: { number }
): EffectSpec
    return {
        Id = id,
        Title = title,
        Icon = icon,
        Kind = kind,
        Duration = dur,
        MaxStacks = maxS,
        Stats = stats,
        DotDamage = dot,
        DotInterval = 1,
        Color = color,
    }
end

local PRESETS: { [string]: EffectSpec } = {
    speed = def("speed", "Speed", "SPD", "buff", 8, 1, { MoveSpeed = 1.35 }, 0, { 70, 230, 140 }),
    frenzy = def("frenzy", "Frenzy", "FRZ", "buff", 6, 1, { AttackSpeed = 1.5, Damage = 1.25 }, 0, { 255, 195, 45 }),
    shield = def("shield", "Shield", "SHD", "buff", 10, 1, { DamageTaken = 0.5 }, 0, { 90, 200, 255 }),
    luck = def("luck", "Luck", "LCK", "buff", 12, 1, { Luck = 1.5 }, 0, { 255, 220, 80 }),
    burn = def("burn", "Burn", "BRN", "debuff", 5, 1, {}, 5, { 255, 95, 65 }),
    freeze = def("freeze", "Freeze", "ICE", "debuff", 4, 1, { MoveSpeed = 0.6 }, 0, { 175, 110, 255 }),
    poison = def("poison", "Poison", "PSN", "debuff", 6, 5, {}, 3, { 195, 75, 235 }),
}

local function mergeStats(base: EffectSpec?, rawStats: any): { [string]: number }
    local stats: { [string]: number } = if base then table.clone(base.Stats) else {}
    if type(rawStats) == "table" then
        for k, v in pairs(rawStats) do
            if type(k) == "string" and type(v) == "number" then
                stats[k] = v
            end
        end
    end
    return stats
end

local function num(v: any, minVal: number, fallback: number): number
    return if type(v) == "number" and v >= minVal then v else fallback
end

local function cloneSpec(id: string, raw: any, base: EffectSpec?): EffectSpec
    local fallbackIcon = if base then base.Icon else string.upper(string.sub(id, 1, 3))
    local kind = if raw.Kind == "debuff" or raw.Kind == "buff" then raw.Kind elseif base then base.Kind else "buff"
    return {
        Id = id,
        Title = if type(raw.Title) == "string" then raw.Title elseif base then base.Title else id,
        Icon = if type(raw.Icon) == "string" then raw.Icon else fallbackIcon,
        Kind = kind,
        Duration = num(raw.Duration, 0.01, if base then base.Duration else 5),
        MaxStacks = math.floor(num(raw.MaxStacks, 1, if base then base.MaxStacks else 1)),
        Stats = mergeStats(base, raw.Stats),
        DotDamage = num(raw.DotDamage, 0, if base then base.DotDamage else 0),
        DotInterval = num(raw.DotInterval, 0.05, if base then base.DotInterval else 1),
        Color = if type(raw.Color) == "table" then raw.Color elseif base then base.Color else nil,
    }
end

local EffectPresets = {}

function EffectPresets.normalise(config: any): Config
    local effects: { [string]: EffectSpec } = {}
    for id, spec in pairs(PRESETS) do
        effects[id] = cloneSpec(id, spec, nil)
    end
    if type(config) == "table" and type(config.Effects) == "table" then
        for id, raw in pairs(config.Effects) do
            if type(id) == "string" and type(raw) == "table" then
                effects[id] = cloneSpec(id, raw, effects[id])
            end
        end
    end
    return { Effects = effects }
end

return EffectPresets
