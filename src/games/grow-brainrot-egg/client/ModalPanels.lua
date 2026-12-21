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

local function clearGrid(grid: Frame)
    for _, ch in ipairs(grid:GetChildren()) do
        if ch:IsA("GuiObject") then
            ch:Destroy()
        end
    end
end

function ModalPanels.build(gui: ScreenGui, remotes: { [string]: RemoteEvent }): any
    local currentTab: string? = nil
    local lastState: any = { coins = 0, ownedTools = {}, eggs = {}, collection = {}, rebirths = 0, rebirthCost = 5000 }
    local shell: Frame
    local grid: Frame

    local function close()
        require(script.Parent.EggControls).stop()
        currentTab = nil
        shell.Visible = false
        GuiService.SelectedObject = nil
    end

    shell = UiTheme.modalShell(gui, t("title"), close)
    grid = Instance.new("Frame")
    grid.Position = UDim2.fromOffset(18, 60)
    grid.Size = UDim2.new(1, -36, 1, -76)
    grid.BackgroundTransparency = 1
    grid.Parent = shell
    local layout = Instance.new("UIGridLayout")
    layout.CellSize = UDim2.fromOffset(188, 62)
    layout.CellPadding = UDim2.fromOffset(8, 8)
    layout.Parent = grid

    local function addCard(label: string, color: Color3, onClick: (() -> ())?)
        local btn = UiTheme.pillButton(grid, label, color, UDim2.new(), UDim2.fromOffset(188, 62))
        if onClick then
            btn.Activated:Connect(onClick)
        end
    end

    local function render(tab: string)
        clearGrid(grid)
        local dense = tab == "store" or tab == "book"
        layout.CellSize = if dense then UDim2.fromOffset(138, 55) else UDim2.fromOffset(188, 62)
        ModalRender.tab(tab, lastState, remotes, t, addCard)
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
            currentTab = tab
            shell.Visible = true
            render(tab)
        end,
        updateState = function(s: any)
            lastState = s
            if currentTab and currentTab ~= "robux" then
                render(currentTab)
            end
        end,
        showRobux = function(offer: any)
            currentTab = "robux"
            shell.Visible = true
            clearGrid(grid)
            addCard(t("need_coins") .. "\n" .. t(offer.label or "buy"), UiTheme.BG_TOP, nil)
            addCard(t("robux_fast") .. "\nR$ " .. tostring(offer.robuxPrice or 19), UiTheme.GREEN, function()
                remotes.BuyRobuxItem:FireServer(offer.itemId)
                close()
            end)
        end,
    }
end

return ModalPanels
