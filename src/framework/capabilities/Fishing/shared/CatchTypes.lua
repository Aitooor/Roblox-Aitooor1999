--!strict
-- Fishing types and rarity order. No Roblox APIs.

export type Rarity = "common" | "rare" | "epic" | "legendary" | "mythic"
export type Grade = "perfect" | "good" | "miss"
export type Fish = { Name: string, Rarity: Rarity, MinKg: number, MaxKg: number, BaseValue: number }
export type Config = {
    Fish: { Fish },
    ShinyChance: number,
    ShinyMultiplier: number,
    ZoneWidth: number,
    PerfectRatio: number,
}
export type Result = { Fish: Fish, WeightKg: number, Shiny: boolean, ValueCoins: number, Grade: Grade }

local RARITY_WEIGHT = { common = 60, rare = 25, epic = 10, legendary = 4, mythic = 1 } :: { [string]: number }
local RARITY_TIER = { common = 0, rare = 1, epic = 2, legendary = 3, mythic = 4 } :: { [string]: number }

return { RARITY_WEIGHT = RARITY_WEIGHT, RARITY_TIER = RARITY_TIER }
