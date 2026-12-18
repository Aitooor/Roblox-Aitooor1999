--!strict
-- Prestige ladder configuration parsing and validation.

local Validation = require("./Validation")

local Ladder = {}

export type Level = {
    Coins: number,
    Multiplier: number,
}

local DEFAULT: { Level } = {
    { Coins = 1000, Multiplier = 2 },
    { Coins = 10000, Multiplier = 4 },
    { Coins = 100000, Multiplier = 8 },
    { Coins = 1000000, Multiplier = 16 },
}

function Ladder.levels(config: any): { Level }
    local configured = if type(config) == "table" then config.Rebirth else nil
    if type(configured) ~= "table" or configured.Levels == nil then
        return table.clone(DEFAULT)
    end
    if type(configured.Levels) ~= "table" then
        error("Rebirth.Levels must be a list", 2)
    end

    local list = configured.Levels :: { any }
    local levels: { Level } = {}
    local previous = 0
    for index, entry in ipairs(list) do
        if type(entry) ~= "table" then
            error(`Rebirth.Levels #{index} must be a table`, 2)
        end
        local coins = Validation.whole(entry.Coins, `Rebirth.Levels #{index}.Coins`, 1)
        local multiplier = Validation.whole(entry.Multiplier, `Rebirth.Levels #{index}.Multiplier`, 2)
        if coins <= previous then
            error("each rebirth must cost more than the one before it", 2)
        end
        previous = coins
        table.insert(levels, { Coins = coins, Multiplier = multiplier })
    end
    if #levels == 0 then
        error("a rebirth ladder needs at least one level", 2)
    end
    return levels
end

return Ladder
