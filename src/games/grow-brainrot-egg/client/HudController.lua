--!strict
-- Glossy arcade HUD pills (Coins, CPS/Rebirths, Boss HP, Weather/Boosts/TP, 2-col icon tiles).

local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BadgeRules = require(ReplicatedStorage.Games.GrowBrainrotEgg.BadgeRules)
local LocalePack = require(ReplicatedStorage.Games.GrowBrainrotEgg.LocalePack)
local HudBar = require(script.Parent.HudBar)
local NumberFormat = require(script.Parent.NumberFormat)
local StatusBanner = require(script.Parent.StatusBanner)
local UiTheme = require(script.Parent.UiTheme)

local HudController = {}

local function t(key: string): string
    return LocalePack.t(LocalizationService.RobloxLocaleId, key)
end

local function makeStatPill(parent: Instance, color: Color3, border: Color3, pos: UDim2, text: string): TextLabel
    local pill = Instance.new("Frame")
    pill.Size, pill.AnchorPoint = UDim2.fromOffset(204, 48), Vector2.new(0.5, 0)
    pill.Position, pill.BackgroundColor3, pill.ClipsDescendants = pos, color, true
    pill.Parent = parent
    UiTheme.corner(pill, 14)
    UiTheme.stroke(pill, border, 2.5)
    UiTheme.gloss(pill, color)
    local lbl = Instance.new("TextLabel")
    lbl.Size, lbl.Position, lbl.BackgroundTransparency = UDim2.new(1, -18, 1, 0), UDim2.fromOffset(9, 0), 1
    lbl.Font, lbl.TextSize, lbl.TextColor3 = Enum.Font.GothamBlack, 19, UiTheme.TEXT
    lbl.TextStrokeTransparency, lbl.TextScaled, lbl.ZIndex = 0.25, true, 3
    lbl.Text, lbl.Parent = text, pill
    return lbl
end

function HudController.build(onOpen: (string) -> (), onTeleport: ((string) -> ())?): any
    local gui = Instance.new("ScreenGui")
    gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset = "GrowBrainrotHud", false, true
    gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
    UiTheme.responsiveScale(gui)

    local coinsLbl = makeStatPill(
        gui,
        Color3.fromRGB(168, 112, 18),
        UiTheme.GOLD,
        UDim2.new(0.5, -110, 0, 14),
        "◆ 75 " .. t("coins")
    )
    local cpsLbl = makeStatPill(
        gui,
        Color3.fromRGB(22, 118, 86),
        UiTheme.GREEN,
        UDim2.new(0.5, 110, 0, 14),
        "⚡ +0" .. t("cps") .. " • R0"
    )

    local bossFrame = Instance.new("Frame")
    bossFrame.Size, bossFrame.AnchorPoint = UDim2.fromOffset(400, 34), Vector2.new(0.5, 0)
    bossFrame.Position, bossFrame.BackgroundColor3 = UDim2.new(0.5, 0, 0, 72), UiTheme.BG_DARK
    bossFrame.ClipsDescendants, bossFrame.Parent = true, gui
    UiTheme.corner(bossFrame, 11)
    UiTheme.stroke(bossFrame, Color3.fromRGB(255, 76, 178), 2.5)

    local bossFill = Instance.new("Frame")
    bossFill.Size = UDim2.fromScale(0, 1)
    bossFill.BackgroundColor3, bossFill.BorderSizePixel, bossFill.Parent = Color3.fromRGB(246, 62, 168), 0, bossFrame
    UiTheme.corner(bossFill, 10)
    UiTheme.gloss(bossFill, Color3.fromRGB(255, 86, 188))

    local bossTxt = Instance.new("TextLabel")
    bossTxt.Size, bossTxt.BackgroundTransparency, bossTxt.ZIndex = UDim2.fromScale(1, 1), 1, 3
    bossTxt.Font, bossTxt.TextSize, bossTxt.TextColor3 = Enum.Font.GothamBlack, 15, UiTheme.TEXT
    bossTxt.TextStrokeTransparency, bossTxt.Text = 0.25, "☄️ " .. t("boss_soon") .. " 20s"
    bossTxt.Parent = bossFrame

    local banner = StatusBanner.build(gui, t, onTeleport or function() end)
    local bar = HudBar.build(gui, t, onOpen)
    return {
        gui = gui,
        setClimate = banner.setClimate,
        setState = function(s: any)
            coinsLbl.Text = "◆ " .. NumberFormat.compact(s.coins) .. " " .. t("coins")
            cpsLbl.Text = "⚡ +" .. NumberFormat.compact(s.cps) .. t("cps") .. " • R" .. tostring(s.rebirths or 0)
            banner.setState(s)
            bar.setBadges(BadgeRules.compute(s))
        end,
        setBoss = function(b: any)
            local active = b.active and b.maxHp > 0
            bossFill.Size = UDim2.fromScale(if active then math.clamp(b.hp / b.maxHp, 0, 1) else 0, 1)
            bossTxt.Text = if active
                then "☄️ " .. t("boss_title") .. " " .. NumberFormat.compact(b.hp) .. "/" .. NumberFormat.compact(
                    b.maxHp
                )
                else "☄️ " .. t("boss_soon") .. " " .. tostring(b.timeLeft or 0) .. "s"
        end,
    }
end

return HudController
