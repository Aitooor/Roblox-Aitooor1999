--!strict
-- Pure weather mode cycle and particle configuration presets.

export type WeatherConfig = {
    Mode: string,
    Enabled: boolean,
    Rate: number,
    Speed: number,
    Lifetime: number,
    Size: number,
    Color: { number },
    Acceleration: { number },
    LightEmission: number,
}

local Cycle = {}
local MODES: { string } = { "Clear", "Rain", "Snow", "Ash", "NeonSparks" }

local function make(
    mode: string,
    enabled: boolean,
    rate: number,
    speed: number,
    life: number,
    size: number,
    color: { number },
    accel: { number },
    light: number
): WeatherConfig
    return {
        Mode = mode,
        Enabled = enabled,
        Rate = rate,
        Speed = speed,
        Lifetime = life,
        Size = size,
        Color = color,
        Acceleration = accel,
        LightEmission = light,
    }
end

local CONFIGS: { [string]: WeatherConfig } = {
    Clear = make("Clear", false, 0, 0, 1, 0.1, { 255, 255, 255 }, { 0, 0, 0 }, 0),
    Rain = make("Rain", true, 180, 45, 1.2, 0.25, { 170, 210, 255 }, { 0, -60, 0 }, 0.1),
    Snow = make("Snow", true, 90, 8, 3.5, 0.45, { 245, 250, 255 }, { 2, -6, 1 }, 0.2),
    Ash = make("Ash", true, 75, 6, 3.0, 0.35, { 140, 130, 125 }, { 3, -3, -2 }, 0.05),
    NeonSparks = make("NeonSparks", true, 110, 16, 1.8, 0.4, { 100, 240, 255 }, { 0, 8, 0 }, 1),
}

function Cycle.defaultModes(): { string }
    return table.clone(MODES)
end

function Cycle.nextMode(modes: { string }, index: number): (number, string)
    assert(type(modes) == "table" and #modes > 0, "modes must be a non-empty array")
    local nextIndex = (math.floor(index) % #modes) + 1
    return nextIndex, modes[nextIndex]
end

function Cycle.configOf(mode: string): WeatherConfig
    return CONFIGS[mode] or CONFIGS.Clear
end

return Cycle
