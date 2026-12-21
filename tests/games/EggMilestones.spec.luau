--!strict
-- Unit tests for CollectionRewards milestones and luck stacking.

local CollectionRewards = require("../../src/games/grow-brainrot-egg/shared/CollectionRewards")
local Eggs = require("../../src/games/grow-brainrot-egg/shared/Eggs")

local list = CollectionRewards.list()
assert(#list == 4, "Expected 4 milestones")
assert(list[1].count == 5 and list[2].count == 10 and list[3].count == 15 and list[4].count == 20)

for _, m in ipairs(list) do
    assert(CollectionRewards.byCount(m.count) == m, "byCount lookup mismatch")
    assert(Eggs.byId(m.eggId) ~= nil, "Milestone eggId must exist in Eggs catalog: " .. m.eggId)
    assert(m.coins > 0 and m.eggQty >= 1 and m.luckBonus > 0)
end

assert(CollectionRewards.byCount(7) == nil)
assert(CollectionRewards.discoveredCount(nil) == 0)
assert(CollectionRewards.luckMultiplier(nil) == 1)

local col: { [string]: boolean } = {}
for i = 1, 5 do
    col["pet_" .. tostring(i)] = true
end
assert(CollectionRewards.discoveredCount(col) == 5)
assert(CollectionRewards.canClaim(col, {}, 5) == true)
assert(CollectionRewards.canClaim(col, {}, 10) == false)
assert(CollectionRewards.canClaim(col, { ["5"] = true }, 5) == false)

local claimed = { ["5"] = true }
assert(math.abs(CollectionRewards.luckMultiplier(claimed) - 1.1) < 1e-6)
claimed["10"] = true
assert(math.abs(CollectionRewards.luckMultiplier(claimed) - 1.35) < 1e-6)
claimed["15"] = true
claimed["20"] = true
assert(math.abs(CollectionRewards.luckMultiplier(claimed) - 2.85) < 1e-6)

print("EggMilestones OK")
