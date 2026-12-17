--!strict
-- Run headless: luau tests/capabilities/GachaOdds.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Odds = require("../../src/framework/capabilities/Gacha/shared/Odds")

-- Default odds & visible percentages.
local defaults = Odds.normalise(nil)
Assert.equal(defaults.Cost, 50, "default roll cost is 50 coins")
Assert.equal(defaults.PityThreshold, 10, "default pity threshold is 10")
Assert.equal(defaults.PityRarity, "Epic", "default pity rarity is Epic")

local pcts = Odds.percentages(defaults)
Assert.equal(#pcts, 4, "default table has 4 rarities")
local pctSum = 0
for _, entry in ipairs(pcts) do
    pctSum += entry.Percent
end
Assert.isTrue(math.abs(pctSum - 100) < 0.001, "visible percentages sum to 100%")
Assert.equal(pcts[1].Rarity, "Common", "first entry is Common")
Assert.equal(pcts[1].Percent, 60, "Common is 60%")
Assert.equal(pcts[4].Rarity, "Legendary", "last entry is Legendary")
Assert.equal(pcts[4].Percent, 3, "Legendary is 3%")

-- Coin cost validation.
local okPoor, reasonPoor = Odds.canRoll(49, defaults)
Assert.equal(okPoor, false, "cannot roll with 49 coins")
Assert.equal(reasonPoor, "not enough coins", "reports insufficient coins")

local okExact, reasonExact = Odds.canRoll(50, defaults)
Assert.isTrue(okExact, "can roll with exact 50 coins")
Assert.equal(reasonExact, nil, "valid roll has no refusal reason")

-- Deterministic weighted rarity rolls.
local r1, p1, isPity1 = Odds.rollRarity(defaults, 0, 0.0)
Assert.equal(r1, "Common", "0.0 rolls Common")
Assert.equal(p1, 1, "Common increments pity")
Assert.equal(isPity1, false, "not pity")

local r2, p2, isPity2 = Odds.rollRarity(defaults, 1, 0.65)
Assert.equal(r2, "Rare", "0.65 rolls Rare")
Assert.equal(p2, 2, "Rare increments pity")
Assert.equal(isPity2, false, "not pity")

local r3, p3, isPity3 = Odds.rollRarity(defaults, 5, 0.90)
Assert.equal(r3, "Epic", "0.90 rolls Epic")
Assert.equal(p3, 0, "natural Epic resets pity to 0")
Assert.equal(isPity3, false, "natural hit is not pity-triggered")

local r4, p4, isPity4 = Odds.rollRarity(defaults, 5, 0.99)
Assert.equal(r4, "Legendary", "0.99 rolls Legendary")
Assert.equal(p4, 0, "natural Legendary resets pity to 0")
Assert.equal(isPity4, false, "natural Legendary is not pity-triggered")

-- Guaranteed pity trigger on threshold.
local rPity, pPity, isPityTriggered = Odds.rollRarity(defaults, 9, 0.0)
Assert.equal(rPity, "Epic", "10th roll guarantees Epic pity even on 0.0")
Assert.equal(pPity, 0, "pity resets to 0 after guarantee")
Assert.isTrue(isPityTriggered, "isPity flag is true")

-- Item picking filters by rarity and falls back gracefully.
local pool = {
    { Id = "a", Rarity = "Common" },
    { Id = "b", Rarity = "Epic" },
    { Id = "c", Rarity = "Epic" },
}
local pickedEpic1 = Odds.pickItem(pool, "Epic", 0.0)
Assert.equal(pickedEpic1.Id, "b", "picks first Epic item at 0.0")
local pickedEpic2 = Odds.pickItem(pool, "Epic", 0.9)
Assert.equal(pickedEpic2.Id, "c", "picks second Epic item at 0.9")
local pickedFallback = Odds.pickItem(pool, "Legendary", 0.0)
Assert.notNil(pickedFallback, "falls back to pool if rarity has no items")

-- Custom config & Robux rejection.
local custom = Odds.normalise({
    Gacha = {
        Cost = 100,
        PityThreshold = 5,
        PityRarity = "Legendary",
        Weights = { Common = 50, Rare = 30, Epic = 15, Legendary = 5 },
    },
})
Assert.equal(custom.Cost, 100, "custom cost respected")
Assert.equal(custom.PityThreshold, 5, "custom pity threshold respected")
Assert.equal(custom.PityRarity, "Legendary", "custom pity rarity respected")

local function rejects(fn: () -> ()): boolean
    local ok = pcall(fn)
    return not ok
end

Assert.isTrue(
    rejects(function()
        Odds.normalise({ Gacha = { Robux = 25 } })
    end),
    "rejects Robux pricing"
)
Assert.isTrue(
    rejects(function()
        Odds.normalise({ Gacha = { PriceInRobux = 25 } })
    end),
    "rejects PriceInRobux pricing"
)
Assert.isTrue(
    rejects(function()
        Odds.normalise({ Gacha = { Cost = 0 } })
    end),
    "rejects zero cost"
)
Assert.isTrue(
    rejects(function()
        Odds.normalise({ Gacha = { PityThreshold = -1 } })
    end),
    "rejects non-positive pity threshold"
)
Assert.isTrue(
    rejects(function()
        Odds.normalise({ Gacha = { Weights = { Common = 0, Rare = 0, Epic = 0, Legendary = 0 } } })
    end),
    "rejects zero total weight"
)
Assert.isTrue(
    rejects(function()
        Odds.normalise({ Gacha = { Weights = { Mythic = 10 } } })
    end),
    "rejects unknown rarity weight"
)

print("Gacha/Odds tests passed")
