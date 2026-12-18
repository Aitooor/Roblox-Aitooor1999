--!strict
-- Shared types, rarity ordering, and default configuration for gacha odds.

local OddsTypes = {}

export type Rarity = "Common" | "Rare" | "Epic" | "Legendary"

export type WeightEntry = {
    Rarity: Rarity,
    Weight: number,
}

export type PercentageEntry = {
    Rarity: Rarity,
    Weight: number,
    Percent: number,
}

export type Spec = {
    Cost: number,
    PityThreshold: number,
    PityRarity: Rarity,
    Weights: { WeightEntry },
    TotalWeight: number,
}

OddsTypes.RARITY_ORDER = { "Common", "Rare", "Epic", "Legendary" }

OddsTypes.RARITY_RANK = {
    Common = 1,
    Rare = 2,
    Epic = 3,
    Legendary = 4,
} :: { [string]: number }

OddsTypes.DEFAULT_COST = 50
OddsTypes.DEFAULT_PITY_THRESHOLD = 10
OddsTypes.DEFAULT_PITY_RARITY = "Epic" :: Rarity
OddsTypes.DEFAULT_WEIGHTS = {
    Common = 60,
    Rare = 25,
    Epic = 12,
    Legendary = 3,
} :: { [Rarity]: number }

return OddsTypes
