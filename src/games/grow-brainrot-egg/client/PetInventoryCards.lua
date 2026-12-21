--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Brainrots = require(ReplicatedStorage.Games.GrowBrainrotEgg.Brainrots)
local NumberFormat = require(script.Parent.NumberFormat)
local UiTheme = require(script.Parent.UiTheme)

return function(
    state: any,
    remotes: { [string]: RemoteEvent },
    add: (string, Color3, (() -> ())?, any?) -> (),
    navigate: (string) -> ()
)
    add("EQUIPAR MEJORES\nOrdenar por CPS", UiTheme.GOLD, function()
        remotes.ManagePets:FireServer("equip_best")
    end)
    add("FUSIÓN x3\nVer combinaciones", Color3.fromRGB(168, 72, 232), function()
        navigate("fuse")
    end)
    local stacks: { [string]: any } = {}
    local order: { string } = {}
    for _, c in ipairs(state.creatures or {}) do
        local key = tostring(c.creatureId) .. ":" .. tostring(c.mutationId)
        if not stacks[key] then
            stacks[key] = { creature = c, count = 0 }
            table.insert(order, key)
        end
        stacks[key].count += 1
    end
    if #order == 0 then
        add("SIN MASCOTAS\nAbre un huevo para empezar", UiTheme.BG_TOP, nil)
    end
    for _, key in order do
        local stack = stacks[key]
        local c = stack.creature
        local b = Brainrots.byId(c.creatureId)
        if b then
            local color = Color3.fromRGB(b.color[1], b.color[2], b.color[3])
            local cps = NumberFormat.compact(c.baseCps or c.cps or b.baseCps or 1)
            add(`{b.name} x{stack.count}\n+{cps}/s • {c.mutationId or "normal"}`, color, nil, {
                kind = "pet",
                id = b.id,
                color = color,
            })
        end
    end
end
