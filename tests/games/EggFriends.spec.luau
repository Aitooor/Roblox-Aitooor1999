--!strict
-- Unit tests for FriendBoost multiplier and label calculations.

local FriendBoost = require("../../src/games/grow-brainrot-egg/shared/FriendBoost")

local function approxEqual(a: number, b: number): boolean
    return math.abs(a - b) < 1e-9
end

assert(FriendBoost.MAX_FRIENDS == 5, "Expected MAX_FRIENDS to be 5")

assert(approxEqual(FriendBoost.coinMultiplier(0), 1.0), "Expected 1.0x coins at 0 friends")
assert(approxEqual(FriendBoost.coinMultiplier(-3), 1.0), "Expected negative count clamped to 0 for coins")
assert(approxEqual(FriendBoost.coinMultiplier(2), 1.2), "Expected 1.2x coins at 2 friends")
assert(approxEqual(FriendBoost.coinMultiplier(2.9), 1.2), "Expected floored count for coins")
assert(approxEqual(FriendBoost.coinMultiplier(5), 1.5), "Expected 1.5x coins at 5 friends")
assert(approxEqual(FriendBoost.coinMultiplier(9), 1.5), "Expected coin multiplier capped at 5 friends")

assert(approxEqual(FriendBoost.luckMultiplier(0), 1.0), "Expected 1.0x luck at 0 friends")
assert(approxEqual(FriendBoost.luckMultiplier(-1), 1.0), "Expected negative count clamped to 0 for luck")
assert(approxEqual(FriendBoost.luckMultiplier(3), 1.15), "Expected 1.15x luck at 3 friends")
assert(approxEqual(FriendBoost.luckMultiplier(3.8), 1.15), "Expected floored count for luck")
assert(approxEqual(FriendBoost.luckMultiplier(5), 1.25), "Expected 1.25x luck at 5 friends")
assert(approxEqual(FriendBoost.luckMultiplier(12), 1.25), "Expected luck multiplier capped at 5 friends")

assert(FriendBoost.label(0) == "", "Expected empty label at 0 friends")
assert(FriendBoost.label(-2) == "", "Expected empty label for negative count")
assert(FriendBoost.label(1) == "+10% Coins", "Expected +10% Coins at 1 friend")
assert(FriendBoost.label(2) == "+20% Coins", "Expected +20% Coins at 2 friends")
assert(FriendBoost.label(2.7) == "+20% Coins", "Expected floored label at 2.7 friends")
assert(FriendBoost.label(5) == "+50% Coins", "Expected +50% Coins at 5 friends")
assert(FriendBoost.label(99) == "+50% Coins", "Expected capped label above MAX_FRIENDS")

print("EggFriends OK")
