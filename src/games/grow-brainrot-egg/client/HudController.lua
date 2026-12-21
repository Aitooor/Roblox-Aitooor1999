--!strict
-- Ultra-clean kids HUD: Coins pill + subtle CPS badge + Boss HP bar (hidden when no Boss).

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

local function makePill(p: Instance, col: Color3, rim: Color3, pos: UDim2, icon: string, txt: string): TextLabel
    local pill = Instance.new("Frame")
    pill.Size, pill.AnchorPoint = UDim2.fromOffset(212, 48), Vector2.new(0.5, 0)
    pill.Position, pill.BackgroundColor3, pill.ClipsDescendants, pill.Parent = pos, col, true, p
    UiTheme.corner(pill, 16)
    UiTheme.stroke(pill, rim, 2.5)
    UiTheme.gloss(pill, col)
    UiIcons.badge(pill, icon, UDim2.fromOffset(30, 30), UDim2.fromOffset(8, 9))
    local lbl = Instance.new("TextLabel")
    lbl.Size, lbl.Position, lbl.BackgroundTransparency = UDim2.new(1, -50, 1, 0), UDim2.fromOffset(44, 0), 1
    lbl.Font, lbl.TextSize, lbl.TextColor3 = Enum.Font.GothamBlack, 19, UiTheme.TEXT
    lbl.TextStrokeTransparency, lbl.TextScaled, lbl.ZIndex, lbl.Text, lbl.Parent = 0.25, true, 3, txt, pill
    return lbl
end

function HudController.build(onOpen: (string) -> (), onTeleport: ((string) -> ())?): any
    local gui = Instance.new("ScreenGui")
    gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset = "GrowBrainrotHud", false, true
    gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
    UiTheme.responsiveScale(gui)

    local coinsLbl = makePill(gui, rgb(186, 128, 22), UiTheme.GOLD, UDim2.new(0.5, -112, 0, 14), "coins", "75")
    local cpsLbl = makePill(gui, rgb(32, 142, 92), UiTheme.GREEN, UDim2.new(0.5, 112, 0, 14), "cps", "+0 | R0")

    local boss = Instance.new("Frame")
    boss.Name, boss.Size, boss.AnchorPoint = "BossBar", UDim2.fromOffset(412, 34), Vector2.new(0.5, 0)
    boss.Position, boss.BackgroundColor3, boss.ClipsDescendants = UDim2.new(0.5, 0, 0, 72), UiTheme.BG_DARK, true
    boss.Visible, boss.Parent = false, gui
    UiTheme.corner(boss, 12)
    UiTheme.stroke(boss, rgb(255, 76, 178), 2.5)
    local fill = Instance.new("Frame")
    fill.Size, fill.BackgroundColor3, fill.BorderSizePixel, fill.Parent =
        UDim2.fromScale(0, 1), rgb(246, 62, 168), 0, boss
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
            coinsLbl.Text = NumberFormat.compact(s.coins) .. " " .. t("coins")
            cpsLbl.Text = "+" .. NumberFormat.compact(s.cps) .. t("cps") .. " • R" .. tostring(s.rebirths or 0)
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
