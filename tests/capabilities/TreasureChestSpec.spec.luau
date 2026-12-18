--!strict
-- Run headless: luau tests/capabilities/TreasureChestSpec.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Loot = require("../../src/framework/capabilities/TreasureChest/shared/Loot")

-- 1. normalise defaults and custom config
local defaults = Loot.normalise(nil)
Assert.isTrue(#defaults >= 3, "default chests populated")
Assert.equal(defaults[1].Id, "wooden", "first default chest is wooden")

local custom = Loot.normalise({
    TreasureChest = {
        PityThreshold = 4,
        Chests = {
            {
                Id = "ruby",
                Label = "Ruby Chest",
                Cost = 100,
                Cooldown = 20,
                Tiers = {
                    {
                        Rarity = "common",
                        Label = "Common",
                        Weight = 70,
                        Multiplier = 0.5,
                        Color = { 1, 2, 3 },
                        BeamHeight = 8,
                    },
                    {
                        Rarity = "epic",
                        Label = "Epic",
                        Weight = 20,
                        Multiplier = 3.0,
                        Color = { 4, 5, 6 },
                        BeamHeight = 20,
                    },
                    {
                        Rarity = "mythic",
                        Label = "Mythic",
                        Weight = 10,
                        Multiplier = 10.0,
                        Color = { 7, 8, 9 },
                        BeamHeight = 36,
                    },
                },
            },
        },
    },
})
Assert.equal(#custom, 1, "custom config produces 1 chest")
local chest = custom[1]
Assert.equal(chest.PityThreshold, 4, "inherits default PityThreshold")

-- 2. canOpen: cost & cooldown checks
local okReady, reasonReady, remReady = Loot.canOpen(chest, 100, 1000, nil)
Assert.isTrue(okReady, "can open with exact cost and no prior open")
Assert.equal(reasonReady, nil, "no reason when ready")
Assert.equal(remReady, 0, "0 remaining when ready")

local okPoor, reasonPoor = Loot.canOpen(chest, 99, 1000, nil)
Assert.isTrue(not okPoor, "cannot open with insufficient coins")
Assert.equal(reasonPoor, "insufficient_coins", "insufficient_coins reason")

local okCd, reasonCd, remCd = Loot.canOpen(chest, 500, 1005, 1000)
Assert.isTrue(not okCd, "cannot open during cooldown")
Assert.equal(reasonCd, "cooldown", "cooldown reason")
Assert.equal(remCd, 15, "15s remaining on 20s cooldown")

local okBoundary, _, remBoundary = Loot.canOpen(chest, 500, 1020, 1000)
Assert.isTrue(okBoundary, "can open at exact cooldown boundary")
Assert.equal(remBoundary, 0, "0 remaining at boundary")

-- 3. weighted rolls (deterministic rng)
local commonRoll = Loot.roll(chest, 0, function()
    return 0.1
end)
Assert.equal(commonRoll.Rarity, "common", "0.1 rolls common")
Assert.equal(commonRoll.RewardCoins, 50, "100 * 0.5 = 50 coins")
Assert.equal(commonRoll.PityReset, false, "common does not reset pity")
Assert.equal(commonRoll.NewPity, 1, "pity increments to 1")

local naturalEpic = Loot.roll(chest, 2, function()
    return 0.8
end)
Assert.equal(naturalEpic.Rarity, "epic", "0.8 rolls epic")
Assert.equal(naturalEpic.RewardCoins, 300, "100 * 3.0 = 300 coins")
Assert.equal(naturalEpic.PityReset, true, "epic resets pity")
Assert.equal(naturalEpic.NewPity, 0, "pity resets to 0")

-- 4. pity guarantee & reset (PityThreshold = 4, so pityCount = 3 triggers on 4th open)
local pityRoll = Loot.roll(chest, 3, function()
    return 0.0
end)
Assert.isTrue(pityRoll.Rarity == "epic" or pityRoll.Rarity == "mythic", "pity guarantees epic+ even when rng returns 0")
Assert.equal(pityRoll.PityReset, true, "pity trigger sets PityReset")
Assert.equal(pityRoll.NewPity, 0, "pity trigger resets NewPity to 0")

local pityMythic = Loot.roll(chest, 3, function()
    return 0.95
end)
Assert.equal(pityMythic.Rarity, "mythic", "high rng on pity pool can hit mythic")
Assert.equal(pityMythic.RewardCoins, 1000, "100 * 10.0 = 1000 coins")

-- 5. snapshot
local snaps = Loot.snapshot(defaults, 250, { wooden = 1000, golden = 995, mythic_vault = 900 }, 1000)
Assert.equal(#snaps, 3, "snapshot has 3 chests")
Assert.isTrue(snaps[1].CanOpen, "wooden affordable and 0 cooldown")
Assert.isTrue(not snaps[2].CanOpen, "golden on cooldown")
Assert.equal(snaps[2].Reason, "cooldown", "golden reason is cooldown")
Assert.equal(snaps[2].Remaining, 10, "golden 10s remaining")
Assert.isTrue(not snaps[3].CanOpen, "mythic_vault too expensive")
Assert.equal(snaps[3].Reason, "insufficient_coins", "mythic_vault reason is insufficient_coins")

print("TreasureChest/Loot tests passed")
