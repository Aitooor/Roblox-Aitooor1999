--!strict
-- Pure sorting and pruning helpers for Equip Best 12 and Sell Weak Pets.

local PetSort = {}

PetSort.DEFAULT_KEEP = 12
PetSort.SELL_MULT = 25

function PetSort.stacks(creatures: { any }): { any }
    local byKey: { [string]: any } = {}
    local out = {}
    for _, c in creatures do
        local key = tostring(c.creatureId) .. ":" .. tostring(c.mutationId)
        if not byKey[key] then
            byKey[key] = { creature = c, count = 0 }
            table.insert(out, byKey[key])
        end
        byKey[key].count += 1
    end
    table.sort(out, function(a, b)
        return (a.creature.baseCps or 0) > (b.creature.baseCps or 0)
    end)
    return out
end

function PetSort.signature(creatures: { any }): string
    local parts = {}
    for _, c in creatures do
        table.insert(parts, tostring(c.creatureId) .. ":" .. tostring(c.mutationId) .. ":" .. tostring(c.baseCps))
    end
    return table.concat(parts, "|")
end

function PetSort.sortBest(creatures: { any }): { any }
    local sorted = table.clone(creatures)
    table.sort(sorted, function(a, b)
        return (a.baseCps or 0) > (b.baseCps or 0)
    end)
    return sorted
end

function PetSort.pruneWeak(creatures: { any }, keepTop: number?): ({ any }, number, number)
    local limit = keepTop or PetSort.DEFAULT_KEEP
    local sorted = PetSort.sortBest(creatures)
    local kept: { any } = {}
    local soldCount = 0
    local payout = 0
    for i, c in ipairs(sorted) do
        local isMutated = c.mutationId ~= nil and c.mutationId ~= "normal"
        if i <= limit or isMutated then
            table.insert(kept, c)
        else
            soldCount += 1
            payout += math.floor((c.baseCps or 0) * PetSort.SELL_MULT)
        end
    end
    return kept, soldCount, payout
end

return PetSort
