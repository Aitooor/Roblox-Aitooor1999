--!strict
-- Pure gacha roll mechanics: visible percentages, coin check, pity-aware rarity roll, and item selection.

local OddsTypes = require("./OddsTypes")

type Rarity = OddsTypes.Rarity
type PercentageEntry = OddsTypes.PercentageEntry
type Spec = OddsTypes.Spec

local OddsRoller = {}

local function clampRoll(rollUnit: number?): number
    local unit = if rollUnit == nil then math.random() else rollUnit
    return math.clamp(unit, 0, 0.999999999)
end

function OddsRoller.percentages(spec: Spec): { PercentageEntry }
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

function OddsRoller.canRoll(coins: number, spec: Spec): (boolean, string?)
    if coins < spec.Cost then
        return false, "not enough coins"
    end
    return true, nil
end

function OddsRoller.rollRarity(spec: Spec, pityCount: number, rollUnit: number?): (Rarity, number, boolean)
    local clamped = clampRoll(rollUnit)

    local pityRank = OddsTypes.RARITY_RANK[spec.PityRarity]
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

    local nextPity = if OddsTypes.RARITY_RANK[rolled] >= pityRank then 0 else pityCount + 1
    return rolled, nextPity, false
end

function OddsRoller.pickItem(pool: { any }, rarity: Rarity, rollUnit: number?): any?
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
    local clamped = clampRoll(rollUnit)
    local index = math.floor(clamped * #candidates) + 1
    return candidates[index]
end

return OddsRoller
