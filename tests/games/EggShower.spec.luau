--!strict
-- Unit tests for ShowerRules config, reward rolls, and spawn offsets.

local ShowerRules = require("../../src/games/grow-brainrot-egg/shared/ShowerRules")

assert(ShowerRules.DURATION == 60, "DURATION must be 60")
assert(ShowerRules.INTERVAL == 2.5, "INTERVAL must be 2.5")
assert(ShowerRules.MAX_ACTIVE == 12, "MAX_ACTIVE must be 12")
assert(ShowerRules.AUTO_EVERY == 600, "AUTO_EVERY must be 600")
assert(ShowerRules.MIN_RADIUS == 18, "MIN_RADIUS must be 18")
assert(ShowerRules.MAX_RADIUS == 42, "MAX_RADIUS must be 42")

local function seq(vals: { number }): () -> number
    local i = 0
    return function()
        i += 1
        return vals[i] or 0.5
    end
end

local coinsLow = ShowerRules.rollReward(seq({ 0.1, 0.0 }))
assert(coinsLow.kind == "coins" and coinsLow.amount == 120 and coinsLow.eggId == nil, "coins low")

local coinsHigh = ShowerRules.rollReward(seq({ 0.54, 0.9999 }))
assert(coinsHigh.kind == "coins" and coinsHigh.amount == 450 and coinsHigh.eggId == nil, "coins high")

local essLow = ShowerRules.rollReward(seq({ 0.6, 0.0 }))
assert(essLow.kind == "essence" and essLow.amount == 2 and essLow.eggId == nil, "essence low")

local essHigh = ShowerRules.rollReward(seq({ 0.84, 0.9999 }))
assert(essHigh.kind == "essence" and essHigh.amount == 5 and essHigh.eggId == nil, "essence high")

local meteorEgg = ShowerRules.rollReward(seq({ 0.9, 0.5 }))
assert(meteorEgg.kind == "egg" and meteorEgg.amount == 1 and meteorEgg.eggId == "meteor_egg", "meteor egg")

local neonEgg = ShowerRules.rollReward(seq({ 0.95, 0.1 }))
assert(neonEgg.kind == "egg" and neonEgg.amount == 1 and neonEgg.eggId == "neon_egg", "neon egg")

for step = 0, 9 do
    local t = step / 10
    local dx, dz = ShowerRules.spawnOffset(seq({ t, t }))
    local dist = math.sqrt(dx * dx + dz * dz)
    assert(dist >= ShowerRules.MIN_RADIUS - 0.001 and dist <= ShowerRules.MAX_RADIUS + 0.001, "offset radius")
end

print("EggShower OK")
