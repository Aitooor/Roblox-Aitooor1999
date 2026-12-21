--!strict
-- Pure theme defaults and type definitions. No Roblox API, so the look can be tested without a
-- viewport, and the renderer is the only thing that turns { r, g, b } triples into Color3.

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

local ThemeDefaults = {}

ThemeDefaults.DEFAULTS = {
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
} :: Spec

-- Official Aitooor1999 modal/menu palette (TIENDA / PREMIOS reference).
ThemeDefaults.ARCADE_PURPLE = {
    Title = "MENU",
    Background = { 17, 19, 49 },
    Surface = { 69, 39, 122 },
    Accent = { 188, 136, 255 },
    Text = { 255, 255, 255 },
    Muted = { 185, 173, 212 },
    Disabled = { 104, 96, 136 },
    Spacing = 8,
    Padding = 16,
    Corner = 14,
    RowHeight = 46,
    TextSize = 16,
    TitleSize = 20,
    ButtonSize = 16,
    Font = "GothamBold",
    Style = "Chunky",
    StrokeThickness = 2,
} :: Spec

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
function ThemeDefaults.clone(spec: Spec): Spec
    local copy = table.clone(spec)
    for _, name in ipairs(GROUPS) do
        local group = (spec :: any)[name];
        (copy :: any)[name] = { group[1], group[2], group[3] }
    end
    return copy
end

return ThemeDefaults
