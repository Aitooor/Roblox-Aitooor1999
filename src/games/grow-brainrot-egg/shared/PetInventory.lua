--!strict
-- Keep the first copy after each rebirth. Mutated pets are never auto-sold.
return function(p: any, b: any, m: any): number
    if p.autoSell and p.ownedPasses.super_magnet and b.rarity == "Common" and m.id == "normal" then
        for _, pet in p.creatures do
            if pet.creatureId == b.id and pet.mutationId == "normal" then
                return 30 * b.baseCps
            end
        end
    end
    table.insert(p.creatures, { creatureId = b.id, mutationId = m.id, baseCps = b.baseCps * m.mult })
    return 0
end
