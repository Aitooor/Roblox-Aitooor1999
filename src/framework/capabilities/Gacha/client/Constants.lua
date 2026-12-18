--!strict
-- Shared theme constants and color helper for Gacha client UI.

local Constants = {}

Constants.FONT_MAP = {
    GothamBold = Enum.Font.GothamBold,
    FredokaOne = Enum.Font.FredokaOne,
    Merriweather = Enum.Font.Merriweather,
    Michroma = Enum.Font.Michroma,
} :: { [string]: Enum.Font }

Constants.RARITY_COLORS = {
    Common = { 160, 170, 190 },
    Rare = { 80, 165, 255 },
    Epic = { 190, 95, 255 },
    Legendary = { 255, 195, 60 },
} :: { [string]: { number } }

function Constants.color3(channels: { number }): Color3
    return Color3.fromRGB(channels[1], channels[2], channels[3])
end

return Constants
