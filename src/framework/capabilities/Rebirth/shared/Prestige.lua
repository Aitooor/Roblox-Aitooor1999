--!strict
-- Pure prestige rules: the ladder, what is affordable, what the multiplier is, and what a
-- rebirth resets and what it must never touch. No Roblox API, no state.

local Prestige = {}

export type Level = {
    Coins: number,
    Multiplier: number,
}

export type Next = {
    Index: number,
    Coins: number,
    Multiplier: number,
}

-- Fields a rebirth must never zero: the record of the prestige itself, the counters a board
-- may rank, and the daily streak. Filtered out of whatever a game asks to reset.
Prestige.KEEP = { "rebirth_count", "rush_best", "daily_day", "daily_streak" }

local DEFAULT: { Level } = {
    { Coins = 1000, Multiplier = 2 },
    { Coins = 10000, Multiplier = 4 },
    { Coins = 100000, Multiplier = 8 },
    { Coins = 1000000, Multiplier = 16 },
}

local function whole(value: any, label: string, minimum: number): number
    if type(value) ~= "number" or value ~= value or value % 1 ~= 0 or value < minimum then
        error(`{label} must be a whole number of at least {minimum}`, 3)
    end
    return value
end

function Prestige.levels(config: any): { Level }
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
        local coins = whole(entry.Coins, `Rebirth.Levels #{index}.Coins`, 1)
        local multiplier = whole(entry.Multiplier, `Rebirth.Levels #{index}.Multiplier`, 2)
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

function Prestige.next(levels: { Level }, count: number): Next?
    local done = whole(count, "the rebirth count", 0)
    local level = levels[done + 1]
    if level == nil then
        return nil
    end
    return { Index = done + 1, Coins = level.Coins, Multiplier = level.Multiplier }
end

function Prestige.available(levels: { Level }, count: number, coins: number): boolean
    local step = Prestige.next(levels, count)
    if step == nil then
        return false
    end
    return whole(coins, "the coins", 0) >= step.Coins
end

function Prestige.multiplier(levels: { Level }, count: number): number
    local done = whole(count, "the rebirth count", 0)
    local level = levels[done]
    if level == nil then
        return 1
    end
    return level.Multiplier
end

-- What a rebirth zeroes. Anything not listed survives, and the `Prestige.KEEP` names are
-- filtered out even when a game lists them by mistake.
function Prestige.resettable(config: any): { string }
    local configured = if type(config) == "table" then config.Rebirth else nil
    local list: { string } = {}
    if type(configured) == "table" and type(configured.Reset) == "table" then
        for _, name in ipairs(configured.Reset :: { any }) do
            if type(name) == "string" and name ~= "" and not table.find(Prestige.KEEP, name) then
                table.insert(list, name)
            end
        end
    end
    return list
end

return Prestige
