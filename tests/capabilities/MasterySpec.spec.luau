--!strict
-- Run headless: luau tests/capabilities/MasterySpec.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local LevelMath = require("../../src/framework/capabilities/Mastery/shared/LevelMath")
local Levels = require("../../src/framework/capabilities/Mastery/shared/Levels")
local TrackDef = require("../../src/framework/capabilities/Mastery/shared/TrackDef")

local track = TrackDef.normalise({
    Id = "Archery",
    Label = "Archery",
    BaseXp = 100,
    Growth = 2,
    MaxLevel = 5,
    Milestones = {
        { Level = 2, Id = "QuickDraw", Label = "+10% Draw Speed" },
        { Level = 4, Id = "Piercing", Label = "Arrows Pierce 1 Enemy" },
    },
})

-- 1. XP curve
Assert.equal(LevelMath.xpForLevel(track, 1), 100, "level 1 requires 100 XP")
Assert.equal(LevelMath.xpForLevel(track, 2), 200, "level 2 requires 200 XP")
Assert.equal(LevelMath.xpForLevel(track, 5), 0, "max level requires 0 XP")

-- 2. Single and multi level-up + milestone unlock
local single = LevelMath.applyXp(track, 1, 0, 120)
Assert.equal(single.Level, 2, "120 XP levels up to 2")
Assert.equal(single.Xp, 20, "20 XP carries over")
Assert.isTrue(single.LeveledUp, "LeveledUp flag true")
Assert.equal(#single.Unlocked, 1, "1 milestone unlocked at level 2")
Assert.equal(single.Unlocked[1].Id, "QuickDraw", "QuickDraw unlocked")

local multi = LevelMath.applyXp(track, 1, 0, 100 + 200 + 400 + 50)
Assert.equal(multi.Level, 4, "multi level-up reaches level 4")
Assert.equal(multi.Xp, 50, "50 XP carries over")
Assert.equal(multi.LevelsGained, 3, "gained 3 levels")
Assert.equal(#multi.Unlocked, 2, "unlocked both milestones")

-- 3. Max level cap
local capped = LevelMath.applyXp(track, 4, 0, 99999)
Assert.equal(capped.Level, 5, "capped at MaxLevel 5")
Assert.equal(capped.Xp, 0, "XP zeroed at MaxLevel")
Assert.equal(capped.NextXp, 0, "NextXp 0 at MaxLevel")

-- 4. State container + serialize/hydrate roundtrip
local st = Levels.new({ track })
st.addXp("Archery", 350)
local prog = st.getProgress("Archery")
Assert.equal(prog.Level, 3, "state at level 3")
Assert.equal(prog.Xp, 50, "state has 50 XP")
Assert.equal(#st.unlockedMilestones("Archery"), 1, "1 milestone unlocked")

local saved = st.serialize()
local restored = Levels.new({ track })
restored.hydrate(saved)
local prog2 = restored.getProgress("Archery")
Assert.equal(prog2.Level, 3, "hydrated level matches")
Assert.equal(prog2.Xp, 50, "hydrated XP matches")

print("Mastery/Spec tests passed")
