--!strict
-- Run headless: luau tests/capabilities/FlashSaleSpec.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Deals = require("../../src/framework/capabilities/FlashSale/shared/Deals")

-- 1. Default deals & normalisation
local defaults = Deals.normalise(nil)
Assert.equal(#defaults, 3, "default catalog defines three rotating flash deals")

local customCfg = {
    FlashSale = {
        Deals = {
            {
                Id = "starter_pack",
                Title = "Starter Pack",
                OriginalCost = 200,
                SaleCost = 100,
                RewardCoins = 300,
                Stock = 5,
                DurationSeconds = 60,
                IntervalSeconds = 90,
                Badge = "50% OFF",
            },
            {
                Id = "vip_drop",
                Title = "VIP Drop",
                OriginalCost = 400,
                SaleCost = 200,
                DiscountPercent = 50,
                RewardCoins = 650,
                Stock = 3,
                DurationSeconds = 60,
                Badge = "VIP",
            },
            {
                Id = "invalid_zero_stock",
                SaleCost = 50,
                Stock = 0,
                DurationSeconds = 30,
            },
        },
    },
}

local normalised = Deals.normalise(customCfg)
Assert.equal(#normalised, 2, "normalise filters out invalid zero-stock deal")
Assert.equal(normalised[1].DiscountPercent, 50, "normalise computes DiscountPercent from OriginalCost and SaleCost")
Assert.equal(normalised[2].IntervalSeconds, 60, "normalise defaults IntervalSeconds to DurationSeconds")

-- 2. Rotation schedule & cooldown gap
local w0 = Deals.activeDeal(customCfg, 0)
Assert.isTrue(w0 ~= nil, "t=0 resolves starter_pack")
if w0 then
    Assert.equal(w0.Deal.Id, "starter_pack", "first slot is starter_pack")
    Assert.equal(w0.WindowIndex, 1, "first window index is 1")
    Assert.equal(Deals.remainingSeconds(w0, 0), 60, "60s remaining at t=0")
    Assert.equal(Deals.remainingSeconds(w0, 45), 15, "15s remaining at t=45")
    Assert.equal(Deals.remainingSeconds(w0, 99), 0, "remainingSeconds clamps to 0")
end

-- Cooldown gap between t=60 and t=90 (DurationSeconds=60, IntervalSeconds=90)
local gap = Deals.activeDeal(customCfg, 75)
Assert.isTrue(gap == nil, "t=75 is inside cooldown gap between deals")
Assert.equal(Deals.remainingSeconds(nil, 75), 0, "nil window has 0 remainingSeconds")

-- Second deal starts at t=90
local w1 = Deals.activeDeal(customCfg, 100)
Assert.isTrue(w1 ~= nil, "t=100 resolves vip_drop")
if w1 then
    Assert.equal(w1.Deal.Id, "vip_drop", "second slot is vip_drop")
    Assert.equal(w1.WindowIndex, 2, "second window index is 2")
    Assert.equal(Deals.remainingSeconds(w1, 100), 50, "50s remaining at t=100")
end

-- Full cycle is 90 + 60 = 150s; t=150 wraps back to starter_pack with WindowIndex=3
local wrapped = Deals.activeDeal(customCfg, 150)
Assert.isTrue(wrapped ~= nil, "t=150 wraps back to first deal")
if wrapped then
    Assert.equal(wrapped.Deal.Id, "starter_pack", "wrapped slot is starter_pack")
    Assert.equal(wrapped.WindowIndex, 3, "wrapped window index increments")
end

-- Empty catalog returns nil cleanly
Assert.isTrue(Deals.activeDeal({}, 10) == nil, "empty catalog returns nil activeDeal")

-- 3. Stock depletion, duplicate-buy guard, coin check
local deal = normalised[1]
local okBuy, errBuy = Deals.canBuy(deal, 5, 100, false)
Assert.isTrue(okBuy, "canBuy succeeds with stock, coins, and not bought")
Assert.isTrue(errBuy == nil, "canBuy returns nil error on success")

local okNoDeal, errNoDeal = Deals.canBuy(nil, 5, 100, false)
Assert.isTrue(not okNoDeal, "canBuy rejects nil deal")
Assert.equal(errNoDeal, "no active deal", "nil deal reason")

local okDup, errDup = Deals.canBuy(deal, 5, 500, true)
Assert.isTrue(not okDup, "canBuy rejects duplicate purchase")
Assert.equal(errDup, "already purchased", "duplicate purchase reason")

local okEmpty, errEmpty = Deals.canBuy(deal, 0, 500, false)
Assert.isTrue(not okEmpty, "canBuy rejects depleted stock")
Assert.equal(errEmpty, "sold out", "sold out reason")

local okPoor, errPoor = Deals.canBuy(deal, 5, 99, false)
Assert.isTrue(not okPoor, "canBuy rejects insufficient coins")
Assert.equal(errPoor, "not enough coins", "insufficient coins reason")

-- 4. Snapshot builder
local snapOk = Deals.snapshot(customCfg, 10, 4, { starter_pack = false }, 250)
Assert.isTrue(snapOk.Active, "snapshot is active at t=10")
Assert.equal(snapOk.RemainingSeconds, 50, "snapshot reports 50s remaining")
Assert.equal(snapOk.RemainingStock, 4, "snapshot reports remaining stock")
Assert.isTrue(snapOk.CanBuy, "snapshot marks CanBuy true")

local snapBought = Deals.snapshot(customCfg, 10, 4, { starter_pack = true }, 250)
Assert.isTrue(not snapBought.CanBuy, "snapshot blocks repeat buy when boughtMap marks deal")
Assert.isTrue(snapBought.AlreadyBought, "snapshot sets AlreadyBought true")
Assert.equal(snapBought.Reason, "already purchased", "snapshot reason is already purchased")

local snapGap = Deals.snapshot(customCfg, 75, 4, {}, 250)
Assert.isTrue(not snapGap.Active, "snapshot during cooldown gap is inactive")
Assert.isTrue(not snapGap.CanBuy, "inactive snapshot cannot be bought")

print("FlashSale/Deals tests passed")
