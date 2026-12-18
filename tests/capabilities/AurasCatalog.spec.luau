--!strict
-- Run headless: luau tests/capabilities/AurasCatalog.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Catalog = require("../../src/framework/capabilities/Auras/shared/Catalog")

-- Default catalog & rarity tiers.
local catalog = Catalog.normalise(nil)
Assert.equal(catalog.RollCost, 25, "default roll cost is 25")
Assert.equal(#catalog.Auras, 6, "default catalog has 6 rarity tiers")

local expectedOdds = {
    spark = "1 in 2",
    azure_pulse = "1 in 10",
    violet_nova = "1 in 50",
    solar_flare = "1 in 250",
    crimson_eclipse = "1 in 1,000",
    void_singularity = "1 in 10,000",
}
for id, odds in pairs(expectedOdds) do
    local aura = Catalog.find(catalog, id)
    Assert.notNil(aura, `includes {id}`)
    Assert.equal((aura :: Catalog.Aura).Odds, odds, `{id} has display odds {odds}`)
    Assert.isTrue((aura :: Catalog.Aura).Coins > 1, `{id} has coin multiplier > 1`)
    Assert.isTrue((aura :: Catalog.Aura).Luck > 1, `{id} has luck multiplier > 1`)
    Assert.notNil((aura :: Catalog.Aura).Color.R, `{id} has RGB color`)
end
Assert.equal(Catalog.find(catalog, "nonexistent"), nil, "unknown id returns nil")

-- Deterministic weighted roll with and without luck multiplier.
-- Base weights: common=5000, rare=1000, epic=200, legendary=40, mythic=10, secret=1 (total=6251).
local firstRoll = Catalog.roll(catalog, 1, function()
    return 0.0
end)
Assert.equal(firstRoll.Id, "spark", "0.0 rolls common spark")

local lastRoll = Catalog.roll(catalog, 1, function()
    return 0.999999
end)
Assert.equal(lastRoll.Id, "void_singularity", "0.999999 rolls secret void_singularity")

-- At luck=1, draw=0.75 * 6251 = 4688.25 <= 5000 -> common.
-- At luck=5, non-common weights * 5 => total = 5000 + 1251*5 = 11255, draw=0.75 * 11255 = 8441.25 > 5000 -> non-common!
local atBaseLuck = Catalog.roll(catalog, 1, function()
    return 0.75
end)
Assert.equal(atBaseLuck.Rarity, "common", "0.75 at luck=1 rolls common")

local atHighLuck = Catalog.roll(catalog, 5, function()
    return 0.75
end)
Assert.isTrue(atHighLuck.Rarity ~= "common", "0.75 at luck=5 upgrades past common")

-- Multiplier aggregation.
local baseMult = Catalog.multipliers(catalog, nil)
Assert.equal(baseMult.Coins, 1, "unequipped Coins multiplier is 1")
Assert.equal(baseMult.Luck, 1, "unequipped Luck multiplier is 1")

local missingMult = Catalog.multipliers(catalog, "unknown_id")
Assert.equal(missingMult.Coins, 1, "unknown equipped id Coins multiplier is 1")
Assert.equal(missingMult.Luck, 1, "unknown equipped id Luck multiplier is 1")

local secretMult = Catalog.multipliers(catalog, "void_singularity")
Assert.equal(secretMult.Coins, 5.0, "void_singularity Coins multiplier is 5.0")
Assert.equal(secretMult.Luck, 3.0, "void_singularity Luck multiplier is 3.0")

-- Snapshot reflects owned & equipped flags.
local snap = Catalog.snapshot(catalog, { spark = true, solar_flare = true }, "solar_flare")
Assert.equal(#snap, 6, "snapshot includes all 6 auras")
Assert.equal(snap[1].Id, "spark", "first snapshot entry is spark")
Assert.equal(snap[1].Owned, true, "spark is owned")
Assert.equal(snap[1].Equipped, false, "spark is not equipped")
Assert.equal(snap[2].Owned, false, "azure_pulse is not owned")
Assert.equal(snap[4].Id, "solar_flare", "fourth snapshot entry is solar_flare")
Assert.equal(snap[4].Owned, true, "solar_flare is owned")
Assert.equal(snap[4].Equipped, true, "solar_flare is equipped")

-- Custom config overrides.
local custom = Catalog.normalise({
    Auras = {
        RollCost = 100,
        Catalog = {
            { Id = "custom_glow", Title = "Custom Glow", Rarity = "epic", Coins = 2.0, Luck = 1.5 },
        },
    },
})
Assert.equal(custom.RollCost, 100, "custom RollCost respected")
Assert.equal(#custom.Auras, 1, "custom catalog length is 1")
Assert.equal(custom.Auras[1].Odds, "1 in 50", "inherits epic tier display odds")
Assert.equal(custom.Auras[1].Coins, 2.0, "custom Coins multiplier respected")

print("Auras/Catalog tests passed")
