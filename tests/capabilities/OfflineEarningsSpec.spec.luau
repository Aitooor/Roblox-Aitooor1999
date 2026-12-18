--!strict
-- Run headless: luau tests/capabilities/OfflineEarningsSpec.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Payout = require("../../src/framework/capabilities/OfflineEarnings/shared/Payout")

local cfg = Payout.normalise({})
Assert.equal(cfg.RatePerMinute, 10, "default rate")
Assert.equal(cfg.MaxOfflineSeconds, 28800, "default cap")

local short = Payout.calculate({}, 1000, 1030)
Assert.isTrue(not short.Eligible, "below minimum is ineligible")
Assert.equal(short.Coins, 0, "below minimum pays nothing")

local ten = Payout.calculate({}, 0, 600)
Assert.isTrue(ten.Eligible, "ten minutes eligible")
Assert.equal(ten.Coins, 100, "10 min * 10/min")

local capped = Payout.calculate({}, 0, 999999)
Assert.equal(capped.ElapsedSeconds, 28800, "elapsed clamped to cap")
Assert.equal(capped.Coins, 4800, "8h * 10/min")

Assert.equal(Payout.calculate({}, 0, 600, 1.5).Coins, 150, "rate multiplier")
Assert.equal(Payout.calculate({}, 0, 600, nil, true).Coins, 200, "VIP doubles")
Assert.equal(Payout.calculate({}, 0, 600, 2, true).Coins, 400, "VIP stacks with rate")
Assert.equal(Payout.calculate({ VipMultiplier = 3 }, 0, 600, nil, true).Coins, 300, "custom VIP")
Assert.equal(Payout.calculate({}, 600, 0).ElapsedSeconds, 0, "negative elapsed clamps to 0")

Assert.equal(Payout.formatDuration(45), "45s", "seconds")
Assert.equal(Payout.formatDuration(600), "10m", "minutes")
Assert.equal(Payout.formatDuration(28800), "8h 0m", "hours")
Assert.equal(Payout.formatDuration(5400), "1h 30m", "hours and minutes")
