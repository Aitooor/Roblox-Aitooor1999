--!strict
-- Pure prestige rules: the ladder, what is affordable, what the multiplier is, what a
-- rebirth plans to reset, and what it must never touch. No Roblox API, no state.
--
-- What must survive belongs to the **game**, not here: the framework only knows its own
-- counter (`rebirth_count`) and the balance's reserved name. A game lists its own records in
-- `Rebirth.Keep`.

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

export type Plan = {
    Count: number,
    Resets: { string },
    Multiplier: number,
}

export type Result = {
    Ok: boolean,
    Reason: string?,
    Plan: Plan?,
}

-- The framework's own counter, and the reserved balance name. Everything else a rebirth must
-- preserve is the game's to declare.
Prestige.KEEP = { "rebirth_count" }
Prestige.RESERVED = { "coins" }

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

local function stringList(value: any, label: string): { string }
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

-- What a rebirth zeroes: the game's `Reset` list, minus the framework's own counter and minus
-- the balance (which is reset by the prestige itself, and is not a counter).
function Prestige.resettable(config: any): { string }
    local configured = if type(config) == "table" then config.Rebirth else nil
    local declared: any = if type(configured) == "table" then configured.Reset else nil
    local list = stringList(declared, "Rebirth.Reset")

    local result: { string } = {}
    for _, name in ipairs(list) do
        if table.find(Prestige.KEEP, name) then
            continue
        end
        if table.find(Prestige.RESERVED, name) then
            error(`Rebirth.Reset must not name "{name}": the balance is reset by the prestige itself`, 2)
        end
        table.insert(result, name)
    end
    return result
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

-- The decision, and nothing else: what a rebirth would do, or why it will not. Pure, so
-- "refused means nothing is reset" is a fact a test states.
function Prestige.plan(levels: { Level }, resettable: { string }, count: number, coins: number): Result
    local step = Prestige.next(levels, count)
    if step == nil then
        return { Ok = false, Reason = "no rebirth left" }
    end
    if not Prestige.available(levels, count, coins) then
        return { Ok = false, Reason = "not enough coins" }
    end
    return {
        Ok = true,
        Plan = { Count = step.Index, Resets = resettable, Multiplier = step.Multiplier },
    }
end

return Prestige
