--!strict
-- Shared types and default catalog for FlashSale.

local DealTypes = {}

export type DealSpec = {
    Id: string,
    Title: string,
    OriginalCost: number,
    SaleCost: number,
    DiscountPercent: number,
    RewardCoins: number,
    Stock: number,
    DurationSeconds: number,
    IntervalSeconds: number,
    Badge: string,
}

export type DealWindow = {
    Deal: DealSpec,
    Index: number,
    WindowIndex: number,
    StartsAt: number,
    EndsAt: number,
}

export type Snapshot = {
    Active: boolean,
    Deal: DealSpec?,
    WindowIndex: number,
    RemainingSeconds: number,
    RemainingStock: number,
    AlreadyBought: boolean,
    CanBuy: boolean,
    Reason: string?,
    Coins: number,
}

DealTypes.DEFAULT_DEALS = {
    {
        Id = "flash_coin_crate",
        Title = "Mega Coin Crate",
        OriginalCost = 200,
        SaleCost = 100,
        DiscountPercent = 50,
        RewardCoins = 350,
        Stock = 10,
        DurationSeconds = 180,
        IntervalSeconds = 180,
        Badge = "HOT",
    },
    {
        Id = "flash_turbo_stash",
        Title = "Turbo Coin Stash",
        OriginalCost = 500,
        SaleCost = 200,
        DiscountPercent = 60,
        RewardCoins = 750,
        Stock = 6,
        DurationSeconds = 150,
        IntervalSeconds = 150,
        Badge = "60% OFF",
    },
    {
        Id = "flash_vault_drop",
        Title = "Golden Vault Drop",
        OriginalCost = 1000,
        SaleCost = 600,
        DiscountPercent = 40,
        RewardCoins = 1600,
        Stock = 4,
        DurationSeconds = 120,
        IntervalSeconds = 120,
        Badge = "LIMITED",
    },
} :: { DealSpec }

return DealTypes
