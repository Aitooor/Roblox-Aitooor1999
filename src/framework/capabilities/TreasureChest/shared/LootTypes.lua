--!strict
-- Shared types, rarity tiers, and default chest definitions for TreasureChest.

export type Rarity = "common" | "rare" | "epic" | "legendary" | "mythic"

export type RarityTier = {
    Rarity: Rarity,
    Label: string,
    Weight: number,
    Multiplier: number,
    Color: { number },
    BeamHeight: number,
}

export type ChestConfig = {
    Id: string,
    Label: string,
    Cost: number,
    Cooldown: number,
    PityThreshold: number,
    Tiers: { RarityTier },
}

export type RollResult = {
    Rarity: Rarity,
    RewardCoins: number,
    Label: string,
    Color: { number },
    BeamHeight: number,
    PityReset: boolean,
    NewPity: number,
}

export type ChestSnapshot = {
    Id: string,
    Label: string,
    Cost: number,
    Cooldown: number,
    PityThreshold: number,
    CanOpen: boolean,
    Reason: string?,
    Remaining: number,
}

local LootTypes = {}

LootTypes.RARITY_ORDER = { "common", "rare", "epic", "legendary", "mythic" } :: { Rarity }

LootTypes.RARITY_RANK = {
    common = 1,
    rare = 2,
    epic = 3,
    legendary = 4,
    mythic = 5,
} :: { [string]: number }

LootTypes.DEFAULT_TIERS = {
    { Rarity = "common", Label = "Common", Weight = 55, Multiplier = 0.6, Color = { 185, 195, 205 }, BeamHeight = 8 },
    { Rarity = "rare", Label = "Rare", Weight = 27, Multiplier = 1.25, Color = { 75, 165, 255 }, BeamHeight = 14 },
    { Rarity = "epic", Label = "Epic", Weight = 12, Multiplier = 2.5, Color = { 185, 85, 255 }, BeamHeight = 20 },
    {
        Rarity = "legendary",
        Label = "Legendary",
        Weight = 5,
        Multiplier = 5.0,
        Color = { 255, 190, 45 },
        BeamHeight = 28,
    },
    { Rarity = "mythic", Label = "Mythic", Weight = 1, Multiplier = 12.0, Color = { 255, 65, 130 }, BeamHeight = 38 },
} :: { RarityTier }

LootTypes.DEFAULT_CHESTS = {
    {
        Id = "wooden",
        Label = "Wooden Chest",
        Cost = 50,
        Cooldown = 0,
        PityThreshold = 5,
        Tiers = LootTypes.DEFAULT_TIERS,
    },
    {
        Id = "golden",
        Label = "Golden Chest",
        Cost = 200,
        Cooldown = 15,
        PityThreshold = 4,
        Tiers = LootTypes.DEFAULT_TIERS,
    },
    {
        Id = "mythic_vault",
        Label = "Mythic Vault",
        Cost = 500,
        Cooldown = 45,
        PityThreshold = 3,
        Tiers = LootTypes.DEFAULT_TIERS,
    },
} :: { ChestConfig }

return LootTypes
