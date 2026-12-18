--!strict
-- Pure theme: the colours, spacing and text sizes of the game's screens. No Roblox API, so the look
-- can be tested without a viewport, and the renderer is the only thing that turns these { r, g, b }
-- triples into Color3.
--
-- The defaults are deliberately plain and dark: a game overrides them through `Config.Ui` to match
-- its world, but the framework must not name any game's palette itself.

local ThemeDefaults = require("./ThemeDefaults")
local ThemeValidate = require("./ThemeValidate")

local Theme = {}

export type Channel = ThemeDefaults.Channel
export type FontName = ThemeDefaults.FontName
export type StyleName = ThemeDefaults.StyleName
export type Spec = ThemeDefaults.Spec

-- A game's `Config.Ui` overrides the defaults; anything it leaves out stays default. A typo is an
-- error rather than a silent no-op, because a colour that silently does nothing is a bug you find
-- in a screenshot.
function Theme.normalise(config: any): Spec
    local configured = if type(config) == "table" then config.Ui else nil
    if configured == nil then
        return ThemeDefaults.clone(ThemeDefaults.DEFAULTS)
    end
    if type(configured) ~= "table" then
        error("Ui must be a table", 2)
    end

    local spec = ThemeDefaults.clone(ThemeDefaults.DEFAULTS)
    for key, value in pairs(configured :: { [string]: any }) do
        ThemeValidate.applyEntry(spec, key, value)
    end
    return spec
end

return Theme
