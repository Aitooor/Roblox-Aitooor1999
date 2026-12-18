--!strict
-- Questions asked of an already-normalised blueprint.

local Types = require("./Types")

local Queries = {}

function Queries.find(pads: { Types.Pad }, id: string): Types.Pad?
    for _, pad in ipairs(pads) do
        if pad.Id == id then
            return pad
        end
    end
    return nil
end

function Queries.unlockKey(pad: Types.Pad): string
    return `tycoon_pad_{pad.Id}`
end

function Queries.dependenciesMet(pad: Types.Pad, unlocked: { [string]: boolean }): boolean
    for _, dep in ipairs(pad.Depends) do
        if not unlocked[dep] then
            return false
        end
    end
    return true
end

function Queries.canPurchase(pad: Types.Pad, unlocked: { [string]: boolean }, balance: number): (boolean, string?)
    if unlocked[pad.Id] then
        return false, "already owned"
    end
    if not Queries.dependenciesMet(pad, unlocked) then
        return false, "missing dependency"
    end
    if type(balance) ~= "number" or balance ~= balance or balance < pad.Cost then
        return false, "not enough coins"
    end
    return true, nil
end

function Queries.totalIncomePerSec(pads: { Types.Pad }, unlocked: { [string]: boolean }): number
    local total = 0
    for _, pad in ipairs(pads) do
        if unlocked[pad.Id] then
            total += pad.IncomePerSec
        end
    end
    return total
end

return Queries
