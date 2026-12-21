--!strict
-- Clean bottom-center Pet Sim 99 dock (Coins, +CPS/s, Teleport Plot/Plaza) + left rail + top BossBar.

local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BadgeRules = require(ReplicatedStorage.Games.GrowBrainrotEgg.BadgeRules)
local LocalePack = require(ReplicatedStorage.Games.GrowBrainrotEgg.LocalePack)
local HudBar = require(script.Parent.HudBar)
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
    pill.Size, pill.LayoutOrder = UDim2.fromOffset(172, 44), order
    pill.BackgroundColor3, pill.ClipsDescendants, pill.Parent = col, true, p
    UiTheme.corner(pill, 14)
    UiTheme.stroke(pill, rim, 2.5)
    UiTheme.gloss(pill, col)
    UiIcons.badge(pill, icon, UDim2.fromOffset(26, 26), UDim2.fromOffset(8, 9))
    local lbl = Instance.new("TextLabel")
    lbl.Size, lbl.Position, lbl.BackgroundTransparency = UDim2.new(1, -44, 1, 0), UDim2.fromOffset(38, 0), 1
    lbl.Font, lbl.TextSize, lbl.TextColor3 = Enum.Font.GothamBlack, 17, UiTheme.TEXT
    lbl.TextStrokeTransparency, lbl.TextScaled, lbl.ZIndex, lbl.Text, lbl.Parent = 0.25, true, 3, txt, pill
    return lbl
end
function HudController.build(onOpen: (string) -> (), onTeleport: ((string) -> ())?): any
    local gui = Instance.new("ScreenGui")
    gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset = "GrowBrainrotHud", false, true
    gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
    UiTheme.responsiveScale(gui)

    local dock = Instance.new("Frame")
    dock.Name, dock.AnchorPoint, dock.BackgroundTransparency = "BottomDock", Vector2.new(0.5, 1), 1
    dock.Position, dock.Size, dock.Parent = UDim2.new(0.5, 0, 1, -16), UDim2.fromOffset(520, 48), gui
    local list = Instance.new("UIListLayout")
    list.FillDirection, list.Padding = Enum.FillDirection.Horizontal, UDim.new(0, 10)
    list.HorizontalAlignment, list.VerticalAlignment = Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center
    list.Parent = dock
    local coinsLbl = makePill(dock, rgb(186, 128, 22), UiTheme.GOLD, 1, "coins", "75")
    local cpsLbl = makePill(dock, rgb(32, 142, 92), UiTheme.GREEN, 2, "cps", "+0 | R0")
    local nextDest, tpSz = "plot", UDim2.fromOffset(132, 44)
    local tpBtn = UiTheme.pillButton(dock, "", rgb(134, 72, 240), UDim2.new(), tpSz)
    tpBtn.Name, tpBtn.LayoutOrder, tpBtn.TextTransparency, tpBtn.ZIndex = "TeleportPlotBtn", 3, 1, 4
    local tpLbl = Instance.new("TextLabel")
    tpLbl.Size, tpLbl.BackgroundTransparency, tpLbl.Font = UDim2.fromScale(1, 1), 1, Enum.Font.GothamBlack
    tpLbl.TextSize, tpLbl.TextColor3, tpLbl.TextStrokeTransparency = 14, Color3.new(1, 1, 1), 0.15
    tpLbl.Text, tpLbl.ZIndex, tpLbl.Parent = "🏠 PARCELA", 6, tpBtn
    tpBtn.Activated:Connect(function()
        if onTeleport then
            onTeleport(nextDest)
        end
        nextDest = if nextDest == "plot" then "plaza" else "plot"
        tpLbl.Text = if nextDest == "plot" then "🏠 PARCELA" else "🌟 PLAZA"
    end)

    local boss = Instance.new("Frame")
    boss.Name, boss.Size, boss.AnchorPoint = "BossBar", UDim2.fromOffset(412, 34), Vector2.new(0.5, 0)
    boss.Position, boss.BackgroundColor3, boss.ClipsDescendants = UDim2.new(0.5, 0, 0, 52), UiTheme.BG_DARK, true
    boss.Visible, boss.Parent = false, gui
    UiTheme.corner(boss, 12)
    UiTheme.stroke(boss, rgb(255, 76, 178), 2.5)
    local fill = Instance.new("Frame")
    fill.Size, fill.BackgroundColor3, fill.BorderSizePixel = UDim2.fromScale(0, 1), rgb(246, 62, 168), 0
    fill.Parent = boss
    UiTheme.corner(fill, 10)
    UiTheme.gloss(fill, rgb(255, 86, 188))
    UiIcons.badge(boss, "boss", UDim2.fromOffset(22, 22), UDim2.fromOffset(6, 6))
    local bossTxt = Instance.new("TextLabel")
    bossTxt.Size, bossTxt.Position, bossTxt.BackgroundTransparency = UDim2.new(1, -36, 1, 0), UDim2.fromOffset(32, 0), 1
    bossTxt.Font, bossTxt.TextSize, bossTxt.TextColor3 = Enum.Font.GothamBlack, 15, UiTheme.TEXT
    bossTxt.TextStrokeTransparency, bossTxt.ZIndex, bossTxt.Text, bossTxt.Parent = 0.25, 3, t("boss_soon"), boss
    local banner = StatusBanner.build(gui, t, onTeleport or function() end)
    local bar = HudBar.build(gui, t, onOpen)
    return {
        gui = gui,
        setClimate = banner.setClimate,
        setState = function(s: any)
            coinsLbl.Text = NumberFormat.compact(s.coins)
            cpsLbl.Text = "+" .. NumberFormat.compact(s.cps) .. "/s • R" .. tostring(s.rebirths or 0)
            banner.setState(s)
            bar.setBadges(BadgeRules.compute(s))
        end,
        setBoss = function(b: any)
            local active = b.active and b.maxHp > 0
            boss.Visible = active
            if active then
                fill.Size = UDim2.fromScale(math.clamp(b.hp / b.maxHp, 0, 1), 1)
                bossTxt.Text = t("boss_title")
                    .. " "
                    .. NumberFormat.compact(b.hp)
                    .. "/"
                    .. NumberFormat.compact(b.maxHp)
            end
        end,
    }
end
return HudController
