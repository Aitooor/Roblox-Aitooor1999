--!strict
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Framework.Capability.Ui.SimulatorTheme)
local MenuCard = require(script.Parent.MenuCard)
local buildShell = require(script.Parent.MenuShell)
local PAGE_SIZE = 6

local TABS = {
    { id = "All", label = "Todos" },
    { id = "Free", label = "Gratis" },
    { id = "Dance", label = "Baile" },
    { id = "Brainrot", label = "Brainrot" },
    { id = "Pose", label = "Pose" },
}

local surface = Color3.fromRGB(table.unpack(Theme.Surface))

local function matches(row: any, tabId: string): boolean
    return tabId == "All" or (tabId == "Free" and (row.Cost or 0) <= 0) or row.Category == tabId
end

return function(gui: ScreenGui, cb: any)
    local activeTab, page, lastState = 1, 1, nil :: any
    local render: () -> ()
    local modal, coinsLbl, tabBar, cards, showPage = buildShell(gui, function(delta)
        page += delta
        render()
    end)
    local wrappedCb = {
        onPlay = function(id: string)
            modal.Visible = false
            cb.onPlay(id)
        end,
        onUnlock = cb.onUnlock,
        onToggleEquip = cb.onToggleEquip,
    }
    local tabBtns: { TextButton } = {}
    render = function()
        if not lastState then
            return
        end
        local coins = lastState.Coins or 0
        coinsLbl.Text = `$ {coins}`
        for i, b in ipairs(tabBtns) do
            b.BackgroundColor3 = if i == activeTab then Color3.fromRGB(168, 72, 232) else surface
        end
        for _, child in ipairs(cards:GetChildren()) do
            if child:IsA("Frame") then
                child:Destroy()
            end
        end
        local tabId, entries = TABS[activeTab].id, {}
        for _, row in ipairs(lastState.Emotes or {}) do
            if matches(row, tabId) then
                table.insert(entries, row)
            end
        end
        local lastPage = math.max(1, math.ceil(#entries / PAGE_SIZE))
        page = math.clamp(page, 1, lastPage)
        showPage(page, lastPage)
        local firstBtn: TextButton? = nil
        for idx = (page - 1) * PAGE_SIZE + 1, math.min(page * PAGE_SIZE, #entries) do
            local button = MenuCard.build(cards, idx, entries[idx], coins, wrappedCb)
            firstBtn = firstBtn or button
        end
        if modal.Visible then
            GuiService.SelectedObject = firstBtn or tabBtns[activeTab]
        end
    end

    for i, tab in ipairs(TABS) do
        tabBtns[i] = MenuCard.button(tabBar, tab.label, surface, UDim2.new(), UDim2.fromOffset(92, 30), function()
            activeTab, page = i, 1
            render()
        end)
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
            activeTab, page = ((activeTab - 1 + delta) % #TABS) + 1, 1
            render()
        end,
        render = function(state: any)
            lastState = state
            render()
        end,
    }
end
