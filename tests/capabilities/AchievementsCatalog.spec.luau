--!strict
-- Run headless: luau tests/capabilities/AchievementsCatalog.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Catalog = require("../../src/framework/capabilities/Achievements/shared/Catalog")

local defaults = Catalog.normalise(nil)
Assert.equal(#defaults, 3, "default achievement catalog has three rules")
Assert.notNil(Catalog.find(defaults, "first_orb"), "includes first_orb achievement")
Assert.notNil(Catalog.find(defaults, "orb_collector"), "includes orb_collector achievement")
Assert.notNil(Catalog.find(defaults, "enemy_slayer"), "includes enemy_slayer achievement")

local first = defaults[1]
Assert.equal(Catalog.rewardKey(first), "achievement_first_orb", "reward key is stable")
Assert.equal(Catalog.progress(first, -3), 0, "negative progress clamps to zero")
Assert.equal(Catalog.progress(first, 50), first.Target, "progress clamps to target")
Assert.equal(Catalog.isUnlocked(first, 0), false, "isUnlocked is false below target")
Assert.isTrue(Catalog.isUnlocked(first, 1), "isUnlocked is true at target")
Assert.isTrue(Catalog.isUnlocked(first, 10), "isUnlocked is true above target")

local rows = Catalog.snapshot(defaults, { orbs = 5, enemies_killed = 10 }, { first_orb = true })
Assert.isTrue(rows[1].Unlocked, "unlocked achievement stays unlocked")
Assert.equal(rows[2].Progress, 5, "partial progress is reported")
Assert.equal(rows[2].Unlocked, false, "incomplete achievement is not unlocked")
Assert.isTrue(rows[3].Unlocked, "achievement reaching target is unlocked in snapshot")

local custom = Catalog.normalise({
    Achievements = {
        List = {
            {
                Id = "boss_hunter",
                Title = "Boss Hunter",
                Counter = "bosses_killed",
                Target = 3,
                BadgeId = 123456,
                RewardCoins = 500,
            },
        },
    },
})
Assert.equal(#custom, 1, "custom achievement config overrides defaults")
Assert.equal(custom[1].BadgeId, 123456, "custom BadgeId is preserved")
Assert.equal(custom[1].RewardCoins, 500, "custom RewardCoins is preserved")

local function rejects(value: any): boolean
    local ok = pcall(function()
        Catalog.normalise(value)
    end)
    return not ok
end

Assert.isTrue(
    rejects({ Achievements = { List = { { Id = "bad", Counter = "coins", Target = 1 } } } }),
    "rejects coins counter"
)
Assert.isTrue(
    rejects({ Achievements = { List = { { Id = "bad", Counter = "orbs", Target = 0 } } } }),
    "rejects zero target"
)
Assert.isTrue(
    rejects({
        Achievements = {
            List = {
                { Id = "dup", Counter = "orbs", Target = 1 },
                { Id = "dup", Counter = "orbs", Target = 2 },
            },
        },
    }),
    "rejects duplicate achievement ids"
)

print("Achievements/Catalog tests passed")
