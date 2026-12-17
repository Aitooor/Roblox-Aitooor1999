--!strict
-- Run headless: luau tests/capabilities/AbilitiesCooldown.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Cooldown = require("../../src/framework/capabilities/Abilities/shared/Cooldown")

Assert.equal(Cooldown.duration("Dash"), 3, "Dash cooldown is 3s")
Assert.equal(Cooldown.duration("Shockwave"), 8, "Shockwave cooldown is 8s")
Assert.equal(Cooldown.duration("Heal"), 12, "Heal cooldown is 12s")

local tracker = Cooldown.new()
Assert.isTrue(Cooldown.canCast(tracker, "Dash", 0), "Dash ready initially")
Assert.isTrue(Cooldown.canCast(tracker, "Shockwave", 0), "Shockwave ready initially")
Assert.isTrue(Cooldown.canCast(tracker, "Heal", 0), "Heal ready initially")

Assert.isTrue(Cooldown.recordCast(tracker, "Dash", 10), "Dash cast succeeds at t=10")
Assert.isTrue(not Cooldown.canCast(tracker, "Dash", 11), "Dash blocked at t=11")
Assert.equal(Cooldown.remaining(tracker, "Dash", 11), 2, "Dash remaining is 2s at t=11")
Assert.isTrue(Cooldown.canCast(tracker, "Dash", 13), "Dash ready again at t=13")
Assert.equal(Cooldown.remaining(tracker, "Dash", 15), 0, "Dash remaining clamped to 0")

Assert.isTrue(Cooldown.recordCast(tracker, "Shockwave", 20), "Shockwave cast succeeds")
Assert.isTrue(not Cooldown.canCast(tracker, "Shockwave", 27.9), "Shockwave still on cooldown at 7.9s")
Assert.isTrue(Cooldown.canCast(tracker, "Shockwave", 28), "Shockwave ready at 8s")

Assert.isTrue(Cooldown.recordCast(tracker, "Heal", 0), "Heal cast succeeds")
Assert.equal(Cooldown.remaining(tracker, "Heal", 5), 7, "Heal remaining is 7s at t=5")
Assert.isTrue(Cooldown.canCast(tracker, "Heal", 12), "Heal ready at 12s")

Assert.isTrue(not Cooldown.isValid("Fireball"), "unknown ability is invalid")
Assert.isTrue(not Cooldown.canCast(tracker, "Fireball" :: any, 0), "unknown ability cannot cast")

Cooldown.reset(tracker)
Assert.isTrue(Cooldown.canCast(tracker, "Dash", 0), "reset clears cooldowns")

print("Abilities/Cooldown tests passed")
