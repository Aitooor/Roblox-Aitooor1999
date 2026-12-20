--!strict
-- Run headless: luau tests/capabilities/StalkerAndStealth.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local ChaseMath = require("../../src/framework/capabilities/StalkerAI/shared/ChaseMath")
local StealthMath = require("../../src/framework/capabilities/HidingSpots/shared/StealthMath")

local dist = ChaseMath.distanceToSegment({ X = 5, Y = 0, Z = 3 }, { X = 0, Y = 0, Z = 0 }, { X = 10, Y = 0, Z = 0 })
Assert.equal(math.abs(dist - 3) < 0.0001, true, "perpendicular distance to segment")
Assert.equal(ChaseMath.catchRadius(2, false, 7.5), 2.16 + 1.51 * 2, "open catch radius")
Assert.equal(ChaseMath.catchRadius(2, true, 7.5), 7.5, "furniture reach override")
Assert.equal(ChaseMath.shouldClearLure(10, 12, 2.0, 3.6), true, "clears lure on arrival")
Assert.equal(ChaseMath.shouldClearLure(15, 12, 20, 3.6), true, "clears lure on timeout")
Assert.equal(ChaseMath.shouldClearLure(10, 12, 20, 3.6), false, "keeps active lure")

Assert.equal(StealthMath.isShielded(10, 15), true, "shield active")
Assert.equal(StealthMath.isShielded(15, 15), false, "shield expired")
Assert.equal(StealthMath.extendShield(10, 12, 15), 27, "extends active shield")
Assert.equal(StealthMath.extendShield(20, 12, 15), 35, "starts from now if expired")
Assert.equal(StealthMath.detectionRange(true, 8, 27), 8, "hidden uses scent range")
Assert.equal(StealthMath.detectionRange(false, 8, 27), 27, "exposed uses default range")
Assert.equal(StealthMath.canTriggerSafeSpot(10, 9, 2.5, 3.6), true, "safe spot triggerable")

print("StalkerAndStealth OK")
