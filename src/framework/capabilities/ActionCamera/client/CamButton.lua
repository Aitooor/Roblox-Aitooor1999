--!strict
-- Themed CAM toggle button.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)

local CamButton = {}

local FONT_MAP: { [string]: Enum.Font } = {
    GothamBold = Enum.Font.GothamBold,
    FredokaOne = Enum.Font.FredokaOne,
    Merriweather = Enum.Font.Merriweather,
    Michroma = Enum.Font.Michroma,
}

local function colour(channels: Theme.Channel): Color3
    return Color3.fromRGB(channels[1], channels[2], channels[3])
end

local function fontEnum(name: Theme.FontName): Enum.Font
    return FONT_MAP[name] or Enum.Font.GothamBold
end

function CamButton.build(theme: Theme.Spec): (ScreenGui, TextButton)
    local player = Players.LocalPlayer
    local gui = Instance.new("ScreenGui")
    gui.Name = "ActionCameraUi"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = false
    gui.Parent = player:WaitForChild("PlayerGui")

    local btn = Instance.new("TextButton")
    btn.Name = "CamToggle"
    btn.AnchorPoint = Vector2.new(1, 1)
    btn.Position = UDim2.new(1, -184, 1, -24)
    btn.Size = UDim2.fromOffset(76, 48)
    btn.BackgroundColor3 = colour(theme.Surface)
    btn.BorderSizePixel = 0
    btn.Text = "CAM"
    btn.Font = fontEnum(theme.Font)
    btn.TextSize = theme.ButtonSize
    btn.TextColor3 = colour(theme.Text)
    btn.Selectable = true
    btn.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, if theme.Style == "Cyber" then 0 else math.max(4, theme.Corner))
    corner.Parent = btn

    if theme.StrokeThickness > 0 or theme.Style == "Cyber" or theme.Style == "Ornate" then
        local stroke = Instance.new("UIStroke")
        stroke.Color = colour(theme.Accent)
        stroke.Thickness = if theme.StrokeThickness > 0 then theme.StrokeThickness else 1
        stroke.Transparency = 0.25
        stroke.Parent = btn
    end

    return gui, btn
end

return CamButton
