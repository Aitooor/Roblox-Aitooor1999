--!strict
-- Run headless: luau tests/capabilities/CollectionBookSpec.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Index = require("../../src/framework/capabilities/CollectionBook/shared/Index")

local config = Index.normalise({
    Entries = {
        { Id = "a", Title = "A" },
        { Id = "b", Title = "B" },
        { Id = "a", Title = "Dup" },
        { Id = "c", Title = "C" },
        { Id = "d", Title = "D" },
    },
    Milestones = { { Id = "half", Label = "Half", RequiredCount = 2, RewardCoins = 100 } },
})
Assert.equal(#config.Entries, 4, "duplicate entry ids are dropped")

local found: { [string]: boolean } = {}
local claimed: { [string]: boolean } = {}
Assert.isTrue(Index.discover(found, "a"), "first discovery succeeds")
Assert.equal(Index.discover(found, "a"), false, "repeat discovery is deduped")
Assert.equal(Index.completion(config, found).Percent, 25, "one of four is 25%")
Assert.equal(Index.completion(config, { z = true }).Discovered, 0, "unknown ids not counted")

local milestone = config.Milestones[1]
local ok = Index.canClaimMilestone(milestone, 1, claimed)
Assert.equal(ok, false, "milestone gated below required count")
Index.discover(found, "b")
local count = Index.completion(config, found).Discovered
Assert.isTrue(Index.canClaimMilestone(milestone, count, claimed), "milestone claimable at count")
local snap = Index.snapshot(config, found, claimed)
Assert.isTrue(snap.Milestones[1].Claimable, "snapshot marks claimable")
Assert.equal(snap.Completion.Percent, 50, "snapshot completion percent")
Assert.isTrue(snap.Entries[1].Discovered, "snapshot entry discovered")
Assert.equal(snap.Entries[3].Discovered, false, "snapshot entry undiscovered")

claimed.half = true
Assert.equal(Index.canClaimMilestone(milestone, count, claimed), false, "duplicate claim prevented")
Assert.isTrue(Index.snapshot(config, found, claimed).Milestones[1].Claimed, "snapshot shows claimed")
Assert.equal(Index.completion(Index.normalise({ Entries = {} }), {}).Percent, 0, "empty config is 0%")
