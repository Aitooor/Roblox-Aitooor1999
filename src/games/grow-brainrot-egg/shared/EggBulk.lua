--!strict
-- Pure bulk egg purchase validation and pricing helpers.

local EggBulk = {}

EggBulk.QUANTITIES = { 1, 5, 10 }

function EggBulk.isValidQty(qty: any): boolean
    return qty == 1 or qty == 5 or qty == 10
end

function EggBulk.normalizeQty(qty: any): number?
    if qty == nil then
        return 1
    end
    if EggBulk.isValidQty(qty) then
        return qty :: number
    end
    return nil
end

function EggBulk.totalCost(unitPrice: number, qty: number): number
    assert(unitPrice >= 0, "unitPrice must be non-negative")
    assert(EggBulk.isValidQty(qty), "qty must be 1, 5, or 10")
    return unitPrice * qty
end

return EggBulk
