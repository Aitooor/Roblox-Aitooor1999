--!strict
-- Achievement catalog types and default rules.

export type Rule = {
    Id: string,
    Title: string,
    Counter: string,
    Target: number,
    BadgeId: number?,
    RewardCoins: number?,
}

export type SnapshotRow = {
    Id: string,
    Title: string,
    Counter: string,
    Progress: number,
    Target: number,
    Unlocked: boolean,
    BadgeId: number?,
    RewardCoins: number?,
}

local CatalogTypes = {}

CatalogTypes.DEFAULTS = {
    {
        Id = "first_orb",
        Title = "First Orb",
        Counter = "orbs",
        Target = 1,
        BadgeId = 0,
        RewardCoins = 25,
    },
    {
        Id = "orb_collector",
        Title = "Orb Collector",
        Counter = "orbs",
        Target = 25,
        BadgeId = 0,
        RewardCoins = 100,
    },
    {
        Id = "enemy_slayer",
        Title = "Enemy Slayer",
        Counter = "enemies_killed",
        Target = 10,
        BadgeId = 0,
        RewardCoins = 150,
    },
} :: { Rule }

return CatalogTypes
