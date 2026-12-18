--!strict
-- Pure weighted slot rolling for Enchants.

local RollDefaults = require("./RollDefaults")
local RollTypes = require("./RollTypes")

local RollEval = {}

local function pickWeightedIndex(weights: { number }, rng: () -> number): number
    local total = 0
    for _, w in ipairs(weights) do
        total += math.max(0, w)
    end
    if total <= 0 then
        return 1
    end
    local roll = rng() * total
    local acc = 0
    for i, w in ipairs(weights) do
        acc += math.max(0, w)
        if roll <= acc then
            return i
        end
    end
    return #weights
end

local function pickEnchant(config: RollTypes.EnchantConfig, rng: () -> number): RollTypes.EnchantDef
    local weights: { number } = {}
    for _, def in ipairs(config.Enchants) do
        table.insert(weights, def.Weight)
    end
    local idx = pickWeightedIndex(weights, rng)
    return config.Enchants[idx] or config.Enchants[1]
end

local function scaleStats(base: RollTypes.StatMap, tier: number): RollTypes.StatMap
    local out: RollTypes.StatMap = {}
    for stat, val in pairs(base) do
        out[stat] = val * tier
    end
    return out
end

function RollEval.rollSlots(
    config: RollTypes.EnchantConfig,
    currentSlots: { RollTypes.SlotEntry }?,
    lockedMap: { [number]: boolean }?,
    rng: (() -> number)?
): { RollTypes.SlotEntry }
    local nextRng: () -> number = rng or function(): number
        return math.random()
    end
    local result: { RollTypes.SlotEntry } = {}
    for i = 1, config.MaxSlots do
        local isLocked = lockedMap ~= nil and lockedMap[i] == true
        local existing = if currentSlots then currentSlots[i] else nil
        if isLocked and existing ~= nil then
            result[i] = existing
        else
            local def = pickEnchant(config, nextRng)
            local tier = pickWeightedIndex(config.TierWeights, nextRng)
            local roman = RollDefaults.ROMAN[tier] or tostring(tier)
            result[i] = {
                Id = def.Id,
                Title = def.Title,
                Tier = tier,
                Roman = roman,
                Stats = scaleStats(def.Stats, tier),
            }
        end
    end
    return result
end

return RollEval
