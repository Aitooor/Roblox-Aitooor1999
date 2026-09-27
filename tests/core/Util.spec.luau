--!strict
-- Run headless: luau tests/core/Util.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Util = require("../../src/framework/core/Util")

Assert.equal(Util.formatNumber(0), "0", "formatNumber zero")
Assert.equal(Util.formatNumber(7), "7", "formatNumber single digit")
Assert.equal(Util.formatNumber(999), "999", "formatNumber under a thousand")
Assert.equal(Util.formatNumber(1000), "1,000", "formatNumber exactly a thousand")
Assert.equal(Util.formatNumber(1240), "1,240", "formatNumber thousands")
Assert.equal(Util.formatNumber(1234567), "1,234,567", "formatNumber millions")

Assert.equal(Util.clamp(5, 1, 10), 5, "clamp inside")
Assert.equal(Util.clamp(-1, 1, 10), 1, "clamp below")
Assert.equal(Util.clamp(99, 1, 10), 10, "clamp above")

Assert.equal(Util.lerp(0, 10, 0.5), 5, "lerp mid")
Assert.equal(Util.lerp(0, 10, -1), 0, "lerp clamps alpha below")
Assert.equal(Util.lerp(0, 10, 2), 10, "lerp clamps alpha above")

-- Util.rng is deterministic: the same seed replays the same sequence.
local first = Util.rng(1234)
local second = Util.rng(1234)
local third = Util.rng(99)

local firstRun: { number } = {}
for index = 1, 5 do
    firstRun[index] = first()
end
for index = 1, 5 do
    Assert.equal(second(), firstRun[index], `seed 1234 replays value {index}`)
end
Assert.isTrue(third() ~= firstRun[1], "a different seed gives a different sequence")

local ranged = Util.rng(7)
for index = 1, 200 do
    local value = ranged()
    Assert.isTrue(value >= 0 and value < 1, `rng value {index} is in [0, 1)`)
end

local zero = Util.rng(0)
local zeroFirst = zero()
Assert.isTrue(zeroFirst >= 0 and zeroFirst < 1, "seed 0 still produces values")
Assert.isTrue(zero() ~= zeroFirst, "seed 0 does not get stuck")

-- Util.hash derives a per-chunk seed: stable, positive and coordinate-sensitive.
Assert.equal(Util.hash(20260927, 3, -7), Util.hash(20260927, 3, -7), "the same inputs hash the same")
Assert.isTrue(Util.hash(20260927, 3, -7) ~= Util.hash(20260927, -7, 3), "the coordinates are not symmetric")
Assert.isTrue(Util.hash(20260927, 4, -7) ~= Util.hash(20260927, 3, -7), "a neighbour hashes differently")
Assert.isTrue(Util.hash(20260927, 1000000, -1000000) > 0, "far coordinates still hash positive")
Assert.isTrue(Util.hash(1, 0, 0) ~= Util.hash(2, 0, 0), "the world seed matters")

local left = Util.rng(Util.hash(20260927, 0, 0))()
local right = Util.rng(Util.hash(20260927, 1, 0))()
Assert.isTrue(left ~= right, "neighbouring chunks do not start from the same value")

print("core/Util tests passed")
