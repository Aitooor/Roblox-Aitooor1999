--!strict
local GuiService = game:GetService("GuiService")
local LocalizationService = game:GetService("LocalizationService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalePack = require(ReplicatedStorage.Games.GrowBrainrotEgg.LocalePack)
local ModalRender = require(script.Parent.ModalRender)
local ModalTabs = require(script.Parent.ModalTabs)
local UiTheme = require(script.Parent.UiTheme)
local clearGrid = require(script.Parent.ClearGrid)
local focus = require(script.Parent.PanelFocus)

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
    local function close()
        require(script.Parent.EggControls).stop()
        currentTab, shell.Visible, GuiService.SelectedObject = nil, false, nil
        tabs.setActive(nil)
    end
    shell = UiTheme.modalShell(gui, t("title"), close)
    tabs = ModalTabs.build(gui, shell, t, function(id)
        open(id)
    end, close)
    local grid, layout = require(script.Parent.PanelGrid)(shell)
    local function addCard(label: string, color: Color3, onClick: (() -> ())?)
        local btn = UiTheme.pillButton(grid, label, color, UDim2.new(), UDim2.fromOffset(188, 62))
        btn.LayoutOrder, btn.Selectable = #grid:GetChildren(), onClick ~= nil
        if onClick then
            btn.Activated:Connect(onClick)
        end
    end

    local function render(tab: string)
        local order = focus.before(grid)
        clearGrid(grid)
        local dense = tab == "store" or tab == "book"
        layout.CellSize = if dense then UDim2.fromOffset(138, 55) else UDim2.fromOffset(188, 62)
        if tab == "rewards" then
            require(script.Parent.DailyCards)(grid, lastState, remotes, t, addCard)
        end
        ModalRender.tab(tab, lastState, remotes, t, addCard, function()
            if currentTab then
                render(currentTab)
            end
        end)
        focus.restore(grid, order)
    end

    open = function(tab: string)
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
