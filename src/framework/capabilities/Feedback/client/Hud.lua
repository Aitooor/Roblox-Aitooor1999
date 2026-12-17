--!strict
-- Builds the whole HUD ScreenGui and returns its parts.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Panel = require(ReplicatedStorage.Framework.Capability.Feedback.Panel)
local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)
local Banner = require(script.Parent.Banner)
local HealthBar = require(script.Parent.HealthBar)
local Label = require(script.Parent.Label)
local PanelBuilder = require(script.Parent.PanelBuilder)
local Style = require(script.Parent.Style)

export type Parts = {
    gui: ScreenGui,
    labels: { [string]: TextLabel },
    stack: ScrollingFrame,
    hpFill: Frame,
    hpText: TextLabel,
    bannerFrame: Frame,
    bannerTitle: TextLabel,
    bannerSubtitle: TextLabel,
}

local function addChip(panel: Frame, row: any, index: number, theme: Theme.Spec): TextLabel
    local chip = Instance.new("Frame")
    chip.Name = `Chip_{row.Id}`
    chip.LayoutOrder = index + 1
    chip.AutomaticSize = Enum.AutomaticSize.X
    chip.Size = UDim2.fromOffset(0, 30)
    chip.BackgroundColor3 = Style.colour(theme.Surface)
    chip.BackgroundTransparency = 0.2
    chip.BorderSizePixel = 0
    chip.Parent = panel

    local chipCorner = Instance.new("UICorner")
    chipCorner.CornerRadius = Style.cornerRadius(theme, -2)
    chipCorner.Parent = chip

    local chipPad = Instance.new("UIPadding")
    chipPad.PaddingLeft = UDim.new(0, 10)
    chipPad.PaddingRight = UDim.new(0, 10)
    chipPad.Parent = chip

    local color = Color3.fromRGB(row.Color[1], row.Color[2], row.Color[3])
    local label = Label(chip, 1, math.min(row.Size, 18), color, Style.fontEnum(theme.Font))
    label.Size = UDim2.fromScale(0, 1)
    label.Text = `0 {row.Label}`
    return label
end

local function buildStack(gui: ScreenGui): ScrollingFrame
    local stack = Instance.new("ScrollingFrame")
    stack.Name = "Toasts"
    stack.AnchorPoint = Vector2.new(0.5, 0)
    stack.Position = UDim2.new(0.5, 0, 0, 74)
    stack.Size = UDim2.fromOffset(380, 200)
    stack.BackgroundTransparency = 1
    stack.BorderSizePixel = 0
    stack.ScrollBarThickness = 0
    stack.CanvasSize = UDim2.new()
    stack.Parent = gui

    local stackLayout = Instance.new("UIListLayout")
    stackLayout.SortOrder = Enum.SortOrder.LayoutOrder
    stackLayout.Padding = UDim.new(0, 6)
    stackLayout.Parent = stack
    return stack
end

return function(spec: Panel.Spec, theme: Theme.Spec): Parts
    local gui = Instance.new("ScreenGui")
    gui.Name = "Feedback"
    gui.ResetOnSpawn = false
    -- Not ignored: stats must not sit under the platform top bar (unreadable there).
    gui.IgnoreGuiInset = false
    gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

    local panel = PanelBuilder(gui, spec.Title, theme)
    local labels: { [string]: TextLabel } = {}
    for index, row in ipairs(spec.Rows) do
        labels[row.Id] = addChip(panel, row, index, theme)
    end

    local stack = buildStack(gui)
    local hpFill, hpText = HealthBar(gui, theme)
    local bannerFrame, bannerTitle, bannerSubtitle = Banner(gui, theme)

    return {
        gui = gui,
        labels = labels,
        stack = stack,
        hpFill = hpFill,
        hpText = hpText,
        bannerFrame = bannerFrame,
        bannerTitle = bannerTitle,
        bannerSubtitle = bannerSubtitle,
    }
end
