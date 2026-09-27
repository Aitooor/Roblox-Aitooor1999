--!strict
-- Run headless: luau tests/capabilities/ShopCheckout.spec.luau
-- The purchase decision is pure, so "can this player buy this?" is the thing under
-- test instead of the wiring.

local Assert = require("../../src/test/testkit/Assert")
local Checkout = require("../../src/framework/capabilities/Shop/shared/Checkout")
local Offers = require("../../src/framework/capabilities/Shop/shared/Offers")

local offer = {
    Id = "Speed",
    Name = "Speed",
    Effect = "Speed",
    PerLevel = 2,
    BaseCost = 100,
    Growth = 2,
    MaxLevel = 3,
}

local affordable = Checkout.decide(offer, 0, 500, Offers.next)
Assert.isTrue(affordable.ok, "a player with enough coins can buy")
Assert.equal(affordable.cost, 100, "and pays the current price")
Assert.equal(affordable.nextLevel, 1, "and moves up one level")

local exact = Checkout.decide(offer, 0, 100, Offers.next)
Assert.isTrue(exact.ok, "exactly enough is enough")

local poor = Checkout.decide(offer, 0, 99, Offers.next)
Assert.isTrue(not poor.ok, "not enough coins is refused")
Assert.equal(poor.reason, "not enough coins", "with a reason the game can show")
Assert.equal(poor.cost, 0, "and nothing is charged")

local maxed = Checkout.decide(offer, offer.MaxLevel, 1000000, Offers.next)
Assert.isTrue(not maxed.ok, "a maxed offer cannot be bought again")
Assert.equal(maxed.reason, "already at the maximum level", "with its own reason")
Assert.equal(maxed.cost, 0, "and nothing is charged")

local lastLevel = Checkout.decide(offer, 2, 1000000, Offers.next)
Assert.isTrue(lastLevel.ok, "the last level is still buyable")
Assert.equal(lastLevel.nextLevel, 3, "up to the maximum")

local function rejects(level: any, balance: any): boolean
    local ok = pcall(function()
        Checkout.decide(offer, level, balance, Offers.next)
    end)
    return not ok
end

Assert.isTrue(rejects(-1, 100), "a negative level is refused")
Assert.isTrue(rejects(0, 1.5), "a fractional balance is refused")
Assert.isTrue(rejects(0, -1), "a negative balance is refused")

print("Shop/Checkout tests passed")
