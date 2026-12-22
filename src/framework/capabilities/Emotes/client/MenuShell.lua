--!strict
-- Modal surface, coin header, tab bar, and scrolling grid container for the Emotes menu.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Theme = require(ReplicatedStorage.Framework.Capability.Ui.SimulatorTheme)
local ModalSurface = require(script.Parent.Parent.Ui.ModalSurface)

local function rgb(t: { number }): Color3
    return Color3.fromRGB(t[1], t[2], t[3])
end

return function(gui: ScreenGui)
    local modal: Frame
    modal = ModalSurface(gui, "\u{1F483} EMOTES", function()
        modal.Visible = false
    end, {
        dark = rgb(Theme.Background),
        surface = rgb(Theme.Surface),
        border = rgb(Theme.Accent),
        close = Color3.fromRGB(224, 62, 86),
        text = Color3.new(1, 1, 1),
    })
    modal.Name, modal.Size, modal.ZIndex = "EmotesMenuModal", UDim2.fromOffset(680, 430), 20

    local coinsLbl = Instance.new("TextLabel")
    coinsLbl.Position, coinsLbl.Size = UDim2.new(1, -180, 0, 10), UDim2.fromOffset(122, 26)
    coinsLbl.BackgroundTransparency, coinsLbl.Font, coinsLbl.TextSize = 1, Enum.Font.GothamBlack, 15
    coinsLbl.TextColor3, coinsLbl.TextXAlignment, coinsLbl.ZIndex =
        Color3.fromRGB(255, 206, 56), Enum.TextXAlignment.Right, 4
    coinsLbl.Text, coinsLbl.Parent = "\u{1FA99} 0", modal

    local tabBar = Instance.new("Frame")
    tabBar.Position, tabBar.Size, tabBar.BackgroundTransparency, tabBar.Parent =
        UDim2.fromOffset(16, 54), UDim2.new(1, -32, 0, 34), 1, modal
    local tl = Instance.new("UIListLayout")
    tl.FillDirection, tl.Padding, tl.Parent = Enum.FillDirection.Horizontal, UDim.new(0, 8), tabBar

    local scroll = Instance.new("ScrollingFrame")
    scroll.Position, scroll.Size = UDim2.fromOffset(16, 98), UDim2.new(1, -32, 1, -114)
    scroll.BackgroundTransparency, scroll.BorderSizePixel, scroll.ScrollBarThickness = 1, 0, 6
    scroll.AutomaticCanvasSize, scroll.CanvasSize, scroll.Parent = Enum.AutomaticSize.Y, UDim2.new(), modal
    local grid = Instance.new("UIGridLayout")
    grid.CellSize, grid.CellPadding, grid.SortOrder, grid.Parent =
        UDim2.fromOffset(204, 134), UDim2.fromOffset(12, 12), Enum.SortOrder.LayoutOrder, scroll

    return modal, coinsLbl, tabBar, scroll
end
