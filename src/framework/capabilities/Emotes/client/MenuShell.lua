--!strict
-- Modal surface, coin header, filters and catalog grid.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Theme = require(ReplicatedStorage.Framework.Capability.Ui.SimulatorTheme)
local ModalSurface = require(script.Parent.Parent.Ui.ModalSurface)
local MenuCard = require(script.Parent.MenuCard)

local function rgb(t: { number }): Color3
    return Color3.fromRGB(t[1], t[2], t[3])
end

return function(gui: ScreenGui, turnPage: (number) -> ())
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
    modal.Name, modal.Size = "EmotesMenuModal", UDim2.fromOffset(680, 430)
    modal:GetPropertyChangedSignal("Visible"):Connect(function()
        gui:SetAttribute("CatalogOpen", modal.Visible)
    end)

    local coinsLbl = Instance.new("TextLabel")
    coinsLbl.Position, coinsLbl.Size = UDim2.new(1, -180, 0, 10), UDim2.fromOffset(122, 26)
    coinsLbl.BackgroundTransparency, coinsLbl.Font, coinsLbl.TextSize = 1, Enum.Font.GothamBlack, 15
    coinsLbl.TextColor3, coinsLbl.TextXAlignment, coinsLbl.ZIndex =
        Color3.fromRGB(255, 206, 56), Enum.TextXAlignment.Right, 4
    coinsLbl.Text, coinsLbl.Parent = "$ 0", modal

    local tabBar = Instance.new("Frame")
    tabBar.Position, tabBar.Size, tabBar.BackgroundTransparency, tabBar.Parent =
        UDim2.fromOffset(16, 54), UDim2.new(1, -32, 0, 34), 1, modal
    local tl = Instance.new("UIListLayout")
    tl.FillDirection, tl.Padding, tl.Parent = Enum.FillDirection.Horizontal, UDim.new(0, 8), tabBar

    local cards = Instance.new("Frame")
    cards.Name, cards.Position, cards.Size = "CatalogCards", UDim2.fromOffset(16, 98), UDim2.new(1, -32, 0, 280)
    cards.BackgroundTransparency, cards.Parent = 1, modal
    local grid = Instance.new("UIGridLayout")
    grid.CellSize, grid.CellPadding, grid.SortOrder, grid.Parent =
        UDim2.fromOffset(204, 134), UDim2.fromOffset(12, 12), Enum.SortOrder.LayoutOrder, cards
    grid.FillDirectionMaxCells = 3

    local function arrow(text: string, x: number, delta: number)
        return MenuCard.button(
            modal,
            text,
            rgb(Theme.Surface),
            UDim2.fromOffset(x, 388),
            UDim2.fromOffset(46, 30),
            function()
                turnPage(delta)
            end
        )
    end
    local previous, nextPage = arrow("◀", 250, -1), arrow("▶", 384, 1)
    local indicator = Instance.new("TextLabel")
    indicator.Position, indicator.Size = UDim2.fromOffset(300, 388), UDim2.fromOffset(80, 30)
    indicator.BackgroundTransparency, indicator.TextColor3, indicator.Font, indicator.TextSize =
        1, Color3.new(1, 1, 1), Enum.Font.GothamBlack, 17
    indicator.Parent = modal
    local function showPage(page: number, lastPage: number)
        indicator.Text, indicator.Visible = `{page} / {lastPage}`, lastPage > 1
        previous.Visible, nextPage.Visible = page > 1, page < lastPage
    end

    return modal, coinsLbl, tabBar, cards, showPage
end
