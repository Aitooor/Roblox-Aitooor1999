--!strict
-- Unit tests for ChestRules definitions, cooldowns, VIP gating, and rewards.

local ChestRules = require("../../src/games/grow-brainrot-egg/shared/ChestRules")

local list = ChestRules.list()
assert(#list == 2, "Expected 2 plaza chests")

local free = ChestRules.byId("free_chest")
assert(free ~= nil and free.cooldown == 3600 and not free.vipOnly, "Bad free chest flags")
assert(free.baseCoins == 500 and free.eggId == "meteor_egg" and free.spins == 1, "Bad free chest reward")

local vip = ChestRules.byId("vip_chest")
assert(vip ~= nil and vip.cooldown == 1800 and vip.vipOnly, "Bad vip chest flags")
assert(vip.baseCoins == 2500 and vip.eggId == "neon_egg" and vip.spins == 2, "Bad vip chest reward")
assert(ChestRules.byId("missing_chest") == nil, "Expected nil for unknown chest")

assert(ChestRules.timeLeft(nil, 1000, 3600) == 0, "Expected 0 when never claimed")
assert(ChestRules.timeLeft(1000, 2200, 3600) == 2400, "Expected 2400s remaining")
assert(ChestRules.timeLeft(1000, 4600, 3600) == 0, "Expected 0 once cooldown elapsed")

local basicProfile = { ownedPasses = {}, rebirths = 0 }
local okFree, leftFree, errFree = ChestRules.canClaim(basicProfile, "free_chest", 5000)
assert(okFree and leftFree == 0 and errFree == nil, "Expected free chest claimable with nil chestClaims")

local okNoVip, _, errNoVip = ChestRules.canClaim(basicProfile, "vip_chest", 5000)
assert(not okNoVip and errNoVip == "vip", "Expected non-VIP blocked from VIP chest")

local okUnknown, _, errUnknown = ChestRules.canClaim(basicProfile, "nope", 5000)
assert(not okUnknown and errUnknown == "unknown", "Expected unknown chest rejection")

local vipProfile = { ownedPasses = { vip = true }, chestClaims = { vip_chest = 5000 } }
local okCool, leftCool, errCool = ChestRules.canClaim(vipProfile, "vip_chest", 5600)
assert(not okCool and leftCool == 1200 and errCool == "cooldown", "Expected VIP cooldown rejection")

local okReady, leftReady, errReady = ChestRules.canClaim(vipProfile, "vip_chest", 6800)
assert(okReady and leftReady == 0 and errReady == nil, "Expected VIP chest ready after 1800s")

assert(ChestRules.coinReward(free, 0) == 500, "Expected base coins at 0 rebirths")
assert(ChestRules.coinReward(vip, 2) == 5000, "Expected 2x coins at 2 rebirths")

print("EggChests OK")
