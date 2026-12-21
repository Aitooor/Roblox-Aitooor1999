--!strict
-- Responsive HUD bar (Coins, CPS, Rebirths, Boss HP, Weather/Boosts/TP, quick-action buttons).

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

local function makeLabel(
    parent: Instance,
    size: UDim2,
    pos: UDim2,
    color: Color3,
    align: Enum.TextXAlignment
): TextLabel
    local lbl = Instance.new("TextLabel")
    lbl.Size, lbl.Position, lbl.BackgroundTransparency = size, pos, 1
    lbl.TextColor3, lbl.Font, lbl.TextSize = color, Enum.Font.GothamBlack, 18
    lbl.TextXAlignment, lbl.Parent = align, parent
    return lbl
end

function HudController.build(onOpen: (string) -> (), onTeleport: ((string) -> ())?): any
    local gui = Instance.new("ScreenGui")
    gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset = "GrowBrainrotHud", false, true
    gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
    UiTheme.responsiveScale(gui)

    local top = Instance.new("Frame")
    top.Size, top.AnchorPoint = UDim2.fromOffset(420, 52), Vector2.new(0.5, 0)
    top.Position, top.BackgroundColor3, top.Parent = UDim2.new(0.5, 0, 0, 14), UiTheme.BG_DARK, gui
    UiTheme.corner(top, 14)
    UiTheme.stroke(top, UiTheme.BORDER, 2)
    UiTheme.gradient(top)

    local coinsLbl =
        makeLabel(top, UDim2.new(0.55, -12, 1, 0), UDim2.fromOffset(14, 0), UiTheme.GOLD, Enum.TextXAlignment.Left)
    coinsLbl.Text = "75 " .. t("coins")
    local cpsLbl =
        makeLabel(top, UDim2.new(0.45, -12, 1, 0), UDim2.fromScale(0.55, 0), UiTheme.GREEN, Enum.TextXAlignment.Right)
    cpsLbl.Text = "+0" .. t("cps") .. " | R0"

    local bossFrame = Instance.new("Frame")
    bossFrame.Size, bossFrame.AnchorPoint = UDim2.fromOffset(380, 34), Vector2.new(0.5, 0)
    bossFrame.Position, bossFrame.BackgroundColor3, bossFrame.Parent = UDim2.new(0.5, 0, 0, 74), UiTheme.BG_DARK, gui
    UiTheme.corner(bossFrame, 10)
    UiTheme.stroke(bossFrame, Color3.fromRGB(255, 76, 178), 2)

    local bossFill = Instance.new("Frame")
    bossFill.Size = UDim2.fromScale(0, 1)
    bossFill.BackgroundColor3, bossFill.Parent = Color3.fromRGB(255, 76, 178), bossFrame
    UiTheme.corner(bossFill, 10)

    local bossTxt = makeLabel(bossFrame, UDim2.fromScale(1, 1), UDim2.new(), UiTheme.TEXT, Enum.TextXAlignment.Center)
    bossTxt.TextSize, bossTxt.Text = 14, t("boss_soon") .. " 20s"

    local banner = StatusBanner.build(gui, t, onTeleport or function() end)
    local bar = HudBar.build(gui, t, onOpen)
    return {
        gui = gui,
        setClimate = banner.setClimate,
        setState = function(s: any)
            coinsLbl.Text = NumberFormat.compact(s.coins) .. " " .. t("coins")
            cpsLbl.Text = "+" .. NumberFormat.compact(s.cps) .. t("cps") .. " | R" .. tostring(s.rebirths or 0)
            banner.setState(s)
            bar.setBadges(BadgeRules.compute(s))
        end,
        setBoss = function(b: any)
            local active = b.active and b.maxHp > 0
            bossFill.Size = UDim2.fromScale(if active then math.clamp(b.hp / b.maxHp, 0, 1) else 0, 1)
            bossTxt.Text = if active
                then t("boss_title") .. " " .. NumberFormat.compact(b.hp) .. "/" .. NumberFormat.compact(b.maxHp)
                else t("boss_soon") .. " " .. tostring(b.timeLeft or 0) .. "s"
        end,
    }
end

return HudController
