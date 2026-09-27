--!strict
-- Run headless: luau tests/capabilities/ShopOffers.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Offers = require("../../src/framework/capabilities/Shop/shared/Offers")

local catalog = Offers.normalise(nil)
Assert.notNil(catalog.Speed, "the default catalogue offers speed")
Assert.equal(catalog.Speed.Id, "Speed", "an offer keeps its id")
Assert.equal(catalog.Speed.MaxLevel, 5, "with a default maximum level")

local speed = catalog.Speed
Assert.equal(Offers.cost(speed, 0), speed.BaseCost, "the first level costs the base price")
Assert.isTrue(Offers.cost(speed, 1) > Offers.cost(speed, 0), "each level costs more")
Assert.equal(Offers.cost(speed, 1) % 1, 0, "a price is always a whole number")

local step = Offers.next(speed, 0)
Assert.equal(step.level, 1, "the next level is one up")
Assert.equal(step.cost, Offers.cost(speed, 0), "at the current level's price")
Assert.equal(Offers.next(speed, speed.MaxLevel), nil, "a maxed offer has no next level")

Assert.equal(Offers.effect(speed, 0), 0, "level zero has no effect")
Assert.equal(Offers.effect(speed, 2), speed.PerLevel * 2, "the effect scales with the level")
Assert.equal(Offers.levelKey(speed), "upgrade_Speed", "the level counter has a stable key")

-- A game can define its own offers, and a broken one is refused.
local custom = Offers.normalise({
    Shop = {
        Offers = {
            { Id = "Magnet", Effect = "Magnet", PerLevel = 4, BaseCost = 100, Growth = 1.5, MaxLevel = 3 },
        },
    },
})
Assert.equal(custom.Magnet.BaseCost, 100, "a configured offer wins")
Assert.equal(Offers.cost(custom.Magnet, 2), 225, "the growth applies per level")

local function rejects(value: any): boolean
    local ok = pcall(function()
        Offers.normalise(value)
    end)
    return not ok
end

Assert.isTrue(rejects({ Shop = { Offers = { { Id = "Bad", BaseCost = -1 } } } }), "a negative price is refused")
Assert.isTrue(rejects({ Shop = { Offers = { { Id = "Bad", MaxLevel = 0 } } } }), "a zero max level is refused")
Assert.isTrue(rejects({ Shop = { Offers = { { Id = "coins" } } } }), "an offer may not take the balance's name")
Assert.isTrue(rejects({ Shop = { Offers = { { Id = "A" }, { Id = "A" } } } }), "two offers cannot share an id")

print("Shop/Offers tests passed")
