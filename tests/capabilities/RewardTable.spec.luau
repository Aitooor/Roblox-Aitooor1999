--!strict
-- Run headless: luau tests/capabilities/RewardTable.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Rewards = require("../../src/framework/capabilities/Reward/shared/Rewards")

local rewardTable = { [1] = { coins = 10 }, [10] = { coins = 50 } }

local granted = Rewards.forMilestones({ 1, 10 }, rewardTable)
Assert.equal(#granted, 2, "each crossed milestone is resolved")
Assert.equal(granted[1].id, "milestone_1", "the id is stable, so it can be recorded")
Assert.equal(granted[1].coins, 10, "the reward comes from the table")
Assert.equal(granted[2].coins, 50, "and so does the next one")

-- The id is what the profile records, so the same milestone is always pay-once.
Assert.equal(granted[1].id, Rewards.forMilestones({ 1 }, rewardTable)[1].id, "the id is deterministic")

-- A milestone without an entry gives no reward and no error.
Assert.equal(#Rewards.forMilestones({ 999 }, rewardTable), 0, "an unmapped milestone grants nothing")

local function rejects(value: any): boolean
    local ok = pcall(function()
        Rewards.forMilestones({ 1 }, value)
    end)
    return not ok
end

Assert.isTrue(rejects({ [1] = { coins = -1 } }), "a negative reward is rejected")
Assert.isTrue(rejects("nope"), "a non-table reward table is rejected")

print("Reward/Table tests passed")
