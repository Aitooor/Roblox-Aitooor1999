--!strict
-- Pure zone gate maths: normalises configured gates, checks unlock eligibility,
-- and provides stable persistence keys.

local Gates = {}

export type Gate = {
    Id: string,
    Name: string,
    Cost: number,
    Position: { number },
    Size: { number },
    Color: { number },
}

local DEFAULTS: { Gate } = {
    {
        Id = "meadow_gate",
        Name = "Crystal Meadow",
        Cost = 100,
        Position = { 0, 8, -45 },
        Size = { 24, 16, 2 },
        Color = { 90, 200, 255 },
    },
    {
        Id = "obsidian_gate",
        Name = "Obsidian Sanctum",
        Cost = 350,
        Position = { 0, 8, -90 },
        Size = { 24, 16, 2 },
        Color = { 180, 95, 255 },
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

local function vec3(value: any, label: string, fallback: { number }, positiveOnly: boolean): { number }
    if value == nil then
        return table.clone(fallback)
    end
    if type(value) ~= "table" or #value ~= 3 then
        error(`{label} must be a 3-number table`, 3)
    end
    local out: { number } = {}
    for index = 1, 3 do
        local n = value[index]
        if type(n) ~= "number" or n ~= n or (positiveOnly and n <= 0) then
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

local function normaliseGate(raw: any): Gate
    if type(raw) ~= "table" then
        error("gate entry must be a table", 3)
    end
    local id = nonEmpty(raw.Id, "gate Id")
    local name = if raw.Name ~= nil then nonEmpty(raw.Name, `gate {id} Name`) else id
    local cost = whole(if raw.Cost == nil then 100 else raw.Cost, `gate {id} Cost`, 0)
    return {
        Id = id,
        Name = name,
        Cost = cost,
        Position = vec3(raw.Position, `gate {id} Position`, { 0, 8, -45 }, false),
        Size = vec3(raw.Size, `gate {id} Size`, { 24, 16, 2 }, true),
        Color = rgb(raw.Color, `gate {id} Color`, { 90, 200, 255 }),
    }
end

function Gates.normalise(config: any): { Gate }
    local rawList: any = nil
    if type(config) == "table" and type(config.Zones) == "table" then
        if type(config.Zones.Gates) == "table" then
            rawList = config.Zones.Gates
        elseif type(config.Zones.List) == "table" then
            rawList = config.Zones.List
        elseif #config.Zones > 0 then
            rawList = config.Zones
        end
    end

    local source = if rawList ~= nil then rawList else DEFAULTS
    local result: { Gate } = {}
    local seen: { [string]: boolean } = {}
    for _, entry in ipairs(source) do
        local gate = normaliseGate(entry)
        if seen[gate.Id] then
            error(`duplicate gate id: {gate.Id}`, 2)
        end
        seen[gate.Id] = true
        table.insert(result, gate)
    end
    return result
end

function Gates.find(gates: { Gate }, id: string): Gate?
    for _, gate in ipairs(gates) do
        if gate.Id == id then
            return gate
        end
    end
    return nil
end

function Gates.unlockKey(gate: Gate): string
    return `zone_unlocked_{gate.Id}`
end

function Gates.canUnlock(gate: Gate, unlocked: boolean, balance: number): (boolean, string?)
    if unlocked then
        return false, "already unlocked"
    end
    if type(balance) ~= "number" or balance ~= balance or balance < gate.Cost then
        return false, "not enough coins"
    end
    return true, nil
end

return Gates
