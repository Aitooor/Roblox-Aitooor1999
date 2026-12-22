--!strict
local RS = game:GetService("ReplicatedStorage")
local Mutations = require(RS.Games.GrowBrainrotEgg.Mutations)
local Theme = require(script.Parent.UiTheme)

local Controls = {}
local QUANTITIES = { 1, 5, 10 }
local selected: string? = nil
local auto = false
local running: string? = nil
local qtyIndex = 1
local inventory: any = {}

function Controls.getQty(): number
    return QUANTITIES[qtyIndex]
end

function Controls.selected(): string?
    return selected
end

function Controls.hatch(remotes: any, id: string)
    if running then
        running = nil
        return
    end
    if not auto then
        remotes.HatchEgg:FireServer(id, selected)
        return
    end
    running = id
    task.spawn(function()
        while running == id and (inventory.eggs[id] or 0) > 0 do
            remotes.HatchEgg:FireServer(id, selected)
            task.wait(1)
        end
        if running == id then
            running = nil
        end
    end)
end

function Controls.render(state: any, _remotes: any, t: any, add: any, onRefresh: (() -> ())?)
    inventory = state
    local options = {}
    for _, m in Mutations.list() do
        if state.essences and (state.essences[m.id] or 0) > 0 then
            table.insert(options, m.id)
        end
    end
    local index = table.find(options, selected) or 0
    selected = options[index]
    local label = if selected then t("mut_" .. selected) .. " x" .. state.essences[selected] else "-"
    add(t("essence") .. "\n" .. label, Theme.BG_TOP, function()
        selected = options[index + 1]
        if onRefresh then
            onRefresh()
        end
    end)
    add(
        if running then t("stop") else "Auto: " .. (if auto then "ON" else "OFF"),
        if auto then Theme.GREEN else Theme.BG_TOP,
        function()
            auto = not auto
            running = nil
            if onRefresh then
                onRefresh()
            end
        end
    )
    add(t("buy_qty") .. "\nx" .. tostring(QUANTITIES[qtyIndex]), Theme.GOLD, function()
        qtyIndex = (qtyIndex % #QUANTITIES) + 1
        if onRefresh then
            onRefresh()
        end
    end)
end

function Controls.stop()
    running = nil
    auto = false
end

return Controls
