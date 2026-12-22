--!strict
-- Full catalog & wheel-equipping modal controller.

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Framework.Capability.Ui.SimulatorTheme)
local MenuCard = require(script.Parent.MenuCard)
local buildShell = require(script.Parent.MenuShell)

local TABS = {
    { id = "All", label = "Todos" },
    { id = "Free", label = "Gratis" },
    { id = "Dance", label = "Baile" },
    { id = "Brainrot", label = "Brainrot" },
    { id = "Pose", label = "Pose" },
}

local function rgb(t: { number }): Color3
    return Color3.fromRGB(t[1], t[2], t[3])
end

local function matches(row: any, tabId: string): boolean
    return tabId == "All" or (tabId == "Free" and (row.Cost or 0) <= 0) or row.Category == tabId
end

return function(gui: ScreenGui, cb: any)
    local activeTab, lastState = 1, nil :: any
    local modal, coinsLbl, tabBar, scroll = buildShell(gui)
    local wrappedCb = {
        onPlay = function(id: string)
            modal.Visible = false
            cb.onPlay(id)
        end,
        onUnlock = cb.onUnlock,
        onToggleEquip = cb.onToggleEquip,
    }
    local tabBtns: { TextButton } = {}
    local function render()
        if not lastState then
            return
        end
        local coins = lastState.Coins or 0
        coinsLbl.Text = `\u{1FA99} {coins}`
        for i, b in ipairs(tabBtns) do
            b.BackgroundColor3 = if i == activeTab then Color3.fromRGB(168, 72, 232) else rgb(Theme.Surface)
        end
        for _, child in ipairs(scroll:GetChildren()) do
            if child:IsA("Frame") then
                child:Destroy()
            end
        end
        local tabId, firstBtn = TABS[activeTab].id, nil :: TextButton?
        for idx, row in ipairs(lastState.Emotes or {}) do
            if matches(row, tabId) then
                local btn = MenuCard.build(scroll, idx, row, coins, wrappedCb)
                firstBtn = firstBtn or btn
            end
        end
        if modal.Visible and firstBtn then
            GuiService.SelectedObject = firstBtn
        end
    end

    for i, tab in ipairs(TABS) do
        tabBtns[i] = MenuCard.button(
            tabBar,
            tab.label,
            rgb(Theme.Surface),
            UDim2.new(),
            UDim2.fromOffset(92, 30),
            function()
                activeTab = i
                render()
            end
        )
    end
    return {
        isOpen = function(): boolean
            return modal.Visible
        end,
        setOpen = function(open: boolean)
            modal.Visible = open
            if open then
                render()
            end
        end,
        cycleTab = function(delta: number)
            activeTab = ((activeTab - 1 + delta) % #TABS) + 1
            render()
        end,
        render = function(state: any)
            lastState = state
            render()
        end,
    }
end
