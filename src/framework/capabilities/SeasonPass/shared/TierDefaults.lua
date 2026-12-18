--!strict
-- Pure SeasonPass tier types and default definitions.

local TierDefaults = {}

export type Tier = {
    Id: string,
    Title: string,
    Xp: number,
    RewardCoins: number,
}

export type SnapshotRow = {
    Id: string,
    Title: string,
    Xp: number,
    CurrentXp: number,
    RewardCoins: number,
    Unlocked: boolean,
    Claimed: boolean,
    Claimable: boolean,
}

TierDefaults.DEFAULT_COUNTER = "Kills"

TierDefaults.DEFAULTS = {
    {
        Id = "tier_1",
        Title = "Bronze Pass",
        Xp = 5,
        RewardCoins = 25,
    },
    {
        Id = "tier_2",
        Title = "Silver Pass",
        Xp = 15,
        RewardCoins = 75,
    },
    {
        Id = "tier_3",
        Title = "Gold Pass",
        Xp = 30,
        RewardCoins = 150,
    },
    {
        Id = "tier_4",
        Title = "Diamond Pass",
        Xp = 50,
        RewardCoins = 300,
    },
} :: { Tier }

return TierDefaults
