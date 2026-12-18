--!strict
-- Default lighting spec and named environment presets.

local SpecTypes = require("./SpecTypes")

local SpecPresets = {}

SpecPresets.DEFAULTS = {
    DayLengthSeconds = 240,
    Day = { ClockTime = 12, Ambient = { 128, 128, 128 }, Atmosphere = { 199, 216, 255 }, Density = 0.30 },
    Night = { ClockTime = 0, Ambient = { 24, 28, 48 }, Atmosphere = { 12, 16, 34 }, Density = 0.44 },
    Bloom = 0.6,
    Correction = { Brightness = 0, Contrast = 0.05, Saturation = 0.12 },
} :: SpecTypes.Spec

SpecPresets.PRESETS = {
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
} :: { [string]: SpecTypes.Spec }

function SpecPresets.resolveBase(presetName: any): SpecTypes.Spec
    if presetName == nil then
        return SpecPresets.DEFAULTS
    end
    if type(presetName) ~= "string" then
        error("Preset must be a string", 3)
    end
    local preset = SpecPresets.PRESETS[presetName]
    if preset == nil then
        error(`Unknown Environment Preset: {presetName}`, 3)
    end
    return preset
end

return SpecPresets
