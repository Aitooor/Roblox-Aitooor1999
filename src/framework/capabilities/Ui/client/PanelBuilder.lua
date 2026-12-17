--!strict
-- PanelBuilder: the panel's header, scrollable tab strip and scrollable row list.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)
local Look = require(script.Parent.Look)
local buildShell = require(script.Parent.PanelShell)

local function buildHeader(theme: Theme.Spec, content: Frame): (TextLabel, TextButton)
    local header = Instance.new("Frame")
    header.Name = "Header"
    header.LayoutOrder = 1
    header.Size = UDim2.new(1, 0, 0, theme.TitleSize + 12)
    header.BackgroundTransparency = 1
    header.Parent = content

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -40, 1, 0)
    title.Text = theme.Title
    Look.text(title, theme.TitleSize, theme.Text, theme.Font)
    title.Parent = header

    local closeBtn = Instance.new("TextButton")
    closeBtn.Name = "Close"
    closeBtn.AnchorPoint = Vector2.new(1, 0.5)
    closeBtn.Position = UDim2.fromScale(1, 0.5)
    closeBtn.Size = UDim2.fromOffset(32, 32)
    closeBtn.Text = "X"
    closeBtn.Selectable = true
    Look.text(closeBtn, theme.ButtonSize, theme.Text, theme.Font)
    closeBtn.TextXAlignment = Enum.TextXAlignment.Center
    Look.style(closeBtn, theme, theme.Surface, theme.Corner)
    closeBtn.Parent = header
    return title, closeBtn
end

local function buildStrip(theme: Theme.Spec, content: Frame): ScrollingFrame
    local strip = Instance.new("ScrollingFrame")
    strip.Name = "TabStrip"
    strip.LayoutOrder = 2
    strip.Size = UDim2.new(1, 0, 0, theme.RowHeight - 4)
    strip.BackgroundTransparency = 1
    strip.BorderSizePixel = 0
    strip.ScrollBarThickness = 2
    strip.ScrollingDirection = Enum.ScrollingDirection.X
    strip.CanvasSize = UDim2.new()
    strip.AutomaticCanvasSize = Enum.AutomaticSize.X
    strip.Parent = content

    local stripLayout = Instance.new("UIListLayout")
    stripLayout.FillDirection = Enum.FillDirection.Horizontal
    stripLayout.SortOrder = Enum.SortOrder.LayoutOrder
    stripLayout.Padding = UDim.new(0, theme.Spacing)
    stripLayout.Parent = strip
    return strip
end

local function buildList(theme: Theme.Spec, content: Frame): ScrollingFrame
    local list = Instance.new("ScrollingFrame")
    list.LayoutOrder = 3
    list.Size = UDim2.new(1, 0, 1, -(theme.TitleSize + 12) - (theme.RowHeight - 4) - theme.Spacing * 2)
    list.BackgroundTransparency = 1
    list.BorderSizePixel = 0
    list.ScrollBarThickness = 4
    list.CanvasSize = UDim2.new()
    list.AutomaticCanvasSize = Enum.AutomaticSize.Y
    list.Parent = content

    local listLayout = Instance.new("UIListLayout")
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder
    listLayout.Padding = UDim.new(0, theme.Spacing)
    listLayout.Parent = list

    local listPadding = Instance.new("UIPadding")
    listPadding.PaddingRight = UDim.new(0, theme.Spacing)
    listPadding.Parent = list
    return list
end

local function buildPanel(
    theme: Theme.Spec,
    parent: Instance
): (Frame, TextLabel, ScrollingFrame, ScrollingFrame, TextButton)
    local panel, content = buildShell(theme)
    local title, closeBtn = buildHeader(theme, content)
    local strip = buildStrip(theme, content)
    local list = buildList(theme, content)
    panel.Parent = parent
    return panel, title, strip, list, closeBtn
end

return buildPanel
