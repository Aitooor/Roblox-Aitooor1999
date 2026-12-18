--!strict
-- Style helpers for BossBar client UI.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)

local Style = {}

local FONT_MAP: { [string]: Enum.Font } = {
    GothamBold = Enum.Font.GothamBold,
    FredokaOne = Enum.Font.FredokaOne,
    Merriweather = Enum.Font.Merriweather,
    Michroma = Enum.Font.Michroma,
}

function Style.colour(channels: { number }): Color3
    return Color3.fromRGB(channels[1], channels[2], channels[3])
end

function Style.fontEnum(name: Theme.FontName): Enum.Font
    return FONT_MAP[name] or Enum.Font.GothamBold
end

function Style.radius(theme: Theme.Spec): number
    return if theme.Style == "Cyber" then 0 else math.max(4, theme.Corner)
end

function Style.addCorner(parent: GuiObject, cornerRadius: number)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, cornerRadius)
    corner.Parent = parent
end

function Style.makeLabel(
    parent: GuiObject,
    name: string,
    font: Enum.Font,
    textSize: number,
    color: Color3,
    text: string
): TextLabel
    local label = Instance.new("TextLabel")
    label.Name = name
    label.BackgroundTransparency = 1
    label.Font = font
    label.TextSize = textSize
    label.TextColor3 = color
    label.Text = text
    label.Parent = parent
    return label
end

return Style
