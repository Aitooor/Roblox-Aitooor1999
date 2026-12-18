--!strict
-- Config validation and normalisation for gacha odds specs.

local OddsTypes = require("./OddsTypes")

type Rarity = OddsTypes.Rarity
type WeightEntry = OddsTypes.WeightEntry
type Spec = OddsTypes.Spec

local OddsNormaliser = {}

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

function OddsNormaliser.normalise(config: any): Spec
    local section = if type(config) == "table" and type(config.Gacha) == "table" then config.Gacha else {}

    if section.Robux ~= nil or section.PriceInRobux ~= nil or section.ProductId ~= nil then
        error("Gacha must use coin cost, never Robux", 2)
    end

    local cost = positiveWhole(section.Cost, OddsTypes.DEFAULT_COST, "Gacha.Cost")
    local pityThreshold = positiveWhole(section.PityThreshold, OddsTypes.DEFAULT_PITY_THRESHOLD, "Gacha.PityThreshold")

    local pityRarityRaw = if section.PityRarity == nil then OddsTypes.DEFAULT_PITY_RARITY else section.PityRarity
    if type(pityRarityRaw) ~= "string" or not OddsTypes.RARITY_RANK[pityRarityRaw] then
        error("Gacha.PityRarity must be Common, Rare, Epic, or Legendary", 2)
    end
    local pityRarity = pityRarityRaw :: Rarity

    local rawWeights = if type(section.Weights) == "table" then section.Weights else nil
    if rawWeights ~= nil then
        for key, _ in pairs(rawWeights) do
            if type(key) ~= "string" or not OddsTypes.RARITY_RANK[key] then
                error(`Gacha.Weights: unknown rarity "{tostring(key)}"`, 2)
            end
        end
    end

    local weights: { WeightEntry } = {}
    local total = 0
    for _, rarityName in ipairs(OddsTypes.RARITY_ORDER) do
        local rarity = rarityName :: Rarity
        local w = if rawWeights ~= nil
            then nonNegativeNumber(rawWeights[rarity], 0, `Gacha.Weights.{rarity}`)
            else OddsTypes.DEFAULT_WEIGHTS[rarity]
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

return OddsNormaliser
