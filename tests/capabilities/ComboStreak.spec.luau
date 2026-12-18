--!strict
-- Run headless: luau tests/capabilities/ComboStreak.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Streak = require("../../src/framework/capabilities/Combo/shared/Streak")

local cfg = Streak.normalise(nil)
Assert.equal(cfg.WindowSeconds, 4.5, "default WindowSeconds is 4.5")
Assert.equal(cfg.FeverThreshold, 20, "default FeverThreshold is 20")
Assert.equal(#cfg.Tiers, 5, "default has 5 tiers")

local s0 = Streak.createState()
Assert.equal(s0.Count, 0, "initial count is 0")
Assert.equal(Streak.multiplier(s0, cfg), 1, "initial multiplier is 1")
Assert.equal(Streak.tier(s0, cfg).Label, "x1", "initial tier is x1")
Assert.equal(Streak.isFever(s0, cfg), false, "initial isFever is false")
Assert.equal(Streak.progress(s0, cfg, 10), 0, "initial progress is 0")

-- Escalation through all 5 tiers without mutating previous states.
local s2 = Streak.hit(s0, cfg, 10, 2)
Assert.equal(s0.Count, 0, "hit does not mutate input state")
Assert.equal(s2.Count, 2, "count is 2 after +2 hit")
Assert.equal(Streak.multiplier(s2, cfg), 1, "2 hits is still x1")
Assert.equal(Streak.tier(s2, cfg).Label, "x1", "2 hits tier label is x1")

local s3 = Streak.hit(s2, cfg, 11)
Assert.equal(s3.Count, 3, "count is 3 after +1 hit")
Assert.equal(Streak.multiplier(s3, cfg), 1.5, "3 hits unlocks x1.5")
Assert.equal(Streak.tier(s3, cfg).Label, "x1.5 NICE!", "3 hits tier is NICE!")

local s6 = Streak.hit(s3, cfg, 12, 3)
Assert.equal(s6.Count, 6, "count is 6")
Assert.equal(Streak.multiplier(s6, cfg), 2.0, "6 hits unlocks x2.0")
Assert.equal(Streak.tier(s6, cfg).Label, "x2.0 GREAT!", "6 hits tier is GREAT!")

local s12 = Streak.hit(s6, cfg, 13, 6)
Assert.equal(s12.Count, 12, "count is 12")
Assert.equal(Streak.multiplier(s12, cfg), 3.0, "12 hits unlocks x3.0")
Assert.equal(Streak.tier(s12, cfg).Label, "x3.0 UNSTOPPABLE!", "12 hits tier is UNSTOPPABLE!")
Assert.equal(Streak.isFever(s12, cfg), false, "12 hits is not Fever yet")

local s19 = Streak.hit(s12, cfg, 14, 7)
Assert.equal(s19.Count, 19, "count is 19")
Assert.equal(Streak.isFever(s19, cfg), false, "19 hits is just below Fever threshold")

local s20 = Streak.hit(s19, cfg, 15, 1)
Assert.equal(s20.Count, 20, "count is 20")
Assert.equal(Streak.multiplier(s20, cfg), 5.0, "20 hits unlocks x5.0")
Assert.equal(Streak.tier(s20, cfg).Label, "x5.0 FEVER MODE!", "20 hits tier is FEVER MODE!")
Assert.equal(Streak.isFever(s20, cfg), true, "20 hits activates Fever mode")

-- Decay progress & window reset.
Assert.equal(Streak.progress(s20, cfg, 15), 1, "progress is 1.0 right at hit")
Assert.equal(Streak.progress(s20, cfg, 17.25), 0.5, "progress is 0.5 halfway through 4.5s window")
Assert.equal(Streak.progress(s20, cfg, 19.5), 0, "progress is 0.0 at expiry boundary")

local stillActive = Streak.tick(s20, cfg, 19.4)
Assert.equal(stillActive.Count, 20, "tick before 4.5s keeps combo")

local expired = Streak.tick(s20, cfg, 19.5)
Assert.equal(expired.Count, 0, "tick at 4.5s resets count to 0")
Assert.equal(Streak.multiplier(expired, cfg), 1, "expired multiplier resets to 1")
Assert.equal(Streak.isFever(expired, cfg), false, "expired Fever resets to false")

-- Hitting after expiry starts a fresh streak.
local restarted = Streak.hit(s20, cfg, 25, 1)
Assert.equal(restarted.Count, 1, "hit after expiry resets old combo and starts at 1")
Assert.equal(Streak.multiplier(restarted, cfg), 1, "restarted multiplier is 1")

-- Custom config overrides.
local customCfg = Streak.normalise({
    WindowSeconds = 2,
    FeverThreshold = 5,
    Tiers = {
        { MinCount = 0, Multiplier = 1, Label = "BASE" },
        { MinCount = 5, Multiplier = 4, Label = "OVERDRIVE" },
    },
})
local c5 = Streak.hit(Streak.createState(), customCfg, 1, 5)
Assert.equal(Streak.multiplier(c5, customCfg), 4, "custom config multiplier applies")
Assert.equal(Streak.isFever(c5, customCfg), true, "custom FeverThreshold applies")
Assert.equal(Streak.tick(c5, customCfg, 3).Count, 0, "custom WindowSeconds expires at 2s")

print("Combo/Streak tests passed")
