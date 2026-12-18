--!strict
-- Numeric and price-curve validation helpers for shop offers and levels.

local OfferValidation = {}

function OfferValidation.whole(value: any, fallback: number, label: string, minimum: number): number
    if value == nil then
        return fallback
    end
    if type(value) ~= "number" or value ~= value or value % 1 ~= 0 or value < minimum then
        error(`{label} must be a whole number of at least {minimum}`, 3)
    end
    return value
end

function OfferValidation.positive(value: any, fallback: number, label: string): number
    if value == nil then
        return fallback
    end
    if type(value) ~= "number" or value ~= value or value <= 0 then
        error(`{label} must be a positive number`, 3)
    end
    return value
end

-- A growth below one would make each level cheaper and could round a price down to
-- nothing, so a price curve may only stay flat or rise.
function OfferValidation.growth(value: any, fallback: number, label: string): number
    local resolved = OfferValidation.positive(value, fallback, label)
    if resolved < 1 then
        error(`{label} must be at least 1 (a price may not shrink)`, 3)
    end
    return resolved
end

return OfferValidation
