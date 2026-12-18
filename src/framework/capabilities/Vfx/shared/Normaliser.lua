--!strict
-- Validates and merges user-supplied VFX config overrides onto built-in defaults.

local Defaults = require("./Defaults")

export type Kind = Defaults.Kind
export type Channel = Defaults.Channel
export type EffectSpec = Defaults.EffectSpec

local Normaliser = {}

local function positive(value: any, label: string): number
    if type(value) ~= "number" or value ~= value or value <= 0 then
        error(`{label} must be a positive number`, 3)
    end
    return value
end

local function nonNegative(value: any, label: string): number
    if type(value) ~= "number" or value ~= value or value < 0 then
        error(`{label} must be a non-negative number`, 3)
    end
    return value
end

local function normaliseColor(rawColor: any, fallback: Channel): Channel
    if type(rawColor) ~= "table" or #rawColor ~= 3 then
        return { fallback[1], fallback[2], fallback[3] }
    end
    return {
        math.clamp(tonumber(rawColor[1]) or fallback[1], 0, 255),
        math.clamp(tonumber(rawColor[2]) or fallback[2], 0, 255),
        math.clamp(tonumber(rawColor[3]) or fallback[3], 0, 255),
    }
end

local function normaliseEntry(name: string, raw: any, base: EffectSpec): EffectSpec
    local entry: any = raw
    local kind: Kind = if entry.Kind == "Shake" or entry.Kind == "Burst" then entry.Kind else base.Kind
    local duration = if entry.Duration == nil then base.Duration else entry.Duration
    local intensity = if entry.Intensity == nil then base.Intensity else entry.Intensity
    local radius = if entry.Radius == nil then base.Radius else entry.Radius
    local count = if entry.Count == nil then base.Count else entry.Count

    return {
        Name = name,
        Kind = kind,
        Duration = positive(duration, `{name}.Duration`),
        Intensity = nonNegative(intensity, `{name}.Intensity`),
        Radius = nonNegative(radius, `{name}.Radius`),
        Count = math.floor(nonNegative(count, `{name}.Count`)),
        Color = normaliseColor(entry.Color, base.Color),
    }
end

function Normaliser.normalise(config: any): { [string]: EffectSpec }
    local result: { [string]: EffectSpec } = Defaults.cloneAll()
    local overrides = if type(config) == "table" and type(config.Vfx) == "table" then config.Vfx else nil
    if not overrides then
        return result
    end

    for name, raw in pairs(overrides) do
        if type(name) == "string" and name ~= "" and type(raw) == "table" then
            local base = result[name] or Defaults.Burst
            result[name] = normaliseEntry(name, raw, base)
        end
    end

    return result
end

return Normaliser
