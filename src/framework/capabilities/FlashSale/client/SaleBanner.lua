--!strict
-- Compact FOMO countdown banner for FlashSale.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)
local BannerStyle = require(script.Parent.BannerStyle)

local SaleBanner = {}

export type BannerHandles = {
    gui: ScreenGui,
    container: Frame,
    headlineLabel: TextLabel,
    detailLabel: TextLabel,
    buyButton: TextButton,
}

local function formatClock(seconds: number): string
    local total = math.max(0, math.floor(seconds))
    return string.format("%02d:%02d", math.floor(total / 60), total % 60)
end

function SaleBanner.formatHeadline(discountPercent: number, remainingSeconds: number, remainingStock: number): string
    return `FLASH SALE -{math.floor(discountPercent)}%! {formatClock(remainingSeconds)} | {remainingStock} LEFT`
end

function SaleBanner.build(theme: Theme.Spec, onBuy: () -> ()): BannerHandles
    local player = Players.LocalPlayer
    local gui = Instance.new("ScreenGui")
    gui.Name = "FlashSaleBanner"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = false
    gui.Parent = player:WaitForChild("PlayerGui")

    local container = BannerStyle.makeContainer(gui, theme)
    local headlineLabel = BannerStyle.makeLabel(
        container,
        "Headline",
        UDim2.fromOffset(10, 6),
        UDim2.new(1, -110, 0, 22),
        13,
        BannerStyle.rgb(theme.Accent)
    )
    local detailLabel = BannerStyle.makeLabel(
        container,
        "Detail",
        UDim2.fromOffset(10, 30),
        UDim2.new(1, -110, 0, 24),
        12,
        BannerStyle.rgb(theme.Text)
    )

    local buyButton = Instance.new("TextButton")
    buyButton.Name = "BuyButton"
    buyButton.Position = UDim2.new(1, -94, 0.5, -18)
    buyButton.Size = UDim2.fromOffset(84, 36)
    buyButton.BackgroundColor3 = BannerStyle.rgb(theme.Accent)
    buyButton.Font = Enum.Font.GothamBold
    buyButton.TextSize = 12
    buyButton.TextColor3 = BannerStyle.rgb(theme.Background)
    buyButton.Text = "BUY"
    buyButton.BorderSizePixel = 0
    buyButton.Parent = container
    BannerStyle.addCorner(buyButton, math.max(4, theme.Corner - 2))
    buyButton.Activated:Connect(onBuy)

    return {
        gui = gui,
        container = container,
        headlineLabel = headlineLabel,
        detailLabel = detailLabel,
        buyButton = buyButton,
    }
end

function SaleBanner.apply(handles: BannerHandles, payload: any)
    if type(payload) ~= "table" or not payload.Active or type(payload.Deal) ~= "table" then
        handles.container.Visible = false
        return
    end
    local deal = payload.Deal
    local remSec = if type(payload.RemainingSeconds) == "number" then payload.RemainingSeconds else 0
    local stock = if type(payload.RemainingStock) == "number" then payload.RemainingStock else 0
    local canBuy = payload.CanBuy == true

    handles.headlineLabel.Text = SaleBanner.formatHeadline(deal.DiscountPercent or 0, remSec, stock)
    handles.detailLabel.Text = `{deal.Title} (+{deal.RewardCoins}c)`
    handles.buyButton.AutoButtonColor = canBuy
    handles.buyButton.BackgroundTransparency = if canBuy then 0 else 0.55
    handles.buyButton.Text = if payload.AlreadyBought
        then "OWNED"
        elseif stock <= 0 then "SOLD OUT"
        else `BUY · {deal.SaleCost}`
    handles.container.Visible = true
end

return SaleBanner
