--!strict
local GuiService = game:GetService("GuiService")
local LocalizationService = game:GetService("LocalizationService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalePack = require(ReplicatedStorage.Games.GrowBrainrotEgg.LocalePack)
local draw = require(script.Parent.MenuContents)
local ModalTabs = require(script.Parent.ModalTabs)
local UiTheme = require(script.Parent.UiTheme)
local egg = require(script.Parent.EggControls)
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
    local quoteVersion = 0
    local function close()
        egg.stop()
        currentTab, shell.Visible, GuiService.SelectedObject = nil, false, nil
        tabs.setActive(nil)
        if previous and previous:IsDescendantOf(gui) then
            GuiService.SelectedObject = previous
        end
        previous = nil
    end
    shell = UiTheme.modalShell(gui, t("title"), close)
    require(script.Parent.MenuFit)(gui, shell)
    tabs = ModalTabs.build(gui, shell, t, function(id)
        open(id)
    end, close)
    local render: (string) -> ()
    local wheelCooldown = require(script.Parent.WheelCooldown)(function()
        if currentTab == "wheel" then
            render("wheel")
        end
    end)
    local pages = require(script.Parent.PagedCards)(shell, function()
        if currentTab then
            render(currentTab)
        end
    end)
    render = function(tab: string)
        draw(tab, lastState, remotes, t, pages, function()
            if currentTab then
                render(currentTab)
            end
        end, open)
        wheelCooldown(tab, lastState)
    end
    open = function(tab: string)
        if not currentTab then
            previous = GuiService.SelectedObject
        end
        if tab:sub(1, 3) == "egg" or tab == "odds" then
            egg.pause()
        else
            egg.stop()
        end
        currentTab, GuiService.SelectedObject, shell.Visible = tab, nil, true
        tabs.setActive(tab)
        render(tab)
    end
    local function refresh()
        if currentTab and currentTab ~= "robux" and not game:GetService("UserInputService"):GetFocusedTextBox() then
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
        setBalance = tabs.setBalance,
        updateState = function(s: any)
            tabs.setBalance(s.coins or 0)
            s.nextFreeSpin = workspace:GetServerTimeNow() + (s.spinCooldown or 0)
            lastState = s
            refresh()
        end,
        showRobux = function(offer: any)
            quoteVersion += 1
            local version = quoteVersion
            currentTab, shell.Visible = "robux", true
            tabs.setActive("robux")
            require(script.Parent.QuotePanel)(offer, t, remotes, pages, close, function()
                return currentTab == "robux" and quoteVersion == version
            end)
        end,
    }
end
return ModalPanels
