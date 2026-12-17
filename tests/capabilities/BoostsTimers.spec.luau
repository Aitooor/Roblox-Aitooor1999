--!strict
-- Run headless: luau tests/capabilities/BoostsTimers.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Timers = require("../../src/framework/capabilities/Boosts/shared/Timers")

local catalog = Timers.catalog(nil)
Assert.isTrue(#catalog >= 4, "default catalog has at least 4 boosts")
local coinsBoost = Timers.find(catalog, "double_coins")
Assert.notNil(coinsBoost, "includes double_coins")
local speedBoost = Timers.find(catalog, "speed_surge")
Assert.notNil(speedBoost, "includes speed_surge")

local active: { [string]: Timers.ActiveBoost } = {}
Assert.equal(Timers.multiplier(active, "Coins", 100), 1, "base multiplier is 1")

-- Activate a boost at t=100 for 60s.
local a1 = Timers.activate(active, coinsBoost :: Timers.Boost, 100)
Assert.equal(Timers.multiplier(active, "Coins", 100), 1, "activate does not mutate input")
Assert.equal(Timers.multiplier(a1, "Coins", 120), 2, "Coins multiplier is 2 while active")
Assert.equal(Timers.multiplier(a1, "Speed", 120), 1, "unrelated stat stays at 1")
Assert.equal(Timers.multiplier(a1, "Coins", 160), 1, "expired boost returns 1 at boundary")

-- Extending an active boost adds duration to existing expiry.
local a2 = Timers.activate(a1, coinsBoost :: Timers.Boost, 130)
Assert.equal(a2.double_coins.ExpiresAt, 220, "extending active boost stacks duration")

-- Prune removes expired entries without mutating input.
local a3 = Timers.activate(a2, speedBoost :: Timers.Boost, 130)
local pruned = Timers.prune(a3, 180)
Assert.equal(pruned.speed_surge, nil, "prune drops expired speed_surge")
Assert.notNil(pruned.double_coins, "prune keeps active double_coins")

-- Snapshot reports remaining seconds.
local snap = Timers.snapshot(catalog, a3, 150)
Assert.equal(snap[1].Remaining, 70, "snapshot reports remaining seconds")

print("Boosts/Timers tests passed")
