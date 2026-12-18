--!strict
-- Validates the stat block of a catalog item.

local Types = require("./Types")

local Stats = {}

local function nonNegative(value: any, fallback: number, label: string): number
    if value == nil then
        return fallback
    end
    if type(value) ~= "number" or value ~= value or value < 0 then
        error(`{label} must be a non-negative number`, 3)
    end
    return value
end

function Stats.normalise(raw: any, label: string): Types.Stats
    if raw == nil then
        return { Attack = 0, Defense = 0, Speed = 0 }
    end
    if type(raw) ~= "table" then
        error(`{label}.Stats must be a table`, 3)
    end
    return {
        Attack = nonNegative(raw.Attack, 0, `{label}.Stats.Attack`),
        Defense = nonNegative(raw.Defense, 0, `{label}.Stats.Defense`),
        Speed = nonNegative(raw.Speed, 0, `{label}.Stats.Speed`),
    }
end

return Stats
