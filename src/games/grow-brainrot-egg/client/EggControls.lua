--!strict
local RS = game:GetService("ReplicatedStorage")
local Mutations = require(RS.Games.GrowBrainrotEgg.Mutations)
local Theme = require(script.Parent.UiTheme)
local AutoHatch = require(script.Parent.AutoHatch)

local Controls = {}
local QUANTITIES = { 1, 5, 10 }
local selected: string? = nil
local auto = false
local refresh: (() -> ())? = nil
local qtyIndex = 1
local inventory: any = {}

function Controls.getQty(): number
    return QUANTITIES[qtyIndex]
end

function Controls.selected(): string?
    return selected
end

function Controls.hatch(remotes: any, id: string)
    if AutoHatch.active() then
        AutoHatch.stop()
        if refresh then
            refresh()
        end
        return
    end
    if not auto then
        remotes.HatchEgg:FireServer(id, selected)
        return
    end
    AutoHatch.start(function()
        remotes.HatchEgg:FireServer(id, selected)
    end, function()
        return ((inventory.eggs or {})[id] or 0) > 0
    end, refresh)
end

function Controls.update(state: any, onRefresh: (() -> ())?)
    inventory = state
    refresh = onRefresh
    if selected and ((state.essences or {})[selected] or 0) <= 0 then
        selected = nil
    end
end

function Controls.hatchLabel(t: any): string
    return if AutoHatch.active() then t("stop") else t("hatch")
end

function Controls.render(state: any, _remotes: any, t: any, add: any, onRefresh: (() -> ())?)
    Controls.update(state, onRefresh)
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
        if AutoHatch.active() then t("stop") else "Auto: " .. (if auto then "ON" else "OFF"),
        if auto then Theme.GREEN else Theme.BG_TOP,
        function()
            auto = not auto
            AutoHatch.stop()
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
    AutoHatch.stop()
    auto = false
    refresh = nil
end

Controls.pause = AutoHatch.stop

return Controls
