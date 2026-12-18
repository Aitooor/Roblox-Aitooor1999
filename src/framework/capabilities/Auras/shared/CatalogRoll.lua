--!strict
-- Pure weighted RNG roll logic for Auras with luck multiplier support.

local Types = require("./CatalogTypes")

local Roll = {}

local function effectiveWeight(aura: Types.Aura, luck: number): number
    if aura.Rarity == "common" then
        return aura.Weight
    end
    return aura.Weight * luck
end

function Roll.pick(catalog: Types.Catalog, luckMultiplier: number?, rng: (() -> number)?): Types.Aura
    local luck = math.max(1, luckMultiplier or 1)
    local total = 0
    for _, aura in ipairs(catalog.Auras) do
        total += effectiveWeight(aura, luck)
    end
    local draw = (if rng then rng() else math.random()) * total
    local cursor = 0
    for _, aura in ipairs(catalog.Auras) do
        cursor += effectiveWeight(aura, luck)
        if draw <= cursor then
            return aura
        end
    end
    return catalog.Auras[#catalog.Auras]
end

return Roll
