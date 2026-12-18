--!strict
-- Pure input validation helpers for prestige rules.

local Validation = {}

function Validation.whole(value: any, label: string, minimum: number): number
    if type(value) ~= "number" or value ~= value or value % 1 ~= 0 or value < minimum then
        error(`{label} must be a whole number of at least {minimum}`, 3)
    end
    return value
end

function Validation.stringList(value: any, label: string): { string }
    local list: { string } = {}
    if value == nil then
        return list
    end
    if type(value) ~= "table" then
        error(`{label} must be a list of counter names`, 3)
    end
    for _, name in ipairs(value :: { any }) do
        if type(name) ~= "string" or name == "" then
            error(`{label} entries must be non-empty names`, 3)
        end
        table.insert(list, name)
    end
    return list
end

return Validation
