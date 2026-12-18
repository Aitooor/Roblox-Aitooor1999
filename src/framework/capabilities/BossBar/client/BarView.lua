--!strict
-- BarView constructs and updates the BossBar ScreenGui elements.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Spec = require(ReplicatedStorage.Framework.Capability.BossBar.Spec)
local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)
local Style = require(script.Parent.Style)

local BarView = {}

export type BarHandles = {
    gui: ScreenGui,
    container: Frame,
    titleLabel: TextLabel,
    fill: Frame,
    hpLabel: TextLabel,
}

function BarView.build(spec: Spec.Config, theme: Theme.Spec): BarHandles
    local player = Players.LocalPlayer
    local gui = Instance.new("ScreenGui")
    gui.Name = "BossBar"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = false
    gui.Parent = player:WaitForChild("PlayerGui")

    local font = Style.fontEnum(theme.Font)
    local radius = Style.radius(theme)

    local container = Instance.new("Frame")
    container.Name = "BossFrame"
    container.AnchorPoint = Vector2.new(0.5, 0)
    container.Position = UDim2.new(0.5, 0, 0, 68)
    container.Size = UDim2.fromOffset(spec.Width, 42)
    container.BackgroundColor3 = Style.colour(theme.Background)
    container.BackgroundTransparency = 0.08
    container.BorderSizePixel = 0
    container.Visible = false
    container.Parent = gui
    Style.addCorner(container, radius)

    if theme.StrokeThickness > 0 or theme.Style == "Cyber" or theme.Style == "Ornate" then
        local stroke = Instance.new("UIStroke")
        stroke.Color = Style.colour(spec.BarColor)
        stroke.Thickness = if theme.StrokeThickness > 0 then theme.StrokeThickness else 1
        stroke.Transparency = 0.2
        stroke.Parent = container
    end

    local titleLabel = Style.makeLabel(container, "BossTitle", font, 13, Style.colour(theme.Text), spec.Title)
    titleLabel.Position = UDim2.fromOffset(10, 2)
    titleLabel.Size = UDim2.new(1, -20, 0, 16)

    local track = Instance.new("Frame")
    track.Name = "Track"
    track.Position = UDim2.fromOffset(8, 20)
    track.Size = UDim2.new(1, -16, 0, 16)
    track.BackgroundColor3 = Style.colour(theme.Surface)
    track.BorderSizePixel = 0
    track.ClipsDescendants = true
    track.Parent = container
    Style.addCorner(track, math.max(2, radius - 2))

    local fill = Instance.new("Frame")
    fill.Name = "Fill"
    fill.Size = UDim2.fromScale(1, 1)
    fill.BackgroundColor3 = Style.colour(spec.BarColor)
    fill.BorderSizePixel = 0
    fill.Parent = track
    Style.addCorner(fill, math.max(2, radius - 2))

    local hpLabel = Style.makeLabel(track, "HpLabel", font, 12, Style.colour(theme.Text), "")
    hpLabel.Size = UDim2.fromScale(1, 1)
    hpLabel.ZIndex = 2

    return {
        gui = gui,
        container = container,
        titleLabel = titleLabel,
        fill = fill,
        hpLabel = hpLabel,
    }
end

return BarView
