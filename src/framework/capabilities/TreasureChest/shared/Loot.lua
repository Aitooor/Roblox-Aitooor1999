--!strict
-- Pure TreasureChest loot table normaliser and roll facade.

local LootRoll = require("./LootRoll")
local LootTypes = require("./LootTypes")

local Loot = {}

export type Rarity = LootTypes.Rarity
export type RarityTier = LootTypes.RarityTier
export type ChestConfig = LootTypes.ChestConfig
export type RollResult = LootTypes.RollResult
export type ChestSnapshot = LootTypes.ChestSnapshot

Loot.RARITY_ORDER = LootTypes.RARITY_ORDER
Loot.RARITY_RANK = LootTypes.RARITY_RANK
Loot.DEFAULT_TIERS = LootTypes.DEFAULT_TIERS
Loot.DEFAULT_CHESTS = LootTypes.DEFAULT_CHESTS
Loot.canOpen = LootRoll.canOpen
Loot.roll = LootRoll.roll
Loot.snapshot = LootRoll.snapshot

local function normaliseTier(raw: any, fallback: RarityTier?): RarityTier?
    if type(raw) ~= "table" or type(raw.Rarity) ~= "string" or not LootTypes.RARITY_RANK[raw.Rarity] then
        return nil
    end
    local base = fallback or LootTypes.DEFAULT_TIERS[1]
    return {
        Rarity = raw.Rarity :: Rarity,
        Label = if type(raw.Label) == "string" and raw.Label ~= "" then raw.Label else base.Label,
        Weight = if type(raw.Weight) == "number" and raw.Weight > 0 then raw.Weight else base.Weight,
        Multiplier = if type(raw.Multiplier) == "number" and raw.Multiplier > 0
            then raw.Multiplier
            else base.Multiplier,
        Color = if type(raw.Color) == "table" and #raw.Color >= 3 then raw.Color else base.Color,
        BeamHeight = if type(raw.BeamHeight) == "number" and raw.BeamHeight > 0
            then raw.BeamHeight
            else base.BeamHeight,
    }
end

local function normaliseTiers(rawTiers: any): { RarityTier }
    if type(rawTiers) ~= "table" or #rawTiers == 0 then
        return LootTypes.DEFAULT_TIERS
    end
    local byRarity: { [string]: RarityTier } = {}
    for _, t in ipairs(LootTypes.DEFAULT_TIERS) do
        byRarity[t.Rarity] = t
    end
    local tiers: { RarityTier } = {}
    for _, entry in ipairs(rawTiers) do
        local entryAny: any = entry
        local tier = normaliseTier(entryAny, if type(entryAny) == "table" then byRarity[entryAny.Rarity] else nil)
        if tier then
            table.insert(tiers, tier)
        end
    end
    return if #tiers > 0 then tiers else LootTypes.DEFAULT_TIERS
end

function Loot.normalise(config: any): { ChestConfig }
    local section = if type(config) == "table" and type(config.TreasureChest) == "table"
        then config.TreasureChest
        else config
    local rawChests = if type(section) == "table" then section.Chests else nil
    if type(rawChests) ~= "table" or #rawChests == 0 then
        return LootTypes.DEFAULT_CHESTS
    end
    local defaultPity = if type(section.PityThreshold) == "number" and section.PityThreshold >= 1
        then math.floor(section.PityThreshold)
        else 5
    local list: { ChestConfig } = {}
    for _, raw in ipairs(rawChests) do
        local chest: any = raw
        if type(chest) == "table" and type(chest.Id) == "string" and chest.Id ~= "" then
            table.insert(list, {
                Id = chest.Id,
                Label = if type(chest.Label) == "string" and chest.Label ~= "" then chest.Label else chest.Id,
                Cost = if type(chest.Cost) == "number" and chest.Cost >= 0 then chest.Cost else 50,
                Cooldown = if type(chest.Cooldown) == "number" and chest.Cooldown >= 0 then chest.Cooldown else 0,
                PityThreshold = if type(chest.PityThreshold) == "number" and chest.PityThreshold >= 0
                    then math.floor(chest.PityThreshold)
                    else defaultPity,
                Tiers = normaliseTiers(chest.Tiers),
            })
        end
    end
    return if #list > 0 then list else LootTypes.DEFAULT_CHESTS
end

function Loot.findChest(chests: { ChestConfig }, chestId: string): ChestConfig?
    for _, chest in ipairs(chests) do
        if chest.Id == chestId then
            return chest
        end
    end
    return nil
end

return Loot
