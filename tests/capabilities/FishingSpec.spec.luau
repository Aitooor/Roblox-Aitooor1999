--!strict
-- Run headless: luau tests/capabilities/FishingSpec.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Catch = require("../../src/framework/capabilities/Fishing/shared/Catch")

local config = Catch.normalise(nil)
Assert.equal(config.ShinyChance, 0.05, "default shiny chance")
Assert.equal(config.ShinyMultiplier, 2.5, "default shiny multiplier")

Assert.equal(Catch.evaluateTiming(0.5, 0.5, 0.2), "perfect", "centre is perfect")
Assert.equal(Catch.evaluateTiming(0.57, 0.5, 0.2), "good", "edge of zone is good")
Assert.equal(Catch.evaluateTiming(0.9, 0.5, 0.2), "miss", "outside zone is miss")
Assert.isTrue(Catch.rollCatch(config, "miss", 1, function()
    return 0
end) == nil, "miss yields no catch")

local function constant(value: number): () -> number
    return function()
        return value
    end
end

local plain = Catch.rollCatch(config, "good", 1, constant(0.9))
local shiny = Catch.rollCatch(
    { Fish = config.Fish, ShinyChance = 1, ShinyMultiplier = 2.5, ZoneWidth = 0.2, PerfectRatio = 0.25 },
    "good",
    1,
    constant(0.9)
)
assert(plain and shiny, "catches expected")
Assert.isTrue(not plain.Shiny, "0.9 roll is not shiny")
Assert.isTrue(shiny.Shiny, "chance 1 is shiny")
Assert.isTrue(math.abs(shiny.ValueCoins - plain.ValueCoins * 2.5) <= 2, "shiny pays 2.5x")

local function seqRng(...: number): () -> number
    local values = { ... }
    local index = 0
    return function()
        index += 1
        return values[index] or 0.99
    end
end
-- pick 0 = Sardine; second roll is the weight fraction
local light = Catch.rollCatch(config, "good", 1, seqRng(0, 0, 0.99))
local heavy = Catch.rollCatch(config, "good", 1, seqRng(0, 1, 0.99))
assert(light and heavy, "catches expected")
Assert.equal(light.Fish.Name, "Sardine", "same fish")
Assert.isTrue(light.WeightKg < heavy.WeightKg, "weight scales with roll")
Assert.isTrue(heavy.WeightKg <= heavy.Fish.MaxKg, "weight within range")
Assert.isTrue(heavy.ValueCoins > light.ValueCoins, "heavier fish worth more")
local function rareCount(luck: number): number
    local n, seed = 0, 12345
    local function rng(): number
        seed = (seed * 1103515245 + 12345) % 2147483648
        return seed / 2147483648
    end
    for _ = 1, 2000 do
        local result = Catch.rollCatch(config, "good", luck, rng)
        if result and result.Fish.Rarity ~= "common" then
            n += 1
        end
    end
    return n
end
Assert.isTrue(rareCount(3) > rareCount(1), "luck biases toward rarer fish")
print("FishingSpec ok")
