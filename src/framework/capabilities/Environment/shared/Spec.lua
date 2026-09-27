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

    local correction = configured.Correction
    if correction == nil then
        correction = {}
    elseif type(correction) ~= "table" then
        error("Correction must be a table", 2)
    end

    return {
        DayLengthSeconds = number(configured.DayLengthSeconds, DEFAULTS.DayLengthSeconds, "DayLengthSeconds", 1, 86400),
        Day = palette(configured.Day, DEFAULTS.Day, "Day"),
        Night = palette(configured.Night, DEFAULTS.Night, "Night"),
        Bloom = number(configured.Bloom, DEFAULTS.Bloom, "Bloom", 0, 10),
        Correction = {
            Brightness = number(correction.Brightness, DEFAULTS.Correction.Brightness, "Brightness", -1, 1),
            Contrast = number(correction.Contrast, DEFAULTS.Correction.Contrast, "Contrast", -1, 1),
            Saturation = number(correction.Saturation, DEFAULTS.Correction.Saturation, "Saturation", -1, 1),
        },
    }
end

return Spec
