--!strict
-- Run headless: luau tests/capabilities/LootTableDrops.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Drops = require("../../src/framework/capabilities/LootTable/shared/Drops")

-- Default tiers and percentages.
local tiers = Drops.tiersOf(nil)
Assert.equal(#tiers, 4, "default tiers has 4 rarities")
Assert.equal(tiers[1].Rarity, "Common", "first tier is Common")
Assert.equal(tiers[4].Rarity, "Legendary", "last tier is Legendary")

local pcts = Drops.percentages(tiers)
local pctSum = 0
for _, entry in ipairs(pcts) do
    pctSum += entry.Percent
end
Assert.isTrue(math.abs(pctSum - 100) < 0.001, "tier percentages sum to 100%")

-- Deterministic weighted rolls.
Assert.equal(Drops.roll(tiers, 0.0).Rarity, "Common", "0.0 rolls Common")
Assert.equal(Drops.roll(tiers, 0.59).Rarity, "Common", "0.59 rolls Common")
Assert.equal(Drops.roll(tiers, 0.60).Rarity, "Rare", "0.60 rolls Rare")
Assert.equal(Drops.roll(tiers, 0.85).Rarity, "Epic", "0.85 rolls Epic")
Assert.equal(Drops.roll(tiers, 0.97).Rarity, "Legendary", "0.97 rolls Legendary")
Assert.equal(Drops.roll(tiers, 1.0).Rarity, "Legendary", "1.0 clamps and rolls Legendary")

-- Custom config tiers.
local custom = Drops.tiersOf({
    LootTable = {
        Tiers = {
            { Rarity = "Common", Weight = 50, Coins = 10 },
            { Rarity = "Mythic", Weight = 50, Coins = 500 },
        },
    },
})
Assert.equal(#custom, 2, "custom tiers respected")
Assert.equal(Drops.roll(custom, 0.2).Rarity, "Common", "custom first half rolls Common")
Assert.equal(Drops.roll(custom, 0.8).Rarity, "Mythic", "custom second half rolls Mythic")

-- Validation rejects invalid configs and empty tiers.
local function rejects(fn: () -> ()): boolean
    local ok = pcall(fn)
    return not ok
end

Assert.isTrue(
    rejects(function()
        Drops.roll({}, 0.5)
    end),
    "empty tiers rejected"
)
Assert.isTrue(
    rejects(function()
        Drops.tiersOf({ LootTable = { Tiers = {} } })
    end),
    "empty config tiers rejected"
)
Assert.isTrue(
    rejects(function()
        Drops.tiersOf({ LootTable = { Tiers = { { Rarity = "Bad", Weight = 0, Coins = 10 } } } })
    end),
    "non-positive weight rejected"
)

print("LootTable/Drops tests passed")
