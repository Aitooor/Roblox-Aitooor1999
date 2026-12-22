--!strict
-- Top currency strip and side actions leave the movement area unobstructed.

local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")
local BadgeRules = require(ReplicatedStorage.Games.GrowBrainrotEgg.BadgeRules)
local LocalePack = require(ReplicatedStorage.Games.GrowBrainrotEgg.LocalePack)
local HudBar = require(script.Parent.HudBar)
local buildBossBar = require(script.Parent.HudBossBar)
local NumberFormat = require(script.Parent.NumberFormat)
local StatusBanner = require(script.Parent.StatusBanner)
local UiIcons = require(script.Parent.UiIcons)
local UiTheme = require(script.Parent.UiTheme)
local text = require(script.Parent.UiText)

local HudController = {}
local rgb = Color3.fromRGB
local function t(key: string): string
    return LocalePack.t(LocalizationService.RobloxLocaleId, key)
end
local function makePill(p: Instance, col: Color3, rim: Color3, order: number, icon: string, txt: string): TextLabel
    local pill = Instance.new("Frame")
    pill.Size, pill.LayoutOrder, pill.BackgroundColor3, pill.ClipsDescendants, pill.Parent =
        UDim2.fromOffset(156, 44), order, col, true, p
    UiTheme.corner(pill, 14)
    UiTheme.stroke(pill, rim, 2.5)
    UiTheme.gloss(pill, col)
    UiIcons.badge(pill, icon, UDim2.fromOffset(24, 24), UDim2.fromOffset(8, 10))
    local lbl = Instance.new("TextLabel")
    lbl.Size, lbl.Position, lbl.BackgroundTransparency = UDim2.new(1, -40, 1, 0), UDim2.fromOffset(35, 0), 1
    lbl.Font, lbl.TextSize, lbl.TextColor3 = Enum.Font.GothamBlack, 16, UiTheme.TEXT
    lbl.TextStrokeTransparency, lbl.TextScaled, lbl.ZIndex, lbl.Text, lbl.Parent = 0.25, true, 3, txt, pill
    return lbl
end
function HudController.build(onOpen: (string) -> (), onTeleport: ((string) -> ())?, onToggleAuto: (() -> ())?): any
    local chatWindow = TextChatService:FindFirstChildOfClass("ChatWindowConfiguration")
    if chatWindow then
        chatWindow.HeightScale = 0.5
    end
    local gui = Instance.new("ScreenGui")
    gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset = "GrowBrainrotHud", false, true
    gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
    UiTheme.responsiveScale(gui)
    local dock = Instance.new("Frame")
    dock.Name, dock.AnchorPoint, dock.BackgroundTransparency = "CurrencyStrip", Vector2.new(0.5, 0), 1
    dock.Position, dock.Size, dock.Parent = UDim2.new(0.5, 0, 0, 10), UDim2.fromOffset(416, 46), gui
    local list = Instance.new("UIListLayout")
    list.FillDirection, list.Padding = Enum.FillDirection.Horizontal, UDim.new(0, 8)
    list.HorizontalAlignment, list.VerticalAlignment = Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center
    list.SortOrder, list.Parent = Enum.SortOrder.LayoutOrder, dock
    local coinsLbl = makePill(dock, rgb(186, 128, 22), UiTheme.GOLD, 1, "coins", "75")
    local cpsLbl = makePill(dock, rgb(32, 142, 92), UiTheme.GREEN, 2, "cps", "+0 | R0")
    local rebirthLbl = makePill(dock, rgb(94, 58, 174), UiTheme.BORDER, 3, "rebirth", "R0")
    rebirthLbl.Parent.Size = UDim2.fromOffset(80, 44)
    rebirthLbl.Position, rebirthLbl.Size = UDim2.fromOffset(6, 0), UDim2.new(1, -12, 1, 0)
    local actions = Instance.new("Frame")
    actions.Name, actions.BackgroundTransparency = "QuickActions", 1
    actions.AnchorPoint, actions.Position = Vector2.new(1, 0.5), UDim2.new(1, -14, 0.4, 0)
    actions.Size, actions.Parent = UDim2.fromOffset(118, 126), gui
    local nextDest = "plot"
    local tile = require(script.Parent.QuickTile)
    local tpBtn, tpLbl = tile(actions, "plot", text("plot"), rgb(134, 72, 240), 0)
    tpBtn.Activated:Connect(function()
        if onTeleport then
            onTeleport(nextDest)
        end
        nextDest = if nextDest == "plot" then "plaza" else "plot"
        tpLbl.Text = if nextDest == "plot" then text("plot") else text("plaza")
    end)
    local autoBtn, autoLbl = tile(actions, "auto", "AUTO: ON", rgb(38, 178, 92), 68)
    autoBtn.Activated:Connect(function()
        if onToggleAuto then
            onToggleAuto()
        end
    end)
    local setBoss = buildBossBar(gui, t)
    local banner, bar = StatusBanner.build(gui, t, onTeleport or function() end), HudBar.build(gui, t, onOpen)
    local function setPulse(s: any)
        coinsLbl.Text = NumberFormat.compact(s.coins)
        cpsLbl.Text = "+" .. NumberFormat.compact(s.cps) .. "/s"
        rebirthLbl.Text = "R" .. tostring(s.rebirths or 0)
    end
    return {
        gui = gui,
        setPulse = setPulse,
        setClimate = banner.setClimate,
        setBoss = setBoss,
        setState = function(s: any)
            setPulse(s)
            local on = s.autoSmash ~= false
            autoLbl.Text = if on then "\u{26A1} AUTO: ON" else "\u{26A1} AUTO: OFF"
            autoBtn.BackgroundColor3 = if on then rgb(38, 178, 92) else rgb(84, 92, 118)
            banner.setState(s)
            bar.setBadges(BadgeRules.compute(s))
        end,
    }
end
return HudController
