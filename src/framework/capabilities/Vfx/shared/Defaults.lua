--!strict
-- Built-in VFX preset definitions, types, and safe cloning helpers.

local Defaults = {}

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

local ENTRIES: { [string]: EffectSpec } = {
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

Defaults.Burst = ENTRIES.Burst

function Defaults.clone(spec: EffectSpec): EffectSpec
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

function Defaults.cloneAll(): { [string]: EffectSpec }
    local result: { [string]: EffectSpec } = {}
    for name, spec in pairs(ENTRIES) do
        result[name] = Defaults.clone(spec)
    end
    return result
end

function Defaults.get(name: any): EffectSpec?
    if type(name) ~= "string" then
        return nil
    end
    local spec = ENTRIES[name]
    if not spec then
        return nil
    end
    return Defaults.clone(spec)
end

function Defaults.names(): { string }
    local list: { string } = {}
    for name in pairs(ENTRIES) do
        table.insert(list, name)
    end
    table.sort(list)
    return list
end

return Defaults
