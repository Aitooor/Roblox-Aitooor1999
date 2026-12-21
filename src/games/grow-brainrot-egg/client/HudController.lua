--!strict
-- Responsive HUD bar (Coins, CPS, Rebirths, Boss HP, quick-action buttons).

local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalePack = require(ReplicatedStorage.Games.GrowBrainrotEgg.LocalePack)
local HudBar = require(script.Parent.HudBar)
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
    lbl.Size = size
    lbl.Position = pos
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = color
    lbl.Font = Enum.Font.GothamBlack
    lbl.TextSize = 18
    lbl.TextXAlignment = align
    lbl.Parent = parent
    return lbl
end

function HudController.build(onOpen: (string) -> ()): any
    local gui = Instance.new("ScreenGui")
    gui.Name = "GrowBrainrotHud"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
    UiTheme.responsiveScale(gui)

    local top = Instance.new("Frame")
    top.Size = UDim2.fromOffset(420, 52)
    top.AnchorPoint = Vector2.new(0.5, 0)
    top.Position = UDim2.new(0.5, 0, 0, 14)
    top.BackgroundColor3 = UiTheme.BG_DARK
    top.Parent = gui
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
    bossFrame.Size = UDim2.fromOffset(380, 34)
    bossFrame.AnchorPoint = Vector2.new(0.5, 0)
    bossFrame.Position = UDim2.new(0.5, 0, 0, 74)
    bossFrame.BackgroundColor3 = UiTheme.BG_DARK
    bossFrame.Parent = gui
    UiTheme.corner(bossFrame, 10)
    UiTheme.stroke(bossFrame, Color3.fromRGB(255, 76, 178), 2)

    local bossFill = Instance.new("Frame")
    bossFill.Size = UDim2.fromScale(0, 1)
    bossFill.BackgroundColor3 = Color3.fromRGB(255, 76, 178)
    bossFill.Parent = bossFrame
    UiTheme.corner(bossFill, 10)

    local bossTxt = makeLabel(bossFrame, UDim2.fromScale(1, 1), UDim2.new(), UiTheme.TEXT, Enum.TextXAlignment.Center)
    bossTxt.TextSize = 14
    bossTxt.Text = t("boss_soon") .. " 20s"

    HudBar.build(gui, t, onOpen)
    return {
        gui = gui,
        setState = function(s: any)
            coinsLbl.Text = tostring(s.coins or 0) .. " " .. t("coins")
            cpsLbl.Text = "+" .. tostring(s.cps or 0) .. t("cps") .. " | R" .. tostring(s.rebirths or 0)
        end,
        setBoss = function(b: any)
            local active = b.active and b.maxHp > 0
            bossFill.Size = UDim2.fromScale(if active then math.clamp(b.hp / b.maxHp, 0, 1) else 0, 1)
            bossTxt.Text = if active
                then t("boss_title") .. " " .. tostring(b.hp) .. "/" .. tostring(b.maxHp)
                else t("boss_soon") .. " " .. tostring(b.timeLeft or 0) .. "s"
        end,
    }
end

return HudController
