--!strict
local patterns = require("../../src/games/grow-brainrot-egg/shared/MeteorPatterns")
local rules = require("../../src/games/grow-brainrot-egg/shared/GiantEggRules")
local journey = require("../../src/games/grow-brainrot-egg/shared/Journey")
local sort = require("../../src/games/grow-brainrot-egg/shared/PetSort")

assert(patterns.window(104, 100, false) == "normal")
assert(patterns.window(105, 100, false) == "precision")
assert(patterns.window(107, 100, false) == "normal")
assert(patterns.window(105, 100, true) == "covered")
assert(patterns.window(108, 100, true) == "open")
assert(patterns.bossPhase(67, 100) == 1 and patterns.bossPhase(66, 100) == 2)
assert(patterns.bossPhase(33, 100) == 3)
local cycle, warning, outer = patterns.pulse(103, 100, 1)
assert(cycle == 0 and warning and not outer)
local _, nextWarning, nextOuter = patterns.pulse(111, 100, 1)
assert(nextWarning and nextOuter)

local reserve = rules.reserve({ giantEggEnergy = 30, giantEggMutation = "gold" })
assert(reserve.gold == 30 and rules.total(reserve) == 30)
assert(rules.add(reserve, "normal", 2) == 20)
assert(rules.hatch(reserve, 1) == "gold" and rules.total(reserve) == 10)
assert(rules.dominant(reserve) == "gold" and rules.hatch(reserve, 2) == nil)
assert(rules.add(reserve, "unknown", 10) == 0)
local original = { normal = 40 }
local copy = rules.reserve({ giantEggReserve = original })
assert(rules.hatch(copy, 1) == "normal" and original.normal == 40)

local p: any = { rebirths = 2, challengeDone = false, journeyAlt = 0 }
for _ = 1, 6 do
    journey.record(p, "crystal")
end
assert(p.challengeDone)
local pets = {
    { creatureId = "a", mutationId = "normal", baseCps = 3 },
    { creatureId = "a", mutationId = "normal", baseCps = 3 },
    { creatureId = "a", mutationId = "gold", baseCps = 6 },
}
local stacks = sort.stacks(pets)
assert(#stacks == 2 and stacks[1].count == 1 and stacks[2].count == 2)
assert(sort.signature(pets) ~= sort.signature({ pets[1], pets[3] }))
