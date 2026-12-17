--!strict
-- Run headless: luau tests/capabilities/PlaytimeRewardsGifts.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Gifts = require("../../src/framework/capabilities/PlaytimeRewards/shared/Gifts")

-- Default milestones cover 60s, 180s, 300s, 600s, 900s in order with positive coin rewards.
local defaults = Gifts.normalise(nil)
Assert.equal(#defaults, 5, "default gift table has 5 milestones")
local expectedSeconds = { 60, 180, 300, 600, 900 }
for i, sec in ipairs(expectedSeconds) do
    Assert.equal(defaults[i].Seconds, sec, `milestone #{i} is at {sec}s`)
    Assert.isTrue(defaults[i].Coins > 0, `milestone #{i} grants positive coins`)
end

-- isUnlocked checks elapsed >= gift.Seconds.
Assert.isTrue(not Gifts.isUnlocked(0, defaults[1]), "0s does not unlock 60s gift")
Assert.isTrue(not Gifts.isUnlocked(59, defaults[1]), "59s does not unlock 60s gift")
Assert.isTrue(Gifts.isUnlocked(60, defaults[1]), "60s unlocks 60s gift")
Assert.isTrue(Gifts.isUnlocked(120, defaults[1]), "120s unlocks 60s gift")

-- snapshot computes Unlocked, Claimed, Claimable, and RemainingSeconds accurately.
local snap = Gifts.snapshot(defaults, 200, { gift_60 = true })
Assert.equal(#snap, 5, "snapshot returns all 5 gifts")

Assert.isTrue(snap[1].Unlocked, "60s gift is unlocked at 200s")
Assert.isTrue(snap[1].Claimed, "60s gift is marked claimed")
Assert.isTrue(not snap[1].Claimable, "claimed gift is not claimable")
Assert.equal(snap[1].RemainingSeconds, 0, "unlocked gift has 0 remaining seconds")

Assert.isTrue(snap[2].Unlocked, "180s gift is unlocked at 200s")
Assert.isTrue(not snap[2].Claimed, "180s gift is not claimed")
Assert.isTrue(snap[2].Claimable, "unclaimed unlocked gift is claimable")
Assert.equal(snap[2].RemainingSeconds, 0, "180s gift has 0 remaining seconds")

Assert.isTrue(not snap[3].Unlocked, "300s gift is locked at 200s")
Assert.isTrue(not snap[3].Claimable, "locked gift is not claimable")
Assert.equal(snap[3].RemainingSeconds, 100, "300s gift has 100s remaining at 200s")

-- find locates by Id and returns nil for unknown.
local found = Gifts.find(defaults, "gift_300")
Assert.isTrue(found ~= nil and found.Seconds == 300, "find returns matching gift")
Assert.isTrue(Gifts.find(defaults, "missing") == nil, "find returns nil for unknown id")

-- Validation rejects invalid inputs.
local function rejects(fn: () -> ()): boolean
    local ok = pcall(fn)
    return not ok
end

Assert.isTrue(
    rejects(function()
        Gifts.isUnlocked(-1, defaults[1])
    end),
    "negative elapsed is rejected"
)
Assert.isTrue(
    rejects(function()
        Gifts.normalise({})
    end),
    "empty gift list is rejected"
)
Assert.isTrue(
    rejects(function()
        Gifts.normalise({
            { Id = "dup", Title = "A", Seconds = 60, Coins = 10 },
            { Id = "dup", Title = "B", Seconds = 120, Coins = 20 },
        })
    end),
    "duplicate gift Ids are rejected"
)

print("PlaytimeRewards/Gifts tests passed")
