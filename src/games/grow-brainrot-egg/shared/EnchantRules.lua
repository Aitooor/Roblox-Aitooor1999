--!strict
-- Pickaxe enchanting definitions, cost scaling, weighted rolling, and stat multipliers.

export type EnchantSpec = {
    id: string,
    label: string,
    weight: number,
    dmgMult: number,
    coinMult: number,
    luckMult: number,
}

local ENCHANTS: { EnchantSpec } = {
    { id = "power_1", label = "Power I", weight = 35, dmgMult = 1.25, coinMult = 1, luckMult = 1 },
    { id = "power_2", label = "Power II", weight = 20, dmgMult = 1.60, coinMult = 1, luckMult = 1 },
    { id = "fortune", label = "Fortune", weight = 22, dmgMult = 1, coinMult = 1.35, luckMult = 1 },
    { id = "lucky", label = "Lucky", weight = 18, dmgMult = 1, coinMult = 1, luckMult = 1.30 },
    { id = "cosmic", label = "Cosmic", weight = 5, dmgMult = 1.80, coinMult = 1, luckMult = 1.25 },
}

local BY_ID: { [string]: EnchantSpec } = {}
local TOTAL_WEIGHT = 0
for _, spec in ipairs(ENCHANTS) do
    BY_ID[spec.id] = spec
    TOTAL_WEIGHT += spec.weight
end

local EnchantRules = {}

function EnchantRules.list(): { EnchantSpec }
    return ENCHANTS
end

function EnchantRules.byId(id: string?): EnchantSpec?
    return if type(id) == "string" then BY_ID[id] else nil
end
function EnchantRules.rollCost(rebirths: number): number
    return 1000 * (1 + math.max(0, rebirths))
end
function EnchantRules.roll(randFn: () -> number): EnchantSpec
    local roll = math.clamp(randFn(), 0, 0.999999) * TOTAL_WEIGHT
    local acc = 0
    for _, spec in ipairs(ENCHANTS) do
        acc += spec.weight
        if roll < acc then
            return spec
        end
    end
    return ENCHANTS[#ENCHANTS]
end
function EnchantRules.dmgMult(id: string?): number
    local s = EnchantRules.byId(id)
    return if s then s.dmgMult else 1
end
function EnchantRules.coinMult(id: string?): number
    local s = EnchantRules.byId(id)
    return if s then s.coinMult else 1
end
function EnchantRules.luckMult(id: string?): number
    local s = EnchantRules.byId(id)
    return if s then s.luckMult else 1
end

return EnchantRules
