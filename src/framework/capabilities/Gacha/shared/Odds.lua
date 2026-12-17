--!strict
-- Pure gacha odds: weighted rarity tables, visible percentages, guaranteed pity counter,
-- and coin-only roll cost (never Robux). No Roblox APIs.

local Odds = {}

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

Odds.RARITY_ORDER = { "Common", "Rare", "Epic", "Legendary" }

local RARITY_RANK: { [string]: number } = {
    Common = 1,
    Rare = 2,
    Epic = 3,
    Legendary = 4,
}

local DEFAULT_COST = 50
local DEFAULT_PITY_THRESHOLD = 10
local DEFAULT_PITY_RARITY: Rarity = "Epic"
local DEFAULT_WEIGHTS: { [Rarity]: number } = {
    Common = 60,
    Rare = 25,
    Epic = 12,
    Legendary = 3,
}

local function positiveWhole(value: any, fallback: number, label: string): number
    if value == nil then
        return fallback
    end
    if type(value) ~= "number" or value ~= value or value <= 0 or value % 1 ~= 0 then
        error(`{label} must be a positive whole number`, 3)
    end
    return value
end

local function nonNegativeNumber(value: any, fallback: number, label: string): number
    if value == nil then
        return fallback
    end
    if type(value) ~= "number" or value ~= value or value < 0 then
        error(`{label} must be a non-negative number`, 3)
    end
    return value
end

function Odds.normalise(config: any): Spec
    local section = if type(config) == "table" and type(config.Gacha) == "table" then config.Gacha else {}

    if section.Robux ~= nil or section.PriceInRobux ~= nil or section.ProductId ~= nil then
        error("Gacha must use coin cost, never Robux", 2)
    end

    local cost = positiveWhole(section.Cost, DEFAULT_COST, "Gacha.Cost")
    local pityThreshold = positiveWhole(section.PityThreshold, DEFAULT_PITY_THRESHOLD, "Gacha.PityThreshold")

    local pityRarityRaw = if section.PityRarity == nil then DEFAULT_PITY_RARITY else section.PityRarity
    if type(pityRarityRaw) ~= "string" or not RARITY_RANK[pityRarityRaw] then
        error("Gacha.PityRarity must be Common, Rare, Epic, or Legendary", 2)
    end
    local pityRarity = pityRarityRaw :: Rarity

    local rawWeights = if type(section.Weights) == "table" then section.Weights else nil
    if rawWeights ~= nil then
        for key, _ in pairs(rawWeights) do
            if type(key) ~= "string" or not RARITY_RANK[key] then
                error(`Gacha.Weights: unknown rarity "{tostring(key)}"`, 2)
            end
        end
    end

    local weights: { WeightEntry } = {}
    local total = 0
    for _, rarityName in ipairs(Odds.RARITY_ORDER) do
        local rarity = rarityName :: Rarity
        local w = if rawWeights ~= nil
            then nonNegativeNumber(rawWeights[rarity], 0, `Gacha.Weights.{rarity}`)
            else DEFAULT_WEIGHTS[rarity]
        if w > 0 then
            table.insert(weights, { Rarity = rarity, Weight = w })
            total += w
        end
    end

    if total <= 0 then
        error("Gacha.Weights must have a positive total weight", 2)
    end

    return {
        Cost = cost,
        PityThreshold = pityThreshold,
        PityRarity = pityRarity,
        Weights = weights,
        TotalWeight = total,
    }
end

function Odds.percentages(spec: Spec): { PercentageEntry }
    local list: { PercentageEntry } = {}
    for _, entry in ipairs(spec.Weights) do
        table.insert(list, {
            Rarity = entry.Rarity,
            Weight = entry.Weight,
            Percent = (entry.Weight / spec.TotalWeight) * 100,
        })
    end
    return list
end

function Odds.canRoll(coins: number, spec: Spec): (boolean, string?)
    if coins < spec.Cost then
        return false, "not enough coins"
    end
    return true, nil
end

function Odds.rollRarity(spec: Spec, pityCount: number, rollUnit: number?): (Rarity, number, boolean)
    local unit = if rollUnit == nil then math.random() else rollUnit
    local clamped = math.clamp(unit, 0, 0.999999999)

    local pityRank = RARITY_RANK[spec.PityRarity]
    if pityCount + 1 >= spec.PityThreshold then
        return spec.PityRarity, 0, true
    end

    local target = clamped * spec.TotalWeight
    local cumulative = 0
    local rolled: Rarity = spec.Weights[#spec.Weights].Rarity
    for _, entry in ipairs(spec.Weights) do
        cumulative += entry.Weight
        if target < cumulative then
            rolled = entry.Rarity
            break
        end
    end

    local nextPity = if RARITY_RANK[rolled] >= pityRank then 0 else pityCount + 1
    return rolled, nextPity, false
end

function Odds.pickItem(pool: { any }, rarity: Rarity, rollUnit: number?): any?
    if #pool == 0 then
        return nil
    end

    local matching: { any } = {}
    for _, item in ipairs(pool) do
        if type(item) == "table" and item.Rarity == rarity then
            table.insert(matching, item)
        end
    end

    local candidates = if #matching > 0 then matching else pool
    local unit = if rollUnit == nil then math.random() else rollUnit
    local clamped = math.clamp(unit, 0, 0.999999999)
    local index = math.floor(clamped * #candidates) + 1
    return candidates[index]
end

return Odds
