--!strict
local shared = game.ReplicatedStorage.Games.GrowBrainrotEgg
local eggs = require(shared.Eggs)
local pets = require(shared.Brainrots)
local mutations = require(shared.Mutations)
local odds = require(shared.EggOdds)
local theme = require(script.Parent.UiTheme)
local View = {}
local selected = "meteor_egg"

function View.select(id: string)
    selected = id
end

function View.render(state: any, t: any, add: any, navigate: any)
    local egg = eggs.byId(selected)
    if not egg then
        return
    end
    add(t("eggs") .. "\n" .. t(egg.nameKey), theme.GOLD, function()
        navigate("eggs")
    end)
    add(t("prob_round"), theme.BG_TOP, nil)
    local essence = require(script.Parent.EggControls).selected()
    for _, result in odds.outcomes(egg, pets.list(), mutations.list(), state.luck or 1, essence) do
        local color = Color3.fromRGB(table.unpack(result.pet.color))
        local percent = string.format("%.6f", result.percent):gsub("0+$", ""):gsub("%.$", "")
        add(
            `{result.pet.name} · {t("mut_" .. result.mutation)}\n{percent}%`,
            color,
            nil,
            { kind = "pet", id = result.pet.id, color = color }
        )
    end
end

return View
