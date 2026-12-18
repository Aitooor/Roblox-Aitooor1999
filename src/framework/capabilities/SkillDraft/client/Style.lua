--!strict
-- Shared look-ups for the skill draft: rarity colours, fonts and corner radii.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)

local Style = {}

local RARITY_COLORS: { [string]: Color3 } = {
    Common = Color3.fromRGB(148, 160, 190),
    Rare = Color3.fromRGB(82, 204, 255),
    Epic = Color3.fromRGB(255, 196, 68),
}

local FONT_MAP: { [string]: Enum.Font } = {
    GothamBold = Enum.Font.GothamBold,
    FredokaOne = Enum.Font.FredokaOne,
    Merriweather = Enum.Font.Merriweather,
    Michroma = Enum.Font.Michroma,
}

local KEY_TO_INDEX: { [Enum.KeyCode]: number } = {
    [Enum.KeyCode.One] = 1,
    [Enum.KeyCode.Two] = 2,
    [Enum.KeyCode.Three] = 3,
}

function Style.colour(channels: Theme.Channel): Color3
    return Color3.fromRGB(channels[1], channels[2], channels[3])
end

function Style.font(name: Theme.FontName): Enum.Font
    return FONT_MAP[name] or Enum.Font.GothamBold
end

function Style.cornerRadius(theme: Theme.Spec, offset: number?): UDim
    if theme.Style == "Cyber" then
        return UDim.new(0, 0)
    end
    return UDim.new(0, math.max(0, theme.Corner + (offset or 0)))
end

function Style.rarityColor(rarity: any, theme: Theme.Spec): Color3
    return RARITY_COLORS[tostring(rarity)] or Style.colour(theme.Accent)
end

function Style.indexFor(keyCode: Enum.KeyCode): number?
    return KEY_TO_INDEX[keyCode]
end

return Style
