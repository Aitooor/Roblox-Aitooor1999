--!strict
-- Unit tests for PetSort sorting, mutation preservation, and weak-pet pruning.

local PetSort = require("../../src/games/grow-brainrot-egg/shared/PetSort")

local function pet(id: string, mut: string, cps: number)
    return { creatureId = id, mutationId = mut, baseCps = cps }
end

local input = { pet("a", "normal", 2), pet("b", "normal", 10), pet("c", "gold", 5) }
local sorted = PetSort.sortBest(input)
assert(sorted ~= input, "sortBest must return a new array")
assert(input[1].creatureId == "a", "sortBest must not mutate input")
assert(sorted[1].creatureId == "b" and sorted[2].creatureId == "c" and sorted[3].creatureId == "a", "Bad sort order")

local emptyKept, emptySold, emptyPay = PetSort.pruneWeak({}, 12)
assert(#emptyKept == 0 and emptySold == 0 and emptyPay == 0, "Empty prune mismatch")

local mixed = {
    pet("n1", "normal", 1.5),
    pet("n2", "normal", 3),
    pet("m1", "rainbow", 0.5),
    pet("n3", "normal", 8),
    pet("n4", "normal", 2.9),
}
local kept, sold, payout = PetSort.pruneWeak(mixed, 2)
assert(#kept == 3, "Expected top 2 plus mutated pet kept")
assert(kept[1].creatureId == "n3" and kept[2].creatureId == "n2" and kept[3].creatureId == "m1", "Bad kept list")
assert(sold == 2, "Expected 2 normal extras sold")
assert(payout == math.floor(2.9 * 25) + math.floor(1.5 * 25), "Bad sell payout")

local bigList = {}
for i = 1, 14 do
    table.insert(bigList, pet("p" .. tostring(i), "normal", i))
end
local dKept, dSold, dPay = PetSort.pruneWeak(bigList)
assert(#dKept == 12 and dSold == 2 and dPay == (2 + 1) * 25, "Default keepTop=12 failed")

print("EggPetSort OK")
