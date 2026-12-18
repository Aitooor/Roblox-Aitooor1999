--!strict
-- Theme channel and font conversion helpers for the Tutorial onboarding pill.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)

local Style = {}

local FONT_MAP: { [string]: Enum.Font } = {
    GothamBold = Enum.Font.GothamBold,
    FredokaOne = Enum.Font.FredokaOne,
    Merriweather = Enum.Font.Merriweather,
    Michroma = Enum.Font.Michroma,
}

function Style.colour(channels: Theme.Channel): Color3
    return Color3.fromRGB(channels[1], channels[2], channels[3])
end

function Style.fontEnum(name: Theme.FontName): Enum.Font
    return FONT_MAP[name] or Enum.Font.GothamBold
end

return Style
