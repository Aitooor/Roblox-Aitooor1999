--!strict
-- Shared types and default catalog for GiftShop.

local GiftTypes = {}

export type GiftItem = {
    Id: string,
    Title: string,
    Robux: number,
    ProductId: number,
    RewardCoins: number,
    PerkKey: string,
    Badge: string,
}

export type GiftRow = {
    Id: string,
    Title: string,
    Robux: number,
    RewardCoins: number,
    Badge: string,
    CanGift: boolean,
    Reason: string?,
}

GiftTypes.DEFAULT_GIFTS = {
    { Id = "gift_small", Title = "Coin Pouch", Robux = 25, ProductId = 0, RewardCoins = 500, PerkKey = "", Badge = "" },
    {
        Id = "gift_medium",
        Title = "Coin Chest",
        Robux = 99,
        ProductId = 0,
        RewardCoins = 2500,
        PerkKey = "",
        Badge = "POPULAR",
    },
    {
        Id = "gift_large",
        Title = "Royal Vault",
        Robux = 399,
        ProductId = 0,
        RewardCoins = 12000,
        PerkKey = "",
        Badge = "BEST VALUE",
    },
} :: { GiftItem }

return GiftTypes
