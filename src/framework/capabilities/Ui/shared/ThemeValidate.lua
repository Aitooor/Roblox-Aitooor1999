--!strict
-- Pure validation rules and field-level override application for Theme.Spec.

local ThemeDefaults = require("./ThemeDefaults")

type Channel = ThemeDefaults.Channel
type FontName = ThemeDefaults.FontName
type StyleName = ThemeDefaults.StyleName
type Spec = ThemeDefaults.Spec

local CHANNELS: { [string]: boolean } = {
    Background = true,
    Surface = true,
    Accent = true,
    Text = true,
    Muted = true,
    Disabled = true,
}

local NUMBERS: { [string]: { minimum: number, maximum: number } } = {
    Spacing = { minimum = 0, maximum = 40 },
    Padding = { minimum = 0, maximum = 64 },
    Corner = { minimum = 0, maximum = 32 },
    RowHeight = { minimum = 24, maximum = 120 },
    TextSize = { minimum = 8, maximum = 48 },
    TitleSize = { minimum = 8, maximum = 48 },
    ButtonSize = { minimum = 8, maximum = 48 },
    StrokeThickness = { minimum = 0, maximum = 6 },
}

local FONTS: { [string]: boolean } = {
    GothamBold = true,
    FredokaOne = true,
    Merriweather = true,
    Michroma = true,
}

local STYLES: { [string]: boolean } = {
    Sleek = true,
    Chunky = true,
    Ornate = true,
    Cyber = true,
}

local function channel(value: any, label: string): Channel
    if type(value) ~= "table" or #value ~= 3 then
        error(`{label} must be three channels`, 4)
    end
    local copy = { 0, 0, 0 }
    for index = 1, 3 do
        local component = (value :: { any })[index]
        if type(component) ~= "number" or component < 0 or component > 255 then
            error(`{label} channels must be numbers between 0 and 255`, 4)
        end
        copy[index] = component
    end
    return copy
end

local function number(value: any, fallback: number, label: string): number
    if value == nil then
        return fallback
    end
    local bounds = NUMBERS[label]
    if type(value) ~= "number" or value < bounds.minimum or value > bounds.maximum then
        error(`{label} must be a number between {bounds.minimum} and {bounds.maximum}`, 4)
    end
    return value
end

local ThemeValidate = {}

function ThemeValidate.applyEntry(spec: Spec, key: string, value: any)
    if CHANNELS[key] then
        (spec :: any)[key] = channel(value, `Ui.{key}`)
    elseif NUMBERS[key] then
        (spec :: any)[key] = number(value, (ThemeDefaults.DEFAULTS :: any)[key], key)
    elseif key == "Title" then
        if type(value) ~= "string" or value == "" then
            error("Ui.Title must be a non-empty string", 3)
        end
        spec.Title = value
    elseif key == "Font" then
        if type(value) ~= "string" or not FONTS[value] then
            error("Ui.Font must be GothamBold, FredokaOne, Merriweather, or Michroma", 3)
        end
        spec.Font = value :: FontName
    elseif key == "Style" then
        if type(value) ~= "string" or not STYLES[value] then
            error("Ui.Style must be Sleek, Chunky, Ornate, or Cyber", 3)
        end
        spec.Style = value :: StyleName
    else
        error(`Ui.{key} is not a theme setting`, 3)
    end
end

return ThemeValidate
