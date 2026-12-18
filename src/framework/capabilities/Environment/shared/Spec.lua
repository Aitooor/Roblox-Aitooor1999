--!strict
-- Pure lighting spec: day/night ambient and atmosphere, post-processing and the
-- length of a day. No Roblox API: colours are { r, g, b } triples.

local SpecPresets = require("./SpecPresets")
local SpecTypes = require("./SpecTypes")
local SpecValidator = require("./SpecValidator")

local Spec = {}

export type Palette = SpecTypes.Palette
export type Spec = SpecTypes.Spec

function Spec.normalise(config: any): Spec
    local configured = if type(config) == "table" then config.Environment else nil
    if configured == nil then
        configured = {}
    elseif type(configured) ~= "table" then
        error("config.Environment must be a table", 2)
    end

    local base = SpecPresets.resolveBase(configured.Preset)

    local correction = configured.Correction
    if correction == nil then
        correction = {}
    elseif type(correction) ~= "table" then
        error("Correction must be a table", 2)
    end

    return {
        DayLengthSeconds = SpecValidator.number(
            configured.DayLengthSeconds,
            base.DayLengthSeconds,
            "DayLengthSeconds",
            1,
            86400
        ),
        Day = SpecValidator.palette(configured.Day, base.Day, "Day"),
        Night = SpecValidator.palette(configured.Night, base.Night, "Night"),
        Bloom = SpecValidator.number(configured.Bloom, base.Bloom, "Bloom", 0, 10),
        Correction = {
            Brightness = SpecValidator.number(correction.Brightness, base.Correction.Brightness, "Brightness", -1, 1),
            Contrast = SpecValidator.number(correction.Contrast, base.Correction.Contrast, "Contrast", -1, 1),
            Saturation = SpecValidator.number(correction.Saturation, base.Correction.Saturation, "Saturation", -1, 1),
        },
    }
end

return Spec
