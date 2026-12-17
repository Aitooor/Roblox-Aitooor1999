--!strict
-- Run headless: luau tests/capabilities/QuestsBoard.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Board = require("../../src/framework/capabilities/Quests/shared/Board")

local defaults = Board.normalise(nil)
Assert.equal(#defaults, 3, "default quest board has three quests")
Assert.notNil(Board.find(defaults, "defeat_enemies"), "includes defeat enemies quest")
Assert.notNil(Board.find(defaults, "clear_waves"), "includes clear waves quest")
Assert.notNil(Board.find(defaults, "collect_orbs"), "includes collect orbs quest")

local first = defaults[1]
Assert.equal(Board.rewardKey(first), "quest_defeat_enemies", "reward key is stable")
Assert.equal(Board.progress(first, -5), 0, "negative progress clamps to zero")
Assert.equal(Board.progress(first, 999), first.Target, "progress clamps to target")

local okIncomplete, reasonIncomplete = Board.canClaim(first, first.Target - 1, false)
Assert.equal(okIncomplete, false, "cannot claim before reaching target")
Assert.equal(reasonIncomplete, "quest not complete", "incomplete quest reports reason")

local okReady, reasonReady = Board.canClaim(first, first.Target, false)
Assert.isTrue(okReady, "can claim once target is reached")
Assert.equal(reasonReady, nil, "claimable quest has no refusal reason")

local okDup, reasonDup = Board.canClaim(first, first.Target, true)
Assert.equal(okDup, false, "cannot claim an already claimed quest")
Assert.equal(reasonDup, "already claimed", "claimed quest reports reason")

local rows = Board.snapshot(defaults, { enemies_killed = 12, waves_cleared = 1, orbs = 25 }, { collect_orbs = true })
Assert.equal(rows[1].Progress, 10, "snapshot clamps enemy progress")
Assert.isTrue(rows[1].Claimable, "completed unclaimed quest is claimable")
Assert.equal(rows[2].Claimable, false, "incomplete quest is not claimable")
Assert.isTrue(rows[3].Claimed, "claimed quest stays marked claimed")
Assert.equal(rows[3].Claimable, false, "claimed quest is no longer claimable")

local custom = Board.normalise({
    Quests = {
        List = {
            { Id = "bosses", Title = "Slay 2 bosses", Counter = "bosses_killed", Target = 2, RewardCoins = 250 },
        },
    },
})
Assert.equal(#custom, 1, "custom quest config overrides defaults")
Assert.equal(custom[1].RewardCoins, 250, "custom reward coins are preserved")

local function rejects(value: any): boolean
    local ok = pcall(function()
        Board.normalise(value)
    end)
    return not ok
end

Assert.isTrue(
    rejects({ Quests = { List = { { Id = "bad", Counter = "coins", Target = 1 } } } }),
    "rejects coins counter"
)
Assert.isTrue(rejects({ Quests = { List = { { Id = "bad", Counter = "orbs", Target = 0 } } } }), "rejects zero target")
Assert.isTrue(
    rejects({
        Quests = { List = { { Id = "a", Counter = "orbs", Target = 1 }, { Id = "a", Counter = "orbs", Target = 2 } } },
    }),
    "rejects duplicate quest ids"
)

print("Quests/Board tests passed")
