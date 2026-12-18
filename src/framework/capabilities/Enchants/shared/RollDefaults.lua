--!strict
-- Default enchant catalog and config normalisation.

local RollTypes = require("./RollTypes")

local RollDefaults = {}

RollDefaults.ROMAN = { "I", "II", "III", "IV", "V" }

local DEFAULT_TIER_WEIGHTS: { number } = { 50, 28, 13, 6, 3 }

local DEFAULT_ENCHANTS: { RollTypes.EnchantDef } = {
    { Id = "Sharpness", Title = "Sharpness", Weight = 25, Stats = { Damage = 10 } },
    { Id = "Fortune", Title = "Fortune", Weight = 22, Stats = { CoinMult = 0.1 } },
    { Id = "Swiftness", Title = "Swiftness", Weight = 20, Stats = { Speed = 2 } },
    { Id = "CritMaster", Title = "Crit Master", Weight = 15, Stats = { CritChance = 0.05 } },
    { Id = "Vampiric", Title = "Vampiric", Weight = 10, Stats = { LifeSteal = 0.03 } },
    { Id = "Midas", Title = "Midas", Weight = 5, Stats = { Luck = 0.1 } },
    { Id = "Overlord", Title = "Overlord", Weight = 3, Stats = { Damage = 12, CoinMult = 0.12 } },
}

local function copyStats(raw: any): RollTypes.StatMap
    local stats: RollTypes.StatMap = {}
    if type(raw) == "table" then
        for key, value in pairs(raw) do
            if type(key) == "string" and type(value) == "number" then
                stats[key] = value
            end
        end
    end
    return stats
end

local function normaliseCatalog(rawList: any): ({ RollTypes.EnchantDef }, { [string]: RollTypes.EnchantDef })
    local source = if type(rawList) == "table" and #rawList > 0 then rawList else DEFAULT_ENCHANTS
    local list: { RollTypes.EnchantDef } = {}
    local byId: { [string]: RollTypes.EnchantDef } = {}
    for _, item in ipairs(source) do
        if type(item) == "table" and type(item.Id) == "string" and item.Id ~= "" then
            local def: RollTypes.EnchantDef = {
                Id = item.Id,
                Title = if type(item.Title) == "string" then item.Title else item.Id,
                Weight = if type(item.Weight) == "number" and item.Weight > 0 then item.Weight else 1,
                Stats = copyStats(item.Stats),
            }
            table.insert(list, def)
            byId[def.Id] = def
        end
    end
    return list, byId
end

function RollDefaults.normalise(config: any): RollTypes.EnchantConfig
    local src = if type(config) == "table" and type(config.Enchants) == "table"
        then config.Enchants
        elseif type(config) == "table" then config
        else {}

    local maxSlots = if type(src.MaxSlots) == "number" and src.MaxSlots >= 1 then math.floor(src.MaxSlots) else 3
    local baseCost = if type(src.BaseCost) == "number" and src.BaseCost >= 0 then math.floor(src.BaseCost) else 50
    local lockMult = if type(src.LockCostMult) == "number" and src.LockCostMult >= 0 then src.LockCostMult else 1

    local tierWeights = DEFAULT_TIER_WEIGHTS
    if type(src.TierWeights) == "table" and #src.TierWeights > 0 then
        local custom: { number } = {}
        for _, w in ipairs(src.TierWeights) do
            table.insert(custom, if type(w) == "number" and w > 0 then w else 0)
        end
        tierWeights = custom
    end

    local enchants, byId = normaliseCatalog(src.Catalog or src.Items)
    return {
        MaxSlots = maxSlots,
        BaseCost = baseCost,
        LockCostMult = lockMult,
        TierWeights = tierWeights,
        Enchants = enchants,
        ById = byId,
    }
end

return RollDefaults
