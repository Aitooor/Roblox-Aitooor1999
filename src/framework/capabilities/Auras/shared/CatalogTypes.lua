--!strict
-- Shared type definitions for the Auras catalog.

export type Rarity = "common" | "rare" | "epic" | "legendary" | "mythic" | "secret"

export type RgbColor = {
    R: number,
    G: number,
    B: number,
}

export type Multipliers = {
    Coins: number,
    Luck: number,
}

export type Aura = {
    Id: string,
    Title: string,
    Rarity: Rarity,
    Odds: string,
    Weight: number,
    Color: RgbColor,
    Coins: number,
    Luck: number,
}

export type Catalog = {
    RollCost: number,
    Auras: { Aura },
    ById: { [string]: Aura },
}

export type AuraSnapshot = {
    Id: string,
    Title: string,
    Rarity: Rarity,
    Odds: string,
    Color: RgbColor,
    Coins: number,
    Luck: number,
    Owned: boolean,
    Equipped: boolean,
}

return {}
