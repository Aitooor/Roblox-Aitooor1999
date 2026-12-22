--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Brainrots = require(ReplicatedStorage.Games.GrowBrainrotEgg.Brainrots)
local NumberFormat = require(script.Parent.NumberFormat)
local UiTheme = require(script.Parent.UiTheme)
local Fusion = require(ReplicatedStorage.Games.GrowBrainrotEgg.FusionRules)
local text = require(script.Parent.UiText)
local filters = { "all", "rare", "fuseable" }
local filter = 1

return function(
    tab: string,
    state: any,
    remotes: { [string]: RemoteEvent },
    t: (string) -> string,
    add: (string, Color3, (() -> ())?, any?) -> (),
    navigate: (string) -> ()
)
    if tab == "pet_options" then
        add(text("best_pets"), UiTheme.GOLD, function()
            remotes.ManagePets:FireServer("equip_best")
        end, "pets")
        add(text("fuse"), UiTheme.BG_TOP, function()
            navigate("fuse")
        end, "fuse")
        add(t("sell_weak"), UiTheme.BG_TOP, function()
            remotes.ManagePets:FireServer("sell_weak")
        end, "coins")
        add(text("filter") .. "\n" .. text(filters[filter]), UiTheme.BG_TOP, function()
            filter = filter % #filters + 1
            navigate("pets")
        end, "book")
        return
    end
    add(text("pet_options"), UiTheme.GOLD, function()
        navigate("pet_options")
    end, "pets")
    local shown = 0
    for _, stack in state.petStacks or {} do
        local c = stack.creature
        local b = Brainrots.byId(c.creatureId)
        local rare = b and b.rarity ~= "Common"
        local ready = stack.count >= 3 and Fusion.nextMutation(c.mutationId) ~= nil
        if b and (filter == 1 or (filter == 2 and rare) or (filter == 3 and ready)) then
            shown += 1
            local color = Color3.fromRGB(b.color[1], b.color[2], b.color[3])
            local cps = NumberFormat.compact(c.baseCps or c.cps or b.baseCps or 1)
            add(`{b.name} x{stack.count}\n+{cps}/s • {c.mutationId or "normal"}`, color, nil, {
                kind = "pet",
                id = b.id,
                color = color,
            })
        end
    end
    if shown == 0 then
        add(text("eggs"), UiTheme.BG_TOP, function()
            navigate("eggs")
        end, "eggs")
    end
end
