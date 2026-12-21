--!strict
local journey = require("../../src/games/grow-brainrot-egg/shared/Journey")
local restore = require("../../src/games/grow-brainrot-egg/server/ProfileRestore")
local mathRules = require("../../src/games/grow-brainrot-egg/shared/MeteorMath")
local mesh = require("../../src/games/grow-brainrot-egg/shared/PetMesh")
local function profile(): any
    return {
        starterEgg = true,
        milestoneTimes = {},
        creatures = {},
        coins = 6500,
        eggs = {},
        rebirths = 0,
        challengeDone = false,
        unlockedZones = {},
    }
end
local p, other = profile(), profile()
local gate = { id = 2, cost = 1500, rebirth = 1 }
assert(not journey.access(p, gate))
assert(journey.unlock(p, gate) and journey.unlock(p, gate) and p.coins == 5000)
local loaded = profile()
restore(loaded, p)
assert(journey.access(loaded, gate) and not journey.access(other, gate))
restore(other, { creatures = { { cps = 10 } }, coins = 5 })
assert(not other.starterEgg and other.creatures[1].baseCps == 10)
assert(not journey.unlock(other, gate) and other.coins == 5)
p.creatures = { { baseCps = 42 } }
for level, goal in { "nest", "crystal", "boss", "smash", "hatch", "fusion", "crystal", "nest", "boss" } do
    local n = level - 1
    local price = mathRules.rebirthCost(n)
    assert(journey.target(n) == goal)
    p.coins = price
    journey.record(p, "wrong")
    assert(not journey.ascend(p, n, price))
    for _ = 1, journey.goal(n) do
        journey.record(p, goal)
    end
    p.coins -= 1
    assert(not journey.ascend(p, n, price))
    p.coins += 1
    assert(journey.ascend(p, n, price) and p.coins == 75 and #p.creatures == 1)
    assert(p.eggs.crystal_egg == level and not journey.ascend(p, n, price))
end
assert(other.coins == 5 and other.rebirths == 0)
assert(mesh("mew_cat") == "BrainrotCat" and mesh("pizza_dino") == "BrainrotDino")
assert(mesh("taco_crab") ~= mesh("rizz_doge"))
