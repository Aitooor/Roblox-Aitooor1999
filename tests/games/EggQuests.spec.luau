--!strict
-- Pure unit specs for Daily Quests catalog, progress, claims, and UTC day reset.

local Eggs = require("../../src/games/grow-brainrot-egg/shared/Eggs")
local Quests = require("../../src/games/grow-brainrot-egg/shared/Quests")

local list = Quests.list()
assert(#list == 4, "expected 4 daily quests")
for _, def in ipairs(list) do
    assert(Quests.byId(def.id) == def, "byId mismatch " .. def.id)
    assert(def.target > 0, "positive target")
    if def.eggId then
        assert(Eggs.byId(def.eggId) ~= nil and def.eggQty > 0, "valid egg reward " .. def.eggId)
    end
end

local smash = Quests.byId("smash_20") :: Quests.QuestDef
local hatch = Quests.byId("hatch_5") :: Quests.QuestDef
local boss = Quests.byId("boss_10") :: Quests.QuestDef
local fuse = Quests.byId("fuse_1") :: Quests.QuestDef

assert(smash.target == 20 and smash.coins == 2500 and smash.freeSpins == 1, "smash_20 rewards")
assert(hatch.target == 5 and hatch.eggId == "meteor_egg" and hatch.eggQty == 1 and hatch.freeSpins == 1, "hatch_5")
assert(boss.target == 10 and boss.eggId == "crystal_egg" and boss.eggQty == 1, "boss_10 rewards")
assert(fuse.target == 1 and fuse.coins == 5000 and fuse.freeSpins == 2, "fuse_1 rewards")

local day1 = 100 * 86400 + 3600
local day2 = 101 * 86400 + 10
local profile: any = { questDay = -1, questProgress = {}, claimedQuests = {} }

assert(Quests.increment(profile, "bogus", 5, day1) == 0, "unknown quest ignored")
assert(Quests.increment(profile, "smash_20", 12, day1) == 12, "partial smash progress")
assert(not Quests.canClaim(profile, "smash_20", day1), "cannot claim before target")
assert(Quests.claim(profile, "smash_20", day1) == nil, "claim returns nil before target")

assert(Quests.increment(profile, "smash_20", 15, day1) == 20, "progress clamped at target")
assert(Quests.canClaim(profile, "smash_20", day1), "ready to claim at target")

local summary1 = Quests.summary(profile, day1)
assert(#summary1 == 4 and summary1[1].progress == 20 and summary1[1].ready and not summary1[1].claimed, "summary ready")

local claimed = Quests.claim(profile, "smash_20", day1)
assert(claimed ~= nil and claimed.id == "smash_20", "claim succeeds once")
assert(not Quests.canClaim(profile, "smash_20", day1), "cannot double-claim")
assert(Quests.claim(profile, "smash_20", day1) == nil, "second claim returns nil")

local summary2 = Quests.summary(profile, day1)
assert(summary2[1].claimed and not summary2[1].ready, "summary marks claimed")

assert(Quests.increment(profile, "fuse_1", 1, day1) == 1, "fuse_1 completes in 1")
assert(Quests.claim(profile, "fuse_1", day1) ~= nil, "fuse_1 claimable")

local summaryNextDay = Quests.summary(profile, day2)
assert(profile.questDay == 101, "UTC day rolled over")
assert(summaryNextDay[1].progress == 0 and not summaryNextDay[1].claimed and not summaryNextDay[1].ready, "day2 reset")
assert(summaryNextDay[4].progress == 0 and not summaryNextDay[4].claimed, "fuse_1 reset on day2")

print("EggQuests.spec.luau OK")
