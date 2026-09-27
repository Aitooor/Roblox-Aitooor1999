--!strict
-- Run headless: luau tests/capabilities/DailyStreak.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Streak = require("../../src/framework/capabilities/DailyRewards/shared/Streak")

local OPTIONS = { Cycle = { 10, 20, 30, 50, 75, 100, 200 } }

-- The first ever claim starts the streak.
local fresh = Streak.evaluate({ Streak = 0 }, 100, OPTIONS)
Assert.isTrue(fresh.Claimable, "a new player can claim")
Assert.equal(fresh.Streak, 1, "and starts at day one")
Assert.equal(fresh.Index, 1, "on the first reward")
Assert.equal(fresh.Coins, 10, "worth the first cycle entry")

-- A second claim on the same day is refused and pays nothing.
local same = Streak.evaluate({ Day = 100, Streak = 1 }, 100, OPTIONS)
Assert.isTrue(not same.Claimable, "the same day cannot be claimed twice")
Assert.equal(same.Reason, "already claimed today", "with a reason the game can show")
Assert.equal(same.Coins, 0, "and nothing is paid")
Assert.equal(same.Streak, 1, "and the streak is untouched")

-- The next day continues it, and the reward grows.
local continued = Streak.evaluate({ Day = 100, Streak = 1 }, 101, OPTIONS)
Assert.isTrue(continued.Claimable, "the next day can claim")
Assert.equal(continued.Streak, 2, "the streak continues")
Assert.equal(continued.Index, 2, "on the second reward")
Assert.equal(continued.Coins, 20, "worth the second cycle entry")

-- A missed day breaks it: a streak that survives a gap is a lie.
local gap = Streak.evaluate({ Day = 100, Streak = 5 }, 103, OPTIONS)
Assert.isTrue(gap.Claimable, "a missed day still lets you claim")
Assert.equal(gap.Streak, 1, "but the streak restarts")
Assert.equal(gap.Index, 1, "at the first reward")

-- A streak past the cycle wraps instead of running off the table.
local wrapped = Streak.evaluate({ Day = 106, Streak = 7 }, 107, OPTIONS)
Assert.equal(wrapped.Index, 1, "day eight is the first reward again")
Assert.equal(wrapped.Streak, 8, "and the streak keeps counting")
local long = Streak.evaluate({ Day = 120, Streak = 21 }, 121, OPTIONS)
Assert.equal(long.Index, 1, "so does day twenty-two")

-- The cycle and the day are validated.
local function rejects(day: any, options: any): boolean
    local ok = pcall(function()
        Streak.evaluate({ Streak = 0 }, day, options)
    end)
    return not ok
end

Assert.isTrue(rejects(0, OPTIONS), "day zero is refused")
Assert.isTrue(rejects(1.5, OPTIONS), "a fractional day is refused")
Assert.isTrue(rejects(100, { Cycle = {} }), "an empty cycle is refused")
Assert.isTrue(rejects(100, { Cycle = { 10, -1 } }), "a negative reward is refused")

print("DailyRewards/Streak tests passed")
