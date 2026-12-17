--!strict
-- Pure tycoon blueprint maths: normalises configured pads, validates dependency
-- chains, checks purchase eligibility, and computes passive income.

local Blueprint = {}

export type Pad = {
    Id: string,
    Name: string,
    Cost: number,
    Depends: { string },
    IncomePerSec: number,
    Position: { number },
    Color: { number },
}

local DEFAULTS: { Pad } = {
    {
        Id = "starter_dropper",
        Name = "Starter Dropper",
        Cost = 0,
        Depends = {},
        IncomePerSec = 2,
        Position = { -16, 1, -12 },
        Color = { 80, 220, 140 },
    },
    {
        Id = "ore_upgrader",
        Name = "Ore Upgrader",
        Cost = 50,
        Depends = { "starter_dropper" },
        IncomePerSec = 5,
        Position = { 0, 1, -12 },
        Color = { 90, 190, 255 },
    },
    {
        Id = "mega_dropper",
        Name = "Mega Dropper",
        Cost = 200,
        Depends = { "ore_upgrader" },
        IncomePerSec = 15,
        Position = { 16, 1, -12 },
        Color = { 185, 110, 255 },
    },
    {
        Id = "golden_refinery",
        Name = "Golden Refinery",
        Cost = 500,
        Depends = { "mega_dropper" },
        IncomePerSec = 40,
        Position = { 0, 1, -28 },
        Color = { 255, 205, 70 },
    },
}

local function nonEmpty(value: any, label: string): string
    if type(value) ~= "string" or value == "" then
        error(`{label} must be a non-empty string`, 3)
    end
    return value
end

local function whole(value: any, label: string, minimum: number): number
    if type(value) ~= "number" or value ~= value or value % 1 ~= 0 or value < minimum then
        error(`{label} must be a whole number of at least {minimum}`, 3)
    end
    return value
end

local function nonNegNumber(value: any, label: string): number
    if type(value) ~= "number" or value ~= value or value < 0 then
        error(`{label} must be a non-negative number`, 3)
    end
    return value
end

local function vec3(value: any, label: string, fallback: { number }): { number }
    if value == nil then
        return table.clone(fallback)
    end
    if type(value) ~= "table" or #value ~= 3 then
        error(`{label} must be a 3-number table`, 3)
    end
    local out: { number } = {}
    for index = 1, 3 do
        local n = value[index]
        if type(n) ~= "number" or n ~= n then
            error(`{label}[{index}] is invalid`, 3)
        end
        out[index] = n
    end
    return out
end

local function rgb(value: any, label: string, fallback: { number }): { number }
    if value == nil then
        return table.clone(fallback)
    end
    if type(value) ~= "table" or #value ~= 3 then
        error(`{label} must be an RGB table of 3 numbers`, 3)
    end
    local out: { number } = {}
    for index = 1, 3 do
        local channel = value[index]
        if type(channel) ~= "number" or channel ~= channel or channel < 0 or channel > 255 then
            error(`{label}[{index}] must be between 0 and 255`, 3)
        end
        out[index] = math.floor(channel)
    end
    return out
end

local function stringList(value: any, label: string): { string }
    if value == nil then
        return {}
    end
    if type(value) ~= "table" then
        error(`{label} must be a table of strings`, 3)
    end
    local out: { string } = {}
    for index, entry in ipairs(value) do
        if type(entry) ~= "string" or entry == "" then
            error(`{label}[{index}] must be a non-empty string`, 3)
        end
        table.insert(out, entry)
    end
    return out
end

local function normalisePad(raw: any): Pad
    if type(raw) ~= "table" then
        error("pad entry must be a table", 3)
    end
    local id = nonEmpty(raw.Id, "pad Id")
    local name = if raw.Name ~= nil then nonEmpty(raw.Name, `pad {id} Name`) else id
    local cost = whole(if raw.Cost == nil then 50 else raw.Cost, `pad {id} Cost`, 0)
    local income = nonNegNumber(if raw.IncomePerSec == nil then 0 else raw.IncomePerSec, `pad {id} IncomePerSec`)
    local depends = stringList(raw.Depends, `pad {id} Depends`)
    return {
        Id = id,
        Name = name,
        Cost = cost,
        Depends = depends,
        IncomePerSec = income,
        Position = vec3(raw.Position, `pad {id} Position`, { 0, 1, -12 }),
        Color = rgb(raw.Color, `pad {id} Color`, { 80, 220, 140 }),
    }
end

function Blueprint.normalise(config: any): { Pad }
    local rawList: any = nil
    if type(config) == "table" and type(config.Tycoon) == "table" then
        if type(config.Tycoon.Pads) == "table" then
            rawList = config.Tycoon.Pads
        elseif type(config.Tycoon.Blueprint) == "table" then
            rawList = config.Tycoon.Blueprint
        elseif #config.Tycoon > 0 then
            rawList = config.Tycoon
        end
    end

    local source = if rawList ~= nil then rawList else DEFAULTS
    local result: { Pad } = {}
    local seen: { [string]: boolean } = {}
    for _, entry in ipairs(source) do
        local pad = normalisePad(entry)
        if seen[pad.Id] then
            error(`duplicate pad id: {pad.Id}`, 2)
        end
        seen[pad.Id] = true
        table.insert(result, pad)
    end

    for _, pad in ipairs(result) do
        for _, dep in ipairs(pad.Depends) do
            if dep == pad.Id then
                error(`pad {pad.Id} cannot depend on itself`, 2)
            end
            if not seen[dep] then
                error(`pad {pad.Id} depends on unknown pad: {dep}`, 2)
            end
        end
    end

    return result
end

function Blueprint.find(pads: { Pad }, id: string): Pad?
    for _, pad in ipairs(pads) do
        if pad.Id == id then
            return pad
        end
    end
    return nil
end

function Blueprint.unlockKey(pad: Pad): string
    return `tycoon_pad_{pad.Id}`
end

function Blueprint.dependenciesMet(pad: Pad, unlocked: { [string]: boolean }): boolean
    for _, dep in ipairs(pad.Depends) do
        if not unlocked[dep] then
            return false
        end
    end
    return true
end

function Blueprint.canPurchase(pad: Pad, unlocked: { [string]: boolean }, balance: number): (boolean, string?)
    if unlocked[pad.Id] then
        return false, "already owned"
    end
    if not Blueprint.dependenciesMet(pad, unlocked) then
        return false, "missing dependency"
    end
    if type(balance) ~= "number" or balance ~= balance or balance < pad.Cost then
        return false, "not enough coins"
    end
    return true, nil
end

function Blueprint.totalIncomePerSec(pads: { Pad }, unlocked: { [string]: boolean }): number
    local total = 0
    for _, pad in ipairs(pads) do
        if unlocked[pad.Id] then
            total += pad.IncomePerSec
        end
    end
    return total
end

return Blueprint
