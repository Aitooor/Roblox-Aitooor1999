--!strict
-- Run headless: luau tests/capabilities/EnchantsSpec.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Roll = require("../../src/framework/capabilities/Enchants/shared/Roll")

-- 1. Defaults & normalisation
local cfg = Roll.normalise(nil)
Assert.equal(cfg.MaxSlots, 3, "default MaxSlots is 3")
Assert.equal(cfg.BaseCost, 50, "default BaseCost is 50")
Assert.equal(#cfg.Enchants, 7, "default catalog has 7 enchants")
Assert.isTrue(cfg.ById.Sharpness ~= nil, "Sharpness exists")
Assert.isTrue(cfg.ById.Fortune ~= nil, "Fortune exists")
Assert.isTrue(cfg.ById.Swiftness ~= nil, "Swiftness exists")
Assert.isTrue(cfg.ById.CritMaster ~= nil, "CritMaster exists")
Assert.isTrue(cfg.ById.Vampiric ~= nil, "Vampiric exists")
Assert.isTrue(cfg.ById.Midas ~= nil, "Midas exists")
Assert.isTrue(cfg.ById.Overlord ~= nil, "Overlord exists")

-- 2. Lock cost scaling
Assert.equal(Roll.rerollCost(cfg, 0), 50, "0 locks = BaseCost")
Assert.equal(Roll.rerollCost(cfg, 1), 100, "1 lock = 2x BaseCost")
Assert.equal(Roll.rerollCost(cfg, 2), 150, "2 locks = 3x BaseCost")

local customCfg = Roll.normalise({
    Enchants = { MaxSlots = 4, BaseCost = 100, LockCostMult = 0.5 },
})
Assert.equal(customCfg.MaxSlots, 4, "custom MaxSlots")
Assert.equal(Roll.rerollCost(customCfg, 2), 200, "custom LockCostMult scaling")

-- 3. Deterministic weighted roll (low roll -> Sharpness I, high roll -> Overlord V)
local lowSlots = Roll.rollSlots(cfg, nil, nil, function()
    return 0.01
end)
Assert.equal(#lowSlots, 3, "rolled 3 slots")
Assert.equal(lowSlots[1].Id, "Sharpness", "low roll picks Sharpness")
Assert.equal(lowSlots[1].Tier, 1, "low roll picks Tier 1")
Assert.equal(lowSlots[1].Roman, "I", "Tier 1 Roman is I")
Assert.equal(lowSlots[1].Stats.Damage, 10, "Sharpness I Damage = 10")

local highSlots = Roll.rollSlots(cfg, nil, nil, function()
    return 0.999
end)
Assert.equal(highSlots[1].Id, "Overlord", "high roll picks Overlord")
Assert.equal(highSlots[1].Tier, 5, "high roll picks Tier 5")
Assert.equal(highSlots[1].Roman, "V", "Tier 5 Roman is V")
Assert.equal(highSlots[1].Stats.Damage, 60, "Overlord V Damage = 60")
Assert.equal(highSlots[1].Stats.CoinMult, 0.6, "Overlord V CoinMult = 0.6")

-- 4. Locked slot preservation
local lockedMap: { [number]: boolean } = { [2] = true }
local rerolled = Roll.rollSlots(cfg, highSlots, lockedMap, function()
    return 0.01
end)
Assert.equal(rerolled[1].Id, "Sharpness", "unlocked slot 1 rerolled")
Assert.equal(rerolled[2].Id, "Overlord", "locked slot 2 preserved")
Assert.equal(rerolled[2].Tier, 5, "locked slot 2 tier preserved")
Assert.equal(rerolled[3].Id, "Sharpness", "unlocked slot 3 rerolled")

-- 5. Bonus aggregation
local totals = Roll.bonuses(cfg, rerolled)
Assert.equal(totals.Damage, 80, "Damage = 10 + 60 + 10")
Assert.equal(totals.CoinMult, 0.6, "CoinMult = 0.6")

-- 6. Snapshot (affordable, unaffordable, all locked)
local snapOk = Roll.snapshot(cfg, rerolled, lockedMap, 120)
Assert.equal(snapOk.LockedCount, 1, "snapshot counts 1 lock")
Assert.equal(snapOk.RerollCost, 100, "snapshot reroll cost = 100")
Assert.isTrue(snapOk.CanReroll, "CanReroll true when coins >= cost")
Assert.equal(snapOk.Bonuses.Damage, 80, "snapshot includes aggregated Damage")
Assert.isTrue(snapOk.Slots[2].Locked, "snapshot marks slot 2 locked")

local snapPoor = Roll.snapshot(cfg, rerolled, lockedMap, 90)
Assert.isTrue(not snapPoor.CanReroll, "CanReroll false when coins < cost")

local allLocked = Roll.snapshot(cfg, rerolled, { [1] = true, [2] = true, [3] = true }, 9999)
Assert.isTrue(not allLocked.CanReroll, "CanReroll false when all slots locked")

print("Enchants/Spec tests passed")
