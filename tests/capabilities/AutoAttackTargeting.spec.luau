--!strict
-- Run headless: luau tests/capabilities/AutoAttackTargeting.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Targeting = require("../../src/framework/capabilities/AutoAttack/shared/Targeting")

local defaults = Targeting.resolve(nil)
Assert.equal(defaults.BaseDamage, 20, "default base damage")
Assert.isTrue(defaults.StandStillRequired, "stand still defaults to true")

local origin = { X = 0, Y = 0, Z = 0 }
local targets = {
    { id = 1, X = 40, Y = 0, Z = 0 },
    { id = 2, X = 12, Y = 0, Z = 5 },
    { id = 3, X = 100, Y = 0, Z = 0 },
}

local nearest = Targeting.pickNearest(origin, targets, 60)
Assert.isTrue(nearest ~= nil, "finds a target within range")
if nearest then
    Assert.equal(nearest.id, 2, "picks the closest enemy")
end

local outOfRange = Targeting.pickNearest(origin, targets, 5)
Assert.isTrue(outOfRange == nil, "ignores targets outside range")

local single = Targeting.spreadAngles(1, 0.4)
Assert.equal(#single, 1, "single shot returns 1 angle")
Assert.equal(single[1], 0, "single shot is centered")

local triple = Targeting.spreadAngles(3, 0.4)
Assert.equal(#triple, 3, "triple shot returns 3 angles")
Assert.isTrue(triple[1] < 0 and triple[2] == 0 and triple[3] > 0, "triple shot fans symmetrically")

print("AutoAttack/Targeting tests passed")
