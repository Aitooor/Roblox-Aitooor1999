--!strict
local shared = game.ReplicatedStorage.Games.GrowBrainrotEgg
local Brainrots = require(shared.Brainrots)
local GiantEggRules = require(shared.GiantEggRules)
local rng = Random.new()
return function(mutId: string): Brainrots.Brainrot
    local pool, minRank = {}, GiantEggRules.mutationRank(mutId)
    for _, b in ipairs(Brainrots.list()) do
        if b.rarity == "Rare" or b.rarity == "Epic" or (minRank >= 4 and b.rarity == "Mythic") then
            table.insert(pool, b)
        end
    end
    return if #pool > 0 then pool[rng:NextInteger(1, #pool)] else Brainrots.list()[1]
end
