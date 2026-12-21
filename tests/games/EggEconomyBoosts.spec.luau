--!strict
-- Unit tests for combined FriendBoost, EnchantRules, and CollectionRewards stacking.

local CollectionRewards = require("../../src/games/grow-brainrot-egg/shared/CollectionRewards")
local EnchantRules = require("../../src/games/grow-brainrot-egg/shared/EnchantRules")
local FriendBoost = require("../../src/games/grow-brainrot-egg/shared/FriendBoost")

local function approxEqual(a: number, b: number): boolean
    return math.abs(a - b) < 1e-9
end

local function luckStack(claimed: { [string]: boolean }?, enchant: string?, friends: number): number
    return CollectionRewards.luckMultiplier(claimed)
        * EnchantRules.luckMult(enchant)
        * FriendBoost.luckMultiplier(friends)
end

local function coinStack(enchant: string?, friends: number): number
    return EnchantRules.coinMult(enchant) * FriendBoost.coinMultiplier(friends)
end

assert(approxEqual(luckStack(nil, nil, 0), 1.0), "Baseline luck stack should be 1.0x")
assert(approxEqual(coinStack(nil, 0), 1.0), "Baseline coin stack should be 1.0x")

local partialMilestones = { ["5"] = true, ["10"] = true }
assert(approxEqual(CollectionRewards.luckMultiplier(partialMilestones), 1.35), "5+10 milestones = 1.35x")
assert(approxEqual(luckStack(partialMilestones, "lucky", 2), 1.35 * 1.30 * 1.10), "Partial luck stack mismatch")

local allMilestones = { ["5"] = true, ["10"] = true, ["15"] = true, ["20"] = true }
assert(approxEqual(CollectionRewards.luckMultiplier(allMilestones), 2.85), "All milestones = 2.85x")
assert(approxEqual(luckStack(allMilestones, "cosmic", 5), 2.85 * 1.25 * 1.25), "Max luck stack mismatch")
assert(
    approxEqual(luckStack(allMilestones, "cosmic", 9), luckStack(allMilestones, "cosmic", 5)),
    "Friend luck bonus must cap at MAX_FRIENDS"
)

assert(approxEqual(coinStack("fortune", 4), 1.35 * 1.40), "Fortune + 4 friends coin stack mismatch")
assert(approxEqual(coinStack("fortune", 10), 1.35 * 1.50), "Fortune + capped friends coin stack mismatch")
assert(approxEqual(coinStack("unknown", 3), 1.30), "Unknown enchant falls back to 1.0x coin mult")
assert(approxEqual(coinStack(nil, -2), 1.0), "Negative friend count clamps to 0")

print("EggEconomyBoosts OK")
