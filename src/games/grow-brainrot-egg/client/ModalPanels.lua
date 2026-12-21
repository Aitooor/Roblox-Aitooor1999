--!strict
local GuiService = game:GetService("GuiService")
local LocalizationService = game:GetService("LocalizationService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local LocalePack = require(ReplicatedStorage.Games.GrowBrainrotEgg.LocalePack)
local ModalRender = require(script.Parent.ModalRender)
local UiTheme = require(script.Parent.UiTheme)

local ModalPanels = {}

local function t(key: string): string
    return LocalePack.t(LocalizationService.RobloxLocaleId, key)
end

local clearGrid = require(script.Parent.ClearGrid)
local focus = require(script.Parent.PanelFocus)
function ModalPanels.build(gui: ScreenGui, remotes: { [string]: RemoteEvent }): any
    local currentTab: string? = nil
    local lastState: any = { coins = 0, ownedTools = {}, eggs = {}, collection = {}, rebirths = 0, rebirthCost = 5000 }
    local shell: Frame

    local function close()
        require(script.Parent.EggControls).stop()
        currentTab = nil
        shell.Visible = false
        GuiService.SelectedObject = nil
    end

    shell = UiTheme.modalShell(gui, t("title"), close)
    local grid, layout = require(script.Parent.PanelGrid)(shell)
    local function addCard(label: string, color: Color3, onClick: (() -> ())?)
        local btn = UiTheme.pillButton(grid, label, color, UDim2.new(), UDim2.fromOffset(188, 62))
        btn.LayoutOrder = #grid:GetChildren()
        btn.Selectable = onClick ~= nil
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
        ModalRender.tab(tab, lastState, remotes, t, addCard)
        focus.restore(grid, order)
    end

    UserInputService.InputBegan:Connect(function(input: InputObject, gpe: boolean)
        if
            not gpe
            and currentTab
            and (input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.ButtonB)
        then
            close()
        end
    end)

    return {
        open = function(tab: string)
            require(script.Parent.EggControls).stop()
            grid.CanvasPosition = Vector2.zero
            currentTab = tab
            GuiService.SelectedObject = nil
            shell.Visible = true
            render(tab)
        end,
        updateState = function(s: any)
            if currentTab == "rewards" and require(script.Parent.SeasonCards).unchanged(lastState, s) then
                lastState = s
                return
            end
            lastState = s
            if currentTab and currentTab ~= "robux" then
                render(currentTab)
            end
        end,
        showRobux = function(offer: any)
            grid.CanvasPosition = Vector2.zero
            currentTab = "robux"
            local order = focus.before(grid)
            shell.Visible = true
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
