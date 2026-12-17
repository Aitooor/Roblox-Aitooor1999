--!strict
-- Builds the wave announcement banner; returns frame, title and subtitle labels.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)
local Style = require(script.Parent.Style)

local function text(
    parent: Instance,
    name: string,
    y: number,
    h: number,
    size: number,
    color: Color3,
    theme: Theme.Spec
)
    local label = Instance.new("TextLabel")
    label.Name = name
    label.Position = UDim2.fromOffset(12, y)
    label.Size = UDim2.new(1, -24, 0, h)
    label.BackgroundTransparency = 1
    label.Font = Style.fontEnum(theme.Font)
    label.TextSize = size
    label.TextColor3 = color
    label.Text = ""
    label.Parent = parent
    return label
end

return function(gui: ScreenGui, theme: Theme.Spec): (Frame, TextLabel, TextLabel)
    local banner = Instance.new("Frame")
    banner.Name = "AnnounceBanner"
    banner.AnchorPoint = Vector2.new(0.5, 0)
    banner.Position = UDim2.new(0.5, 0, 0, 86)
    banner.Size = UDim2.fromOffset(460, 82)
    banner.BackgroundColor3 = Style.colour(theme.Background)
    banner.BackgroundTransparency = 0.1
    banner.BorderSizePixel = 0
    banner.Visible = false
    banner.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = Style.cornerRadius(theme, 2)
    corner.Parent = banner

    local stroke = Instance.new("UIStroke")
    stroke.Color = Style.colour(theme.Accent)
    stroke.Thickness = theme.StrokeThickness
    stroke.Transparency = 0.15
    stroke.Parent = banner

    local titleLabel = text(banner, "Title", 10, 36, 26, Style.colour(theme.Accent), theme)
    local subtitleLabel = text(banner, "Subtitle", 46, 24, 16, Style.colour(theme.Text), theme)

    return banner, titleLabel, subtitleLabel
end
