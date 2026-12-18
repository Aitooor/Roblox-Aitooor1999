--!strict
-- Shared Crafting recipe type definitions: no Roblox APIs.

export type Recipe = {
    Id: string,
    Title: string,
    CostCoins: number,
    RewardCoins: number?,
    RewardItem: string?,
    RequiredCounter: string?,
    RequiredAmount: number?,
}

export type RecipeRow = {
    Id: string,
    Title: string,
    CostCoins: number,
    RewardCoins: number?,
    RewardItem: string?,
    RequiredCounter: string?,
    RequiredAmount: number?,
    Craftable: boolean,
    Reason: string?,
}

return {}
