--!strict
-- Run headless: luau tests/capabilities/DungeonRunsSpec.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Stages = require("../../src/framework/capabilities/DungeonRuns/shared/Stages")

local cfg = Stages.normalise(nil)
Assert.equal(#cfg.Stages, 4, "four default difficulty tiers")
Assert.equal(cfg.BaseHp, 100, "default base hp")
Assert.equal(cfg.BaseReward, 50, "default base reward")

local normal = Stages.find(cfg, "Normal") :: Stages.Stage
local hard = Stages.find(cfg, "Hard") :: Stages.Stage
local nightmare = Stages.find(cfg, "Nightmare") :: Stages.Stage
local hell = Stages.find(cfg, "Hell") :: Stages.Stage
Assert.isTrue(normal ~= nil and hard ~= nil and nightmare ~= nil and hell ~= nil, "all default stages present")

-- Stat scaling
local sNormal = Stages.scaleStats(normal, 100, 50)
Assert.equal(sNormal.Hp, 100, "Normal 1x HP")
Assert.equal(sNormal.Reward, 50, "Normal 1x Reward")

local sHard = Stages.scaleStats(hard, 100, 50)
Assert.equal(sHard.Hp, 200, "Hard 2x HP")
Assert.equal(sHard.Reward, 110, "Hard 2.2x Reward")

local sNightmare = Stages.scaleStats(nightmare, 100, 50)
Assert.equal(sNightmare.Hp, 400, "Nightmare 4x HP")
Assert.equal(sNightmare.Reward, 250, "Nightmare 5x Reward")

local sHell = Stages.scaleStats(hell, 100, 50)
Assert.equal(sHell.Hp, 800, "Hell 8x HP")
Assert.equal(sHell.Reward, 600, "Hell 12x Reward")

-- Entry cost & prerequisite gating
local cleared: { [string]: boolean } = {}
local bestTimes: { [string]: number } = {}

local okNormal, _ = Stages.canEnter(normal, cleared, 0)
Assert.equal(okNormal, true, "Normal requires 0 coins and no prerequisite")

local okHardLow, reasonHardLow = Stages.canEnter(hard, cleared, 99)
Assert.equal(okHardLow, false, "Hard blocked below 100 coins")
Assert.notNil(reasonHardLow, "Hard low-coins reason")

local okHardEnough, _ = Stages.canEnter(hard, cleared, 100)
Assert.equal(okHardEnough, true, "Hard allowed at 100 coins")

local okNightmareLocked, reasonNightmare = Stages.canEnter(nightmare, cleared, 5000)
Assert.equal(okNightmareLocked, false, "Nightmare locked before Normal clear")
Assert.notNil(reasonNightmare, "Nightmare prerequisite reason")

local okHellLocked, _ = Stages.canEnter(hell, cleared, 5000)
Assert.equal(okHellLocked, false, "Hell locked before Nightmare clear")

-- Clear tracking & best-time updates
local c1 = Stages.recordClear(cleared, bestTimes, "Normal", 42.5)
Assert.equal(c1.IsNewBest, true, "first clear is new best")
Assert.equal(c1.BestTime, 42.5, "first clear sets best time")
Assert.equal(cleared.Normal, true, "Normal marked cleared")

local c2 = Stages.recordClear(cleared, bestTimes, "Normal", 50.0)
Assert.equal(c2.IsNewBest, false, "slower clear is not new best")
Assert.equal(c2.BestTime, 42.5, "slower clear preserves faster best time")

local c3 = Stages.recordClear(cleared, bestTimes, "Normal", 31.2)
Assert.equal(c3.IsNewBest, true, "faster clear is new best")
Assert.equal(c3.BestTime, 31.2, "faster clear updates best time")

-- Nightmare unlocks after Normal clear, Hell still locked until Nightmare clear
local okNightmareUnlocked, _ = Stages.canEnter(nightmare, cleared, 500)
Assert.equal(okNightmareUnlocked, true, "Nightmare unlocked after Normal clear with 500 coins")
local okHellStillLocked, _ = Stages.canEnter(hell, cleared, 5000)
Assert.equal(okHellStillLocked, false, "Hell still locked before Nightmare clear")

Stages.recordClear(cleared, bestTimes, "Nightmare", 80.0)
local okHellUnlocked, _ = Stages.canEnter(hell, cleared, 1500)
Assert.equal(okHellUnlocked, true, "Hell unlocked after Nightmare clear with 1500 coins")

-- Snapshot
local snap = Stages.snapshot(cfg, cleared, bestTimes, "Hell", 1500)
Assert.equal(snap.ActiveStageId, "Hell", "snapshot active stage")
Assert.equal(snap.Coins, 1500, "snapshot coins")
Assert.equal(#snap.Stages, 4, "snapshot has 4 stages")
Assert.equal(snap.Stages[1].Cleared, true, "Normal cleared in snapshot")
Assert.equal(snap.Stages[1].BestTime, 31.2, "Normal best time in snapshot")
Assert.equal(snap.Stages[2].Cleared, false, "Hard not cleared in snapshot")
Assert.equal(snap.Stages[4].Unlocked, true, "Hell unlocked in snapshot")
Assert.equal(snap.Stages[4].CanEnter, true, "Hell enterable in snapshot")

print("DungeonRunsSpec passed")
