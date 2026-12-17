--!strict
-- Pure theme: the colours, spacing and text sizes of the game's screens. No Roblox API, so the look
-- can be tested without a viewport, and the renderer is the only thing that turns these { r, g, b }
-- triples into Color3.
--
-- The defaults are deliberately plain and dark: a game overrides them through `Config.Ui` to match
-- its world, but the framework must not name any game's palette itself.

local Theme = {}

export type Channel = { number }
export type FontName = "GothamBold" | "FredokaOne" | "Merriweather" | "Michroma"
export type StyleName = "Sleek" | "Chunky" | "Ornate" | "Cyber"

export type Spec = {
    Title: string,
    Background: Channel,
    Surface: Channel,
    Accent: Channel,
    Text: Channel,
    Muted: Channel,
    Disabled: Channel,
    Spacing: number,
    Padding: number,
    Corner: number,
    RowHeight: number,
    TextSize: number,
    TitleSize: number,
    ButtonSize: number,
    Font: FontName,
    Style: StyleName,
    StrokeThickness: number,
}

local DEFAULTS: Spec = {
    Title = "MENU",
    Background = { 10, 12, 22 },
    Surface = { 22, 26, 44 },
    Accent = { 120, 220, 255 },
    Text = { 236, 244, 255 },
    Muted = { 148, 160, 190 },
    Disabled = { 92, 100, 124 },
    Spacing = 8,
    Padding = 16,
    Corner = 10,
    RowHeight = 46,
    TextSize = 16,
    TitleSize = 20,
    ButtonSize = 16,
    Font = "GothamBold",
    Style = "Sleek",
    StrokeThickness = 2,
}

local CHANNELS = {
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
        error(`{label} must be three channels`, 3)
    end
    local copy = { 0, 0, 0 }
    for index = 1, 3 do
        local component = (value :: { any })[index]
        if type(component) ~= "number" or component < 0 or component > 255 then
            error(`{label} channels must be numbers between 0 and 255`, 3)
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
        error(`{label} must be a number between {bounds.minimum} and {bounds.maximum}`, 3)
    end
    return value
end

local GROUPS = {
    "Background",
    "Surface",
    "Accent",
    "Text",
    "Muted",
    "Disabled",
}

-- A shallow clone would share the channel tables, and one game's screen would then be able to write
-- into another's palette. Every group is copied.
local function clone(spec: Spec): Spec
    local copy = table.clone(spec)
    for _, name in ipairs(GROUPS) do
        local group = (spec :: any)[name];
        (copy :: any)[name] = { group[1], group[2], group[3] }
    end
    return copy
end

-- A game's `Config.Ui` overrides the defaults; anything it leaves out stays default. A typo is an
-- error rather than a silent no-op, because a colour that silently does nothing is a bug you find
-- in a screenshot.
function Theme.normalise(config: any): Spec
    local configured = if type(config) == "table" then config.Ui else nil
    if configured == nil then
        return clone(DEFAULTS)
    end
    if type(configured) ~= "table" then
        error("Ui must be a table", 2)
    end

    local spec = clone(DEFAULTS)
    for key, value in pairs(configured :: { [string]: any }) do
        if CHANNELS[key] then
            (spec :: any)[key] = channel(value, `Ui.{key}`)
        elseif NUMBERS[key] then
            (spec :: any)[key] = number(value, (DEFAULTS :: any)[key], key)
        elseif key == "Title" then
            if type(value) ~= "string" or value == "" then
                error("Ui.Title must be a non-empty string", 2)
            end
            spec.Title = value
        elseif key == "Font" then
            if type(value) ~= "string" or not FONTS[value] then
                error("Ui.Font must be GothamBold, FredokaOne, Merriweather, or Michroma", 2)
            end
            spec.Font = value :: FontName
        elseif key == "Style" then
            if type(value) ~= "string" or not STYLES[value] then
                error("Ui.Style must be Sleek, Chunky, Ornate, or Cyber", 2)
            end
            spec.Style = value :: StyleName
        else
            error(`Ui.{key} is not a theme setting`, 2)
        end
    end
    return spec
end

return Theme
