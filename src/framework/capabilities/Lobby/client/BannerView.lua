--!strict
-- BannerView: constructs and styles the Lobby status banner UI.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)

local BannerView = {}

local FONT_MAP: { [string]: Enum.Font } = {
    GothamBold = Enum.Font.GothamBold,
    FredokaOne = Enum.Font.FredokaOne,
    Merriweather = Enum.Font.Merriweather,
    Michroma = Enum.Font.Michroma,
}

function BannerView.colour(channels: Theme.Channel): Color3
    return Color3.fromRGB(channels[1], channels[2], channels[3])
end

function BannerView.fontEnum(name: Theme.FontName): Enum.Font
    return FONT_MAP[name] or Enum.Font.GothamBold
end

function BannerView.build(theme: Theme.Spec): (ScreenGui, Frame, TextLabel, TextButton)
    local player = Players.LocalPlayer
    local gui = Instance.new("ScreenGui")
    gui.Name = "LobbyBanner"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = false
    gui.Parent = player:WaitForChild("PlayerGui")

    local font = BannerView.fontEnum(theme.Font)
    local radius = if theme.Style == "Cyber" then 0 else math.max(4, theme.Corner)

    local banner = Instance.new("Frame")
    banner.Name = "Banner"
    banner.AnchorPoint = Vector2.new(0.5, 0)
    banner.Position = UDim2.new(0.5, 0, 0, 68)
    banner.Size = UDim2.fromOffset(380, 42)
    banner.BackgroundColor3 = BannerView.colour(theme.Background)
    banner.BackgroundTransparency = 0.08
    banner.BorderSizePixel = 0
    banner.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius)
    corner.Parent = banner

    if theme.StrokeThickness > 0 or theme.Style == "Cyber" or theme.Style == "Ornate" then
        local stroke = Instance.new("UIStroke")
        stroke.Color = BannerView.colour(theme.Accent)
        stroke.Thickness = if theme.StrokeThickness > 0 then theme.StrokeThickness else 1
        stroke.Transparency = 0.2
        stroke.Parent = banner
    end

    local statusLabel = Instance.new("TextLabel")
    statusLabel.Name = "Status"
    statusLabel.Position = UDim2.fromOffset(12, 0)
    statusLabel.Size = UDim2.fromOffset(252, 42)
    statusLabel.BackgroundTransparency = 1
    statusLabel.Font = font
    statusLabel.TextSize = 14
    statusLabel.TextColor3 = BannerView.colour(theme.Text)
    statusLabel.TextXAlignment = Enum.TextXAlignment.Left
    statusLabel.Text = "LOBBY  WAITING FOR PLAYERS"
    statusLabel.Parent = banner

    local readyBtn = Instance.new("TextButton")
    readyBtn.Name = "ReadyButton"
    readyBtn.AnchorPoint = Vector2.new(1, 0.5)
    readyBtn.Position = UDim2.fromScale(0.97, 0.5)
    readyBtn.Size = UDim2.fromOffset(96, 28)
    readyBtn.BackgroundColor3 = BannerView.colour(theme.Surface)
    readyBtn.BorderSizePixel = 0
    readyBtn.Font = font
    readyBtn.TextSize = 13
    readyBtn.TextColor3 = BannerView.colour(theme.Accent)
    readyBtn.Text = "READY"
    readyBtn.Parent = banner

    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, math.max(2, radius - 2))
    btnCorner.Parent = readyBtn

    return gui, banner, statusLabel, readyBtn
end

return BannerView
