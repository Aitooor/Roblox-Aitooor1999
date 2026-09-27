--!strict
-- Builds the HUD entirely in code and keeps it in sync with server state.
-- The HUD only reflects truth; it never decides it.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage.Shared.Config)
local Util = require(ReplicatedStorage.Shared.Util)
local Remotes = require(ReplicatedStorage.Shared.Remotes)

local HudController = {}

type Labels = {
    coins: TextLabel,
    orbs: TextLabel,
}

local player = Players.LocalPlayer

local function newLabel(parent: Instance, order: number, color: Color3, textSize: number): TextLabel
    local label = Instance.new("TextLabel")
    label.LayoutOrder = order
    label.BackgroundTransparency = 1
    label.Size = UDim2.new(1, 0, 0, textSize + 4)
    label.Font = Enum.Font.GothamBold
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextYAlignment = Enum.TextYAlignment.Center
    label.TextSize = textSize
    label.TextColor3 = color
    label.Text = ""
    label.Parent = parent
    return label
end

local function buildHud(): Labels
    local gui = Instance.new("ScreenGui")
    gui.Name = "Hud"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.Parent = player:WaitForChild("PlayerGui")

    local panel = Instance.new("Frame")
    panel.Name = "Stats"
    panel.Position = UDim2.fromOffset(24, 24)
    panel.Size = UDim2.fromOffset(250, 118)
    panel.BackgroundColor3 = Color3.fromRGB(16, 18, 28)
    panel.BackgroundTransparency = 0.25
    panel.BorderSizePixel = 0
    panel.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = panel

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(90, 100, 140)
    stroke.Transparency = 0.4
    stroke.Parent = panel

    local padding = Instance.new("UIPadding")
    padding.PaddingLeft = UDim.new(0, 16)
    padding.PaddingTop = UDim.new(0, 12)
    padding.PaddingRight = UDim.new(0, 16)
    padding.PaddingBottom = UDim.new(0, 12)
    padding.Parent = panel

    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 6)
    layout.Parent = panel

    local title = newLabel(panel, 1, Color3.fromRGB(230, 236, 255), 18)
    title.Text = string.upper(Config.GameName)

    local coins = newLabel(panel, 2, Color3.fromRGB(255, 214, 92), 22)
    coins.Text = "0 coins"

    local orbs = newLabel(panel, 3, Color3.fromRGB(120, 220, 255), 18)
    orbs.Text = "0 orbs"

    return { coins = coins, orbs = orbs }
end

function HudController.Init()
    local labels = buildHud()
    local remotes = Remotes.client()

    local coinsRemote = remotes.CoinsChanged :: RemoteEvent
    local orbsRemote = remotes.OrbsChanged :: RemoteEvent
    local collectedRemote = remotes.Collected :: RemoteEvent
    local getDataRemote = remotes.GetData :: RemoteFunction

    local function setCoins(value: number)
        labels.coins.Text = `{Util.formatNumber(value)} coins`
    end

    local function setOrbs(value: number)
        labels.orbs.Text = `{Util.formatNumber(value)} orbs`
    end

    coinsRemote.OnClientEvent:Connect(setCoins)
    orbsRemote.OnClientEvent:Connect(setOrbs)

    collectedRemote.OnClientEvent:Connect(function(_: number)
        local baseSize = 22
        labels.coins.TextSize = baseSize + 6
        local tween =
            TweenService:Create(labels.coins, TweenInfo.new(0.25, Enum.EasingStyle.Back), { TextSize = baseSize })
        tween:Play()
    end)

    local data = getDataRemote:InvokeServer() :: { coins: number, orbs: number }
    setCoins(data.coins)
    setOrbs(data.orbs)
end

return HudController
