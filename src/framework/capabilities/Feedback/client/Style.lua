--!strict
-- Theme-to-Roblox conversions shared by the widget builders.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)

local FONT_MAP: { [string]: Enum.Font } = {
    GothamBold = Enum.Font.GothamBold,
    FredokaOne = Enum.Font.FredokaOne,
    Merriweather = Enum.Font.Merriweather,
    Michroma = Enum.Font.Michroma,
}

local Style = {}

function Style.colour(channels: Theme.Channel): Color3
    return Color3.fromRGB(channels[1], channels[2], channels[3])
end

function Style.fontEnum(name: Theme.FontName): Enum.Font
    return FONT_MAP[name] or Enum.Font.GothamBold
end

function Style.cornerRadius(theme: Theme.Spec, offset: number?): UDim
    if theme.Style == "Cyber" then
        return UDim.new(0, 2)
    end
    return UDim.new(0, math.max(4, theme.Corner + (offset or 0)))
end

return Style
