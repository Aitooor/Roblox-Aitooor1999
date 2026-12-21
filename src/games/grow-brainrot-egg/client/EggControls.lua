--!strict
local RS = game:GetService("ReplicatedStorage")
local Mutations = require(RS.Games.GrowBrainrotEgg.Mutations)
local Theme = require(script.Parent.UiTheme)
local Controls = {}
local selected: string? = nil
local auto = false
local running: string? = nil
local inventory: any = {}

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

function Controls.render(state: any, _remotes: any, _t: any, add: any)
    local spanish = game:GetService("LocalizationService").RobloxLocaleId:sub(1, 2) == "es"
    local names = {
        normal = "Normal",
        gold = "Oro",
        ice = "Hielo",
        neon = "Neón",
        rainbow = "Arcoíris",
        galaxy = "Galaxia",
        glitch = "Glitch",
    }
    inventory = state
    local options = {}
    for _, m in Mutations.list() do
        if state.essences and (state.essences[m.id] or 0) > 0 then
            table.insert(options, m.id)
        end
    end
    local index = table.find(options, selected) or 0
    selected = options[index]
    local label = if selected
        then (if spanish then names[selected] else selected) .. " x" .. state.essences[selected]
        else "-"
    add((if spanish then "Esencia" else "Essence") .. "\n" .. label, Theme.BG_TOP, function()
        selected = options[index + 1]
    end)
    add(
        if running then (if spanish then "Detener" else "Stop") else "Auto: " .. (if auto then "ON" else "OFF"),
        if auto then Theme.GREEN else Theme.BG_TOP,
        function()
            auto = not auto
            running = nil
        end
    )
end
function Controls.stop()
    running = nil
    auto = false
end
return Controls
