--!strict
-- Builds the top stats panel frame with its title.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)
local Label = require(script.Parent.Label)
local Style = require(script.Parent.Style)

return function(gui: ScreenGui, title: string, theme: Theme.Spec): Frame
    local panel = Instance.new("Frame")
    panel.Name = "Stats"
    panel.AnchorPoint = Vector2.new(0.5, 0)
    panel.Position = UDim2.new(0.5, 0, 0, 12)
    panel.AutomaticSize = Enum.AutomaticSize.XY
    panel.Size = UDim2.fromOffset(0, 44)
    panel.BackgroundColor3 = Style.colour(theme.Background)
    panel.BackgroundTransparency = 0.08
    panel.BorderSizePixel = 0
    panel.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = Style.cornerRadius(theme, 2)
    corner.Parent = panel

    local gradient = Instance.new("UIGradient")
    gradient.Rotation = 90
    gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(215, 215, 215)),
    })
    gradient.Parent = panel

    local stroke = Instance.new("UIStroke")
    stroke.Color = Style.colour(theme.Accent)
    stroke.Thickness = theme.StrokeThickness
    stroke.Transparency = 0.2
    stroke.Parent = panel

    local padding = Instance.new("UIPadding")
    padding.PaddingLeft = UDim.new(0, 16)
    padding.PaddingTop = UDim.new(0, 6)
    padding.PaddingRight = UDim.new(0, 16)
    padding.PaddingBottom = UDim.new(0, 6)
    padding.Parent = panel

    local layout = Instance.new("UIListLayout")
    layout.FillDirection = Enum.FillDirection.Horizontal
    layout.VerticalAlignment = Enum.VerticalAlignment.Center
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 16)
    layout.Parent = panel

    local titleLabel = Label(panel, 1, 15, Style.colour(theme.Text), Style.fontEnum(theme.Font))
    titleLabel.Text = string.upper(title)

    return panel
end
