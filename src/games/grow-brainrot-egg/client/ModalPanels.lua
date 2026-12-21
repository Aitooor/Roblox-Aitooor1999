--!strict
local GuiService = game:GetService("GuiService")
local LocalizationService = game:GetService("LocalizationService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CardBuilder = require(script.Parent.CardBuilder)
local LocalePack = require(ReplicatedStorage.Games.GrowBrainrotEgg.LocalePack)
local ModalRender = require(script.Parent.ModalRender)
local ModalTabs = require(script.Parent.ModalTabs)
local UiTheme = require(script.Parent.UiTheme)
local clearGrid, focus = require(script.Parent.ClearGrid), require(script.Parent.PanelFocus)
local ModalPanels = {}
local function t(key: string): string
    return LocalePack.t(LocalizationService.RobloxLocaleId, key)
end
function ModalPanels.build(gui: ScreenGui, remotes: { [string]: RemoteEvent }): any
    local currentTab: string? = nil
    local lastState: any = { coins = 0, ownedTools = {}, eggs = {}, collection = {}, rebirths = 0, rebirthCost = 5000 }
    local shell: Frame
    local tabs: any
    local open: (string) -> ()
    local previous: GuiObject? = nil
    local function close()
        require(script.Parent.EggControls).stop()
        currentTab, shell.Visible, GuiService.SelectedObject = nil, false, nil
        tabs.setActive(nil)
        if previous and previous:IsDescendantOf(gui) then
            GuiService.SelectedObject = previous
        end
        previous = nil
    end
    shell = UiTheme.modalShell(gui, t("title"), close)
    tabs = ModalTabs.build(gui, shell, t, function(id)
        open(id)
    end, close)
    local grid, layout = require(script.Parent.PanelGrid)(shell)
    local function addCard(label: string, color: Color3, onClick: (() -> ())?, preview: any?)
        local btn = CardBuilder.make(grid, label, color, UDim2.fromOffset(188, 62), onClick, preview)
        btn.LayoutOrder, btn.Selectable = #grid:GetChildren(), onClick ~= nil
    end
    local function render(tab: string)
        local order = focus.before(grid)
        clearGrid(grid)
        local dense = tab == "store" or tab == "book"
        layout.CellSize = if dense then UDim2.fromOffset(146, 56) else UDim2.fromOffset(188, 62)
        layout.CellPadding = if dense then UDim2.fromOffset(8, 6) else UDim2.fromOffset(8, 8)
        if tab == "rewards" then
            require(script.Parent.DailyCards)(grid, lastState, remotes, t, addCard)
        end
        ModalRender.tab(tab, lastState, remotes, t, addCard, function()
            if currentTab then
                render(currentTab)
            end
        end, open)
        focus.restore(grid, order)
    end
    open = function(tab: string)
        if not currentTab then
            previous = GuiService.SelectedObject
        end
        require(script.Parent.EggControls).stop()
        grid.CanvasPosition, currentTab, GuiService.SelectedObject, shell.Visible = Vector2.zero, tab, nil, true
        tabs.setActive(tab)
        render(tab)
    end
    local function refresh()
        if currentTab and currentTab ~= "robux" then
            render(currentTab)
        end
    end
    require(script.Parent.PanelInput).bind(shell, function()
        return currentTab
    end, open, close)
    return {
        open = open,
        close = close,
        refresh = refresh,
        updateState = function(s: any)
            if currentTab == "rewards" and require(script.Parent.SeasonCards).unchanged(lastState, s) then
                lastState = s
                return
            end
            lastState = s
            refresh()
        end,
        showRobux = function(offer: any)
            grid.CanvasPosition, currentTab, shell.Visible = Vector2.zero, "robux", true
            tabs.setActive("robux")
            local order = focus.before(grid)
            clearGrid(grid)
            addCard(t("need_coins") .. "\n" .. t(offer.label or "buy"), UiTheme.BG_TOP, nil)
            addCard(t("robux_fast") .. "\nR$ " .. tostring(offer.robuxPrice or 19), UiTheme.GREEN, function()
                remotes.BuyRobuxItem:FireServer(offer.itemId)
                close()
            end)
            focus.restore(grid, order)
        end,
    }
end
return ModalPanels
