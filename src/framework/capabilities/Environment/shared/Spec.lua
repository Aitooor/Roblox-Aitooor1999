--!strict
-- Pure lighting spec: day/night ambient and atmosphere, post-processing and the
-- length of a day. No Roblox API: colours are { r, g, b } triples.

local Spec = {}

export type Palette = {
    ClockTime: number,
    Ambient: { number },
    Atmosphere: { number },
    Density: number,
}

export type Spec = {
    DayLengthSeconds: number,
    Day: Palette,
    Night: Palette,
    Bloom: number,
    Correction: { Brightness: number, Contrast: number, Saturation: number },
}

local DEFAULTS: Spec = {
    DayLengthSeconds = 240,
    Day = { ClockTime = 12, Ambient = { 128, 128, 128 }, Atmosphere = { 199, 216, 255 }, Density = 0.30 },
    Night = { ClockTime = 0, Ambient = { 24, 28, 48 }, Atmosphere = { 12, 16, 34 }, Density = 0.44 },
    Bloom = 0.6,
    Correction = { Brightness = 0, Contrast = 0.05, Saturation = 0.12 },
}

local PRESETS: { [string]: Spec } = {
    Cyber = {
        DayLengthSeconds = 360,
        Day = { ClockTime = 20, Ambient = { 26, 22, 54 }, Atmosphere = { 48, 28, 96 }, Density = 0.42 },
        Night = { ClockTime = 1, Ambient = { 14, 16, 38 }, Atmosphere = { 18, 24, 68 }, Density = 0.52 },
        Bloom = 1.4,
        Correction = { Brightness = -0.04, Contrast = 0.18, Saturation = 0.28 },
    },
    Dungeon = {
        DayLengthSeconds = 480,
        Day = { ClockTime = 17.5, Ambient = { 36, 32, 42 }, Atmosphere = { 58, 48, 66 }, Density = 0.48 },
        Night = { ClockTime = 0, Ambient = { 16, 14, 22 }, Atmosphere = { 22, 18, 30 }, Density = 0.62 },
        Bloom = 0.85,
        Correction = { Brightness = -0.06, Contrast = 0.16, Saturation = -0.08 },
    },
    Sunset = {
        DayLengthSeconds = 300,
        Day = { ClockTime = 17.75, Ambient = { 156, 112, 92 }, Atmosphere = { 255, 168, 118 }, Density = 0.34 },
        Night = { ClockTime = 22.5, Ambient = { 34, 24, 48 }, Atmosphere = { 48, 26, 62 }, Density = 0.46 },
        Bloom = 0.9,
        Correction = { Brightness = 0.02, Contrast = 0.10, Saturation = 0.22 },
    },
    Candy = {
        DayLengthSeconds = 240,
        Day = { ClockTime = 13, Ambient = { 168, 148, 176 }, Atmosphere = { 255, 208, 236 }, Density = 0.22 },
        Night = { ClockTime = 23, Ambient = { 62, 48, 92 }, Atmosphere = { 118, 86, 164 }, Density = 0.34 },
        Bloom = 0.8,
        Correction = { Brightness = 0.05, Contrast = 0.06, Saturation = 0.26 },
    },
    Volcano = {
        DayLengthSeconds = 300,
        Day = { ClockTime = 16, Ambient = { 110, 68, 52 }, Atmosphere = { 196, 98, 56 }, Density = 0.46 },
        Night = { ClockTime = 2, Ambient = { 46, 20, 16 }, Atmosphere = { 96, 32, 20 }, Density = 0.56 },
        Bloom = 1.1,
        Correction = { Brightness = -0.02, Contrast = 0.20, Saturation = 0.18 },
    },
}

local function channels(value: any, fallback: { number }, label: string): { number }
    if value == nil then
        return table.clone(fallback)
    end
    if type(value) ~= "table" or #value ~= 3 then
        error(`{label} must be three channels`, 3)
    end
    for index = 1, 3 do
        local channel = value[index]
        if type(channel) ~= "number" or channel < 0 or channel > 255 then
            error(`{label} channels must be numbers between 0 and 255`, 3)
        end
    end
    return { value[1], value[2], value[3] }
end

local function number(value: any, fallback: number, label: string, minimum: number, maximum: number): number
    if value == nil then
        return fallback
    end
    if type(value) ~= "number" or value < minimum or value > maximum then
        error(`{label} must be a number between {minimum} and {maximum}`, 3)
    end
    return value
end

local function palette(configured: any, fallback: Palette, label: string): Palette
    if configured == nil then
        return fallback
    end
    if type(configured) ~= "table" then
        error(`{label} must be a table`, 3)
    end
    return {
        ClockTime = number(configured.ClockTime, fallback.ClockTime, `{label}.ClockTime`, 0, 24),
        Ambient = channels(configured.Ambient, fallback.Ambient, `{label}.Ambient`),
        Atmosphere = channels(configured.Atmosphere, fallback.Atmosphere, `{label}.Atmosphere`),
        Density = number(configured.Density, fallback.Density, `{label}.Density`, 0, 1),
    }
end

function Spec.normalise(config: any): Spec
    local configured = if type(config) == "table" then config.Environment else nil
    if configured == nil then
        configured = {}
    elseif type(configured) ~= "table" then
        error("config.Environment must be a table", 2)
    end

    local base = DEFAULTS
    if configured.Preset ~= nil then
        if type(configured.Preset) ~= "string" then
            error("Preset must be a string", 2)
        end
        local preset = PRESETS[configured.Preset]
        if preset == nil then
            error(`Unknown Environment Preset: {configured.Preset}`, 2)
        end
        base = preset
    end

    local correction = configured.Correction
    if correction == nil then
        correction = {}
    elseif type(correction) ~= "table" then
        error("Correction must be a table", 2)
    end

    return {
        DayLengthSeconds = number(configured.DayLengthSeconds, base.DayLengthSeconds, "DayLengthSeconds", 1, 86400),
        Day = palette(configured.Day, base.Day, "Day"),
        Night = palette(configured.Night, base.Night, "Night"),
        Bloom = number(configured.Bloom, base.Bloom, "Bloom", 0, 10),
        Correction = {
            Brightness = number(correction.Brightness, base.Correction.Brightness, "Brightness", -1, 1),
            Contrast = number(correction.Contrast, base.Correction.Contrast, "Contrast", -1, 1),
            Saturation = number(correction.Saturation, base.Correction.Saturation, "Saturation", -1, 1),
        },
    }
end

return Spec
