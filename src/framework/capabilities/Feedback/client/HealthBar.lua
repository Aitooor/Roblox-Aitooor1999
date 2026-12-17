--!strict
-- Builds the bottom health bar; returns its fill frame and text label.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)
local Style = require(script.Parent.Style)

local function corner(parent: Instance, radius: UDim)
    local c = Instance.new("UICorner")
    c.CornerRadius = radius
    c.Parent = parent
end

return function(gui: ScreenGui, theme: Theme.Spec): (Frame, TextLabel)
    local frame = Instance.new("Frame")
    frame.Name = "HealthBar"
    frame.AnchorPoint = Vector2.new(0.5, 1)
    frame.Position = UDim2.new(0.5, 0, 1, -24)
    frame.Size = UDim2.fromOffset(280, 26)
    frame.BackgroundColor3 = Style.colour(theme.Background)
    frame.BackgroundTransparency = 0.08
    frame.BorderSizePixel = 0
    frame.Parent = gui
    corner(frame, Style.cornerRadius(theme, 0))

    local stroke = Instance.new("UIStroke")
    stroke.Color = Style.colour(theme.Accent)
    stroke.Thickness = theme.StrokeThickness
    stroke.Transparency = 0.2
    stroke.Parent = frame

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 3)
    pad.PaddingRight = UDim.new(0, 3)
    pad.PaddingTop = UDim.new(0, 3)
    pad.PaddingBottom = UDim.new(0, 3)
    pad.Parent = frame

    local track = Instance.new("Frame")
    track.Name = "Track"
    track.Size = UDim2.fromScale(1, 1)
    track.BackgroundColor3 = Style.colour(theme.Surface)
    track.BorderSizePixel = 0
    track.ClipsDescendants = true
    track.Parent = frame
    corner(track, Style.cornerRadius(theme, -2))

    local fill = Instance.new("Frame")
    fill.Name = "Fill"
    fill.Size = UDim2.fromScale(1, 1)
    fill.BackgroundColor3 = Color3.fromRGB(72, 208, 128)
    fill.BorderSizePixel = 0
    fill.Parent = track
    corner(fill, Style.cornerRadius(theme, -2))

    local textLabel = Instance.new("TextLabel")
    textLabel.Name = "Label"
    textLabel.Size = UDim2.fromScale(1, 1)
    textLabel.BackgroundTransparency = 1
    textLabel.Font = Style.fontEnum(theme.Font)
    textLabel.TextSize = 14
    textLabel.TextColor3 = Style.colour(theme.Text)
    textLabel.Text = "100 / 100"
    textLabel.ZIndex = 2
    textLabel.Parent = track

    local textStroke = Instance.new("UIStroke")
    textStroke.Color = Color3.fromRGB(0, 0, 0)
    textStroke.Thickness = 1
    textStroke.Transparency = 0.4
    textStroke.Parent = textLabel

    return fill, textLabel
end
