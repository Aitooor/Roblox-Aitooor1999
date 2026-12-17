--!strict
-- MeterBar (client): builds a single themed resource meter bar widget.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)
local Vitals = require(ReplicatedStorage.Framework.Capability.ResourceMeter.Vitals)

local MeterBar = {}

export type Widget = {
    spec: Vitals.MeterSpec,
    fill: Frame,
    label: TextLabel,
}

local FONT_MAP: { [string]: Enum.Font } = {
    GothamBold = Enum.Font.GothamBold,
    FredokaOne = Enum.Font.FredokaOne,
    Merriweather = Enum.Font.Merriweather,
    Michroma = Enum.Font.Michroma,
}

local function colour(channels: { number }): Color3
    return Color3.fromRGB(channels[1], channels[2], channels[3])
end

function MeterBar.create(
    parent: Instance,
    meter: Vitals.MeterSpec,
    theme: Theme.Spec,
    order: number,
    radius: number
): Widget
    local barColor = colour(meter.Color)
    local container = Instance.new("Frame")
    container.Name = `Meter_{meter.Id}`
    container.LayoutOrder = order
    container.Size = UDim2.fromOffset(280, 18)
    container.BackgroundColor3 = colour(theme.Background)
    container.BackgroundTransparency = 0.08
    container.BorderSizePixel = 0
    container.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius)
    corner.Parent = container

    if theme.StrokeThickness > 0 or theme.Style == "Cyber" or theme.Style == "Ornate" then
        local stroke = Instance.new("UIStroke")
        stroke.Color = barColor
        stroke.Thickness = if theme.StrokeThickness > 0 then math.max(1, theme.StrokeThickness * 0.5) else 1
        stroke.Transparency = 0.25
        stroke.Parent = container
    end

    local track = Instance.new("Frame")
    track.Name = "Track"
    track.Position = UDim2.fromOffset(2, 2)
    track.Size = UDim2.new(1, -4, 1, -4)
    track.BackgroundColor3 = colour(theme.Surface)
    track.BorderSizePixel = 0
    track.ClipsDescendants = true
    track.Parent = container

    local fill = Instance.new("Frame")
    fill.Name = "Fill"
    fill.Size = UDim2.fromScale(if meter.Max > 0 then math.clamp(meter.Start / meter.Max, 0, 1) else 0, 1)
    fill.BackgroundColor3 = barColor
    fill.BorderSizePixel = 0
    fill.Parent = track

    local label = Instance.new("TextLabel")
    label.Name = "MeterLabel"
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.Font = FONT_MAP[theme.Font] or Enum.Font.GothamBold
    label.TextSize = 11
    label.TextColor3 = colour(theme.Text)
    label.Text = `{meter.Title}: {math.round(meter.Start)} / {math.round(meter.Max)}`
    label.ZIndex = 2
    label.Parent = track

    return { spec = meter, fill = fill, label = label }
end

return MeterBar
