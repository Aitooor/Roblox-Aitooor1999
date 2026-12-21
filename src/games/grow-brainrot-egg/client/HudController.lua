--!strict
-- Bottom-center Pet Sim 99 dock (Coins, +CPS/s, Plot/Plaza, Auto-Smash) + left rail + top BossBar.

local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BadgeRules = require(ReplicatedStorage.Games.GrowBrainrotEgg.BadgeRules)
local LocalePack = require(ReplicatedStorage.Games.GrowBrainrotEgg.LocalePack)
local HudBar = require(script.Parent.HudBar)
local buildBossBar = require(script.Parent.HudBossBar)
local NumberFormat = require(script.Parent.NumberFormat)
local StatusBanner = require(script.Parent.StatusBanner)
local UiIcons = require(script.Parent.UiIcons)
local UiTheme = require(script.Parent.UiTheme)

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
local function dockBtn(p: Instance, n: string, ord: number, w: number, col: Color3, txt: string)
    local b = UiTheme.pillButton(p, "", col, UDim2.new(), UDim2.fromOffset(w, 44))
    b.Name, b.LayoutOrder, b.TextTransparency, b.ZIndex = n, ord, 1, 4
    local l = Instance.new("TextLabel")
    l.Size, l.BackgroundTransparency, l.Font = UDim2.fromScale(1, 1), 1, Enum.Font.GothamBlack
    l.TextSize, l.TextColor3, l.TextStrokeTransparency, l.Text, l.ZIndex, l.Parent =
        13, Color3.new(1, 1, 1), 0.15, txt, 6, b
    return b, l
end
function HudController.build(onOpen: (string) -> (), onTeleport: ((string) -> ())?, onToggleAuto: (() -> ())?): any
    local gui = Instance.new("ScreenGui")
    gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset = "GrowBrainrotHud", false, true
    gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
    UiTheme.responsiveScale(gui)
    local dock = Instance.new("Frame")
    dock.Name, dock.AnchorPoint, dock.BackgroundTransparency = "BottomDock", Vector2.new(0.5, 1), 1
    dock.Position, dock.Size, dock.Parent = UDim2.new(0.5, 0, 1, -16), UDim2.fromOffset(580, 48), gui
    local list = Instance.new("UIListLayout")
    list.FillDirection, list.Padding = Enum.FillDirection.Horizontal, UDim.new(0, 8)
    list.HorizontalAlignment, list.VerticalAlignment = Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center
    list.Parent = dock
    local coinsLbl = makePill(dock, rgb(186, 128, 22), UiTheme.GOLD, 1, "coins", "75")
    local cpsLbl = makePill(dock, rgb(32, 142, 92), UiTheme.GREEN, 2, "cps", "+0 | R0")
    local nextDest = "plot"
    local tpBtn, tpLbl = dockBtn(dock, "TeleportPlotBtn", 3, 120, rgb(134, 72, 240), "\u{1F3E0} PARCELA")
    tpBtn.Activated:Connect(function()
        if onTeleport then
            onTeleport(nextDest)
        end
        nextDest = if nextDest == "plot" then "plaza" else "plot"
        tpLbl.Text = if nextDest == "plot" then "\u{1F3E0} PARCELA" else "\u{1F31F} PLAZA"
    end)
    local autoBtn, autoLbl = dockBtn(dock, "AutoSmashBtn", 4, 110, rgb(38, 178, 92), "\u{26A1} AUTO: ON")
    autoBtn.Activated:Connect(function()
        if onToggleAuto then
            onToggleAuto()
        end
    end)
    local setBoss = buildBossBar(gui, t)
    local banner, bar = StatusBanner.build(gui, t, onTeleport or function() end), HudBar.build(gui, t, onOpen)
    return {
        gui = gui,
        setClimate = banner.setClimate,
        setBoss = setBoss,
        setState = function(s: any)
            coinsLbl.Text = NumberFormat.compact(s.coins)
            cpsLbl.Text = "+" .. NumberFormat.compact(s.cps) .. "/s • R" .. tostring(s.rebirths or 0)
            local on = s.autoSmash ~= false
            autoLbl.Text = if on then "\u{26A1} AUTO: ON" else "\u{26A1} AUTO: OFF"
            autoBtn.BackgroundColor3 = if on then rgb(38, 178, 92) else rgb(84, 92, 118)
            banner.setState(s)
            bar.setBadges(BadgeRules.compute(s))
        end,
    }
end
return HudController
