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

-- A balance only moves by whole amounts. `multiplier` (a game pass, for example) only
-- ever applies to a **grant**: a spend costs exactly what it says it costs.
function Ledger.apply(balance: number, delta: number, multiplier: number?): number
    local rate = if multiplier == nil then 1 else multiplier
    if type(rate) ~= "number" or rate ~= rate or rate < 1 then
        error("the multiplier must be a number of at least 1", 3)
    end

    local change = whole(delta, "the amount")
    if change > 0 then
        change = math.floor(change * rate + 0.5)
    end

    local current = whole(balance, "the balance")
    if current < 0 then
        error("the balance must not be negative", 3)
    end
    local result = current + change
    if result < 0 then
        error("the balance would go negative", 3)
    end
    return result
end

return Ledger
