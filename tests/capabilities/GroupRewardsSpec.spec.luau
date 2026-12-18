--!strict
-- Run headless: luau tests/capabilities/GroupRewardsSpec.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Rewards = require("../../src/framework/capabilities/GroupRewards/shared/Rewards")

local config = Rewards.normalise({ GroupId = 123, GroupChestCoins = 200 })
Assert.equal(config.CooldownSeconds, 86400, "default cooldown is a day")
Assert.equal(Rewards.normalise(nil).GroupId, 0, "dev default GroupId is 0")
Assert.equal(#config.LikeMilestones, 3, "default milestones present")

-- Membership + cooldown window.
local ok, reason = Rewards.canClaimGroupChest(config, false, nil, 1000)
Assert.isTrue(not ok and reason ~= nil, "non-member cannot claim")
Assert.isTrue(Rewards.canClaimGroupChest(config, true, nil, 1000), "member first claim allowed")
local blocked, _, remaining = Rewards.canClaimGroupChest(config, true, 1000, 1000 + 86399)
Assert.isTrue(not blocked, "blocked inside cooldown")
Assert.equal(remaining, 1, "remaining seconds reported")
Assert.isTrue(Rewards.canClaimGroupChest(config, true, 1000, 1000 + 86400), "allowed after cooldown")

-- Like milestones + duplicate prevention.
local m = config.LikeMilestones[1]
Assert.isTrue(not Rewards.canClaimMilestone(m, m.TargetLikes - 1, {}), "below target blocked")
Assert.isTrue(Rewards.canClaimMilestone(m, m.TargetLikes, {}), "at target allowed")
Assert.isTrue(not Rewards.canClaimMilestone(m, 9999, { [m.Id] = true }), "duplicate claim blocked")

-- Snapshot.
local snap = Rewards.snapshot(config, true, nil, 5000, 150, { [m.Id] = true })
Assert.isTrue(snap.ChestClaimable, "snapshot chest claimable")
Assert.equal(snap.Milestones[1].Claimed, true, "snapshot marks claimed")
Assert.equal(snap.Milestones[1].Claimable, false, "claimed not claimable")
Assert.equal(snap.Milestones[2].Claimable, false, "500 target not reached at 150")
Assert.equal(snap.Likes, 150, "snapshot likes")

print("GroupRewardsSpec OK")
