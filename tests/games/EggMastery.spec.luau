--!strict
-- Unit tests for MasteryCatalog definitions, progress, and claim validation.

local MasteryCatalog = require("../../src/games/grow-brainrot-egg/shared/MasteryCatalog")

local list = MasteryCatalog.list()
assert(#list == 6, "Expected 6 mastery goals")

local earn10k = MasteryCatalog.byId("earn_10k")
assert(earn10k ~= nil and earn10k.goal == 10000 and earn10k.reward.coins == 1500, "Bad earn_10k spec")
assert(MasteryCatalog.byId("rebirth_5") ~= nil, "Missing rebirth_5 spec")
assert(MasteryCatalog.byId("missing_goal") == nil, "Expected nil for unknown mastery")

local profile: any = {
    totalEarned = 10000,
    collection = { a = true, b = true, c = false },
    rebirths = 5,
    ownedAvatars = { [1] = true, [2] = true, [3] = true },
    claimedMastery = nil,
}

assert(MasteryCatalog.progress(profile, earn10k :: any) == 10000, "Bad totalEarned progress")
assert(MasteryCatalog.progress(profile, MasteryCatalog.byId("collect_10") :: any) == 2, "Bad collection progress")
assert(MasteryCatalog.progress(profile, MasteryCatalog.byId("rebirth_5") :: any) == 5, "Bad rebirths progress")
assert(MasteryCatalog.progress(profile, MasteryCatalog.byId("avatars_3") :: any) == 3, "Bad avatars progress")
assert(MasteryCatalog.progress(nil, earn10k :: any) == 0, "Expected 0 for nil profile")

assert(MasteryCatalog.canClaim(profile, "earn_10k"), "Expected earn_10k claimable with nil claimedMastery")
assert(not MasteryCatalog.canClaim(profile, "earn_250k"), "Expected earn_250k not claimable")
assert(not MasteryCatalog.canClaim(profile, "collect_10"), "Expected collect_10 not claimable")
assert(MasteryCatalog.canClaim(profile, "rebirth_5"), "Expected rebirth_5 claimable")
assert(MasteryCatalog.canClaim(profile, "avatars_3"), "Expected avatars_3 claimable")
assert(not MasteryCatalog.canClaim(profile, "missing_goal"), "Expected unknown goal not claimable")

profile.claimedMastery = { earn_10k = true }
assert(not MasteryCatalog.canClaim(profile, "earn_10k"), "Expected already-claimed earn_10k rejected")

local sum = MasteryCatalog.summary(profile)
assert(sum.earn_10k.claimed and not sum.earn_10k.ready and sum.earn_10k.progress == 10000, "Bad earn_10k summary")
assert(
    not sum.earn_250k.claimed and not sum.earn_250k.ready and sum.earn_250k.progress == 10000,
    "Bad earn_250k summary"
)
assert(not sum.rebirth_5.claimed and sum.rebirth_5.ready and sum.rebirth_5.goal == 5, "Bad rebirth_5 summary")
assert(sum.collect_10.progress == 2 and sum.collect_10.goal == 10, "Bad collect_10 summary")

print("EggMastery OK")
