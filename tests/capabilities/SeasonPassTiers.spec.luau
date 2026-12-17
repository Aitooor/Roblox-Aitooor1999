--!strict
-- Run headless: luau tests/capabilities/SeasonPassTiers.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Tiers = require("../../src/framework/capabilities/SeasonPass/shared/Tiers")

local defaults = Tiers.normalise(nil)
Assert.equal(#defaults, 4, "default season pass has four tiers")
Assert.equal(Tiers.counter(nil), "Kills", "default counter is Kills")
Assert.notNil(Tiers.find(defaults, "tier_1"), "includes tier_1")
Assert.equal(Tiers.rewardKey(defaults[1]), "season_pass_tier_1", "reward key is stable")

local first = defaults[1]
Assert.equal(Tiers.isUnlocked(first, 0), false, "tier is locked below required xp")
Assert.isTrue(Tiers.isUnlocked(first, first.Xp), "tier unlocks at exact xp")
Assert.isTrue(Tiers.isUnlocked(first, first.Xp + 10), "tier stays unlocked above required xp")

Assert.equal(Tiers.canClaim(first, 0, false), false, "locked tier cannot be claimed")
Assert.isTrue(Tiers.canClaim(first, first.Xp, false), "unlocked unclaimed tier can be claimed")
Assert.equal(Tiers.canClaim(first, first.Xp, true), false, "already claimed tier cannot be claimed again")

local rows = Tiers.snapshot(defaults, 15, { tier_1 = true })
Assert.isTrue(rows[1].Unlocked, "tier_1 is unlocked")
Assert.isTrue(rows[1].Claimed, "tier_1 is marked claimed")
Assert.equal(rows[1].Claimable, false, "claimed tier_1 is not claimable")
Assert.isTrue(rows[2].Unlocked, "tier_2 is unlocked at 15 xp")
Assert.equal(rows[2].Claimed, false, "tier_2 is not claimed")
Assert.isTrue(rows[2].Claimable, "tier_2 is claimable")
Assert.equal(rows[3].Unlocked, false, "tier_3 is locked at 15 xp")
Assert.equal(rows[3].CurrentXp, 15, "locked tier reports current xp")

local custom = Tiers.normalise({
    SeasonPass = {
        Counter = "Score",
        Tiers = {
            { Id = "starter", Title = "Starter", Xp = 100, RewardCoins = 50 },
        },
    },
})
Assert.equal(#custom, 1, "custom tiers override defaults")
Assert.equal(custom[1].Title, "Starter", "custom title is preserved")
Assert.equal(Tiers.counter({ SeasonPass = { Counter = "Score" } }), "Score", "custom counter is read from config")

local function rejects(value: any): boolean
    local ok = pcall(function()
        Tiers.normalise(value)
    end)
    return not ok
end

Assert.isTrue(
    rejects({ SeasonPass = { Tiers = { { Id = "bad", Xp = -1, RewardCoins = 10 } } } }),
    "rejects negative xp"
)
Assert.isTrue(
    rejects({
        SeasonPass = {
            Tiers = {
                { Id = "dup", Xp = 5, RewardCoins = 10 },
                { Id = "dup", Xp = 10, RewardCoins = 20 },
            },
        },
    }),
    "rejects duplicate tier ids"
)

print("SeasonPass/Tiers tests passed")
