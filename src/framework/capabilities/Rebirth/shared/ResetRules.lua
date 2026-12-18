--!strict
-- What a rebirth zeroes: the game's `Reset` list, minus the framework's own counter and
-- minus the reserved balance (which is reset by the prestige itself, and is not a counter).

local Validation = require("./Validation")

local ResetRules = {}

-- The framework's own counter, and the reserved balance name. Everything else a rebirth must
-- preserve is the game's to declare.
ResetRules.KEEP = { "rebirth_count" }
ResetRules.RESERVED = { "coins" }

function ResetRules.resettable(config: any): { string }
    local configured = if type(config) == "table" then config.Rebirth else nil
    local declared: any = if type(configured) == "table" then configured.Reset else nil
    local list = Validation.stringList(declared, "Rebirth.Reset")

    local result: { string } = {}
    for _, name in ipairs(list) do
        if table.find(ResetRules.KEEP, name) then
            continue
        end
        if table.find(ResetRules.RESERVED, name) then
            error(`Rebirth.Reset must not name "{name}": the balance is reset by the prestige itself`, 2)
        end
        table.insert(result, name)
    end
    return result
end

return ResetRules
