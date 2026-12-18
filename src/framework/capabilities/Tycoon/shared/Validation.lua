--!strict
-- Field validators shared by the tycoon blueprint normalisers.

local Validation = {}

function Validation.nonEmpty(value: any, label: string): string
    if type(value) ~= "string" or value == "" then
        error(`{label} must be a non-empty string`, 4)
    end
    return value
end

function Validation.whole(value: any, label: string, minimum: number): number
    if type(value) ~= "number" or value ~= value or value % 1 ~= 0 or value < minimum then
        error(`{label} must be a whole number of at least {minimum}`, 4)
    end
    return value
end

function Validation.nonNegative(value: any, label: string): number
    if type(value) ~= "number" or value ~= value or value < 0 then
        error(`{label} must be a non-negative number`, 4)
    end
    return value
end

function Validation.vec3(value: any, label: string, fallback: { number }): { number }
    if value == nil then
        return table.clone(fallback)
    end
    if type(value) ~= "table" or #value ~= 3 then
        error(`{label} must be a 3-number table`, 4)
    end
    local out: { number } = {}
    for index = 1, 3 do
        local n = value[index]
        if type(n) ~= "number" or n ~= n then
            error(`{label}[{index}] is invalid`, 4)
        end
        out[index] = n
    end
    return out
end

function Validation.rgb(value: any, label: string, fallback: { number }): { number }
    if value == nil then
        return table.clone(fallback)
    end
    if type(value) ~= "table" or #value ~= 3 then
        error(`{label} must be an RGB table of 3 numbers`, 4)
    end
    local out: { number } = {}
    for index = 1, 3 do
        local channel = value[index]
        if type(channel) ~= "number" or channel ~= channel or channel < 0 or channel > 255 then
            error(`{label}[{index}] must be between 0 and 255`, 4)
        end
        out[index] = math.floor(channel)
    end
    return out
end

function Validation.stringList(value: any, label: string): { string }
    if value == nil then
        return {}
    end
    if type(value) ~= "table" then
        error(`{label} must be a table of strings`, 4)
    end
    local out: { string } = {}
    for index, entry in ipairs(value) do
        if type(entry) ~= "string" or entry == "" then
            error(`{label}[{index}] must be a non-empty string`, 4)
        end
        table.insert(out, entry)
    end
    return out
end

return Validation
