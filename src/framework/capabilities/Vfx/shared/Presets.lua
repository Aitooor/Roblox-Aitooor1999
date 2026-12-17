--!strict
-- Pure VFX presets: defines deterministic effect specs (Burst, Shake, LevelUp, Unlock)
-- and pure camera-shake falloff maths for headless verification.

local Presets = {}

export type Kind = "Burst" | "Shake"
export type Channel = { number }

export type EffectSpec = {
    Name: string,
    Kind: Kind,
    Duration: number,
    Intensity: number,
    Radius: number,
    Count: number,
    Color: Channel,
}

local DEFAULTS: { [string]: EffectSpec } = {
    Burst = {
        Name = "Burst",
        Kind = "Burst",
        Duration = 0.35,
        Intensity = 0,
        Radius = 4,
        Count = 6,
        Color = { 255, 220, 96 },
    },
    Shake = {
        Name = "Shake",
        Kind = "Shake",
        Duration = 0.25,
        Intensity = 0.35,
        Radius = 0,
        Count = 0,
        Color = { 255, 255, 255 },
    },
    LevelUp = {
        Name = "LevelUp",
        Kind = "Burst",
        Duration = 0.55,
        Intensity = 0.2,
        Radius = 6,
        Count = 10,
        Color = { 110, 240, 175 },
    },
    Unlock = {
        Name = "Unlock",
        Kind = "Burst",
        Duration = 0.45,
        Intensity = 0.15,
        Radius = 5,
        Count = 8,
        Color = { 120, 200, 255 },
    },
}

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

local function cloneSpec(spec: EffectSpec): EffectSpec
    return {
        Name = spec.Name,
        Kind = spec.Kind,
        Duration = spec.Duration,
        Intensity = spec.Intensity,
        Radius = spec.Radius,
        Count = spec.Count,
        Color = { spec.Color[1], spec.Color[2], spec.Color[3] },
    }
end

function Presets.get(name: any): EffectSpec?
    if type(name) ~= "string" then
        return nil
    end
    local spec = DEFAULTS[name]
    if not spec then
        return nil
    end
    return cloneSpec(spec)
end

function Presets.names(): { string }
    local list: { string } = {}
    for name in pairs(DEFAULTS) do
        table.insert(list, name)
    end
    table.sort(list)
    return list
end

function Presets.normalise(config: any): { [string]: EffectSpec }
    local result: { [string]: EffectSpec } = {}
    for name, spec in pairs(DEFAULTS) do
        result[name] = cloneSpec(spec)
    end

    local overrides = if type(config) == "table" and type(config.Vfx) == "table" then config.Vfx else nil
    if not overrides then
        return result
    end

    for name, raw in pairs(overrides) do
        if type(name) == "string" and name ~= "" and type(raw) == "table" then
            local entry: any = raw
            local base = result[name] or DEFAULTS.Burst
            local kind: Kind = if entry.Kind == "Shake" or entry.Kind == "Burst" then entry.Kind else base.Kind
            local rawColor = entry.Color
            local color = if type(rawColor) == "table" and #rawColor == 3
                then {
                    math.clamp(tonumber(rawColor[1]) or base.Color[1], 0, 255),
                    math.clamp(tonumber(rawColor[2]) or base.Color[2], 0, 255),
                    math.clamp(tonumber(rawColor[3]) or base.Color[3], 0, 255),
                }
                else { base.Color[1], base.Color[2], base.Color[3] }
            result[name] = {
                Name = name,
                Kind = kind,
                Duration = positive(if entry.Duration == nil then base.Duration else entry.Duration, `{name}.Duration`),
                Intensity = nonNegative(
                    if entry.Intensity == nil then base.Intensity else entry.Intensity,
                    `{name}.Intensity`
                ),
                Radius = nonNegative(if entry.Radius == nil then base.Radius else entry.Radius, `{name}.Radius`),
                Count = math.floor(nonNegative(if entry.Count == nil then base.Count else entry.Count, `{name}.Count`)),
                Color = color,
            }
        end
    end

    return result
end

function Presets.shakeOffset(elapsed: number, duration: number, intensity: number, seed: number?): (number, number)
    if duration <= 0 or intensity <= 0 or elapsed < 0 or elapsed >= duration then
        return 0, 0
    end
    local progress = elapsed / duration
    local falloff = 1 - progress
    local phase = (elapsed * 55) + (seed or 0)
    local x = math.sin(phase) * intensity * falloff
    local y = math.cos(phase * 1.37) * intensity * falloff
    return x, y
end

return Presets
