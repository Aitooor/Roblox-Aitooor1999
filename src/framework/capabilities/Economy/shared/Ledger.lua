--!strict
-- Pure currency maths: a balance only ever moves by a whole amount and never goes
-- below zero. No Roblox API, no state, so a bad caller cannot corrupt a balance.

local Ledger = {}

local function whole(value: any, label: string): number
    if type(value) ~= "number" or value ~= value or value % 1 ~= 0 then
        error(`{label} must be a whole number`, 3)
    end
    return value
end

function Ledger.apply(balance: number, delta: number): number
    local current = whole(balance, "the balance")
    if current < 0 then
        error("the balance must not be negative", 3)
    end
    local change = whole(delta, "the amount")
    local result = current + change
    if result < 0 then
        error("the balance would go negative", 3)
    end
    return result
end

return Ledger
