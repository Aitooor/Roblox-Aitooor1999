--!strict
-- Match MeteorMath's independent rarity, species and mutation rolls.
local Odds = {}
local rarities = { "Common", "Rare", "Epic", "Mythic", "Secret" }

function Odds.outcomes(egg: any, pets: { any }, mutations: { any }, luck: number, essence: string?): { any }
    local weights, total = {}, 0
    for _, rarity in rarities do
        local factor = if rarity == "Epic" or rarity == "Mythic" or rarity == "Secret" then luck else 1
        weights[rarity] = (egg.rarityWeights[rarity] or 0) * factor
        total += weights[rarity]
    end
    local mutTotal, mutWeights = 0, {}
    for _, mutation in mutations do
        local weight = if essence
            then (if mutation.id == essence then 1 else 0)
            else mutation.weight * (if mutation.id == "normal" then 1 else luck)
        mutWeights[mutation.id] = weight
        mutTotal += weight
    end
    local out = {}
    if total <= 0 or mutTotal <= 0 then
        return out
    end
    for _, rarity in rarities do
        local pool, sum = {}, 0
        for _, pet in pets do
            if pet.rarity == rarity then
                table.insert(pool, pet)
                sum += pet.weight
            end
        end
        if sum <= 0 then
            pool, sum = pets, 0
            for _, pet in pets do
                sum += pet.weight
            end
        end
        if sum > 0 and weights[rarity] > 0 then
            for _, pet in pool do
                for _, mutation in mutations do
                    local chance = weights[rarity] / total * pet.weight / sum * mutWeights[mutation.id] / mutTotal
                    if chance > 0 then
                        table.insert(out, { pet = pet, mutation = mutation.id, percent = chance * 100 })
                    end
                end
            end
        end
    end
    return out
end

return Odds
