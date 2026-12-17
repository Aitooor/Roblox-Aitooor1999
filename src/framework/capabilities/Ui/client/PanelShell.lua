--!strict
-- PanelShell: the framed panel and its padded, listed content frame.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)
local Look = require(script.Parent.Look)

local function frameDecor(panel: Frame, theme: Theme.Spec)
    local constraint = Instance.new("UISizeConstraint")
    constraint.MinSize = Vector2.new(320, 260)
    constraint.MaxSize = Vector2.new(720, 560)
    constraint.Parent = panel

    local strokeColor = if theme.Style == "Ornate" then Look.ORNATE_GOLD else Look.colour(theme.Accent)
    local stroke = Instance.new("UIStroke")
    stroke.Color = strokeColor
    stroke.Thickness = if theme.Style == "Chunky"
        then math.max(3, theme.StrokeThickness)
        elseif theme.Style == "Ornate" then math.max(2, theme.StrokeThickness)
        else theme.StrokeThickness
    stroke.Transparency = if theme.Style == "Cyber" then 0.05 else 0.25
    stroke.Parent = panel

    local gradient = Instance.new("UIGradient")
    gradient.Rotation = 90
    gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(215, 215, 224)),
    })
    gradient.Parent = panel
end

local function ornateInner(panel: Frame, theme: Theme.Spec)
    local innerBorder = Instance.new("Frame")
    innerBorder.Name = "OrnateInner"
    innerBorder.Size = UDim2.new(1, -8, 1, -8)
    innerBorder.Position = UDim2.fromOffset(4, 4)
    innerBorder.BackgroundTransparency = 1
    innerBorder.ZIndex = 0
    innerBorder.Parent = panel

    local innerCorner = Instance.new("UICorner")
    innerCorner.CornerRadius = UDim.new(0, math.max(0, theme.Corner - 3))
    innerCorner.Parent = innerBorder

    local innerStroke = Instance.new("UIStroke")
    innerStroke.Color = Look.colour(theme.Accent)
    innerStroke.Thickness = 1
    innerStroke.Transparency = 0.35
    innerStroke.Parent = innerBorder
end

local function buildShell(theme: Theme.Spec): (Frame, Frame)
    local panel = Instance.new("Frame")
    panel.Name = "Panel"
    panel.AnchorPoint = Vector2.new(0.5, 0.5)
    panel.Position = UDim2.fromScale(0.5, 0.5)
    panel.Size = UDim2.fromScale(0.88, 0.74)
    panel.Visible = false
    Look.style(panel, theme, theme.Background)
    frameDecor(panel, theme)

    local content = Instance.new("Frame")
    content.Name = "Content"
    content.Size = UDim2.fromScale(1, 1)
    content.BackgroundTransparency = 1
    content.Parent = panel

    if theme.Style == "Ornate" then
        ornateInner(panel, theme)
    end

    local padding = Instance.new("UIPadding")
    padding.PaddingLeft = UDim.new(0, theme.Padding)
    padding.PaddingRight = UDim.new(0, theme.Padding)
    padding.PaddingTop = UDim.new(0, theme.Padding)
    padding.PaddingBottom = UDim.new(0, theme.Padding)
    padding.Parent = content

    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, theme.Spacing)
    layout.Parent = content
    return panel, content
end

return buildShell
