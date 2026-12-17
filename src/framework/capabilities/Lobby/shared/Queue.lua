--!strict
-- Pure Lobby ready-up queue model: no Roblox APIs, deterministic, unit-tested.

local Queue = {}

export type Config = {
    MinPlayers: number,
    MaxPlayers: number,
    CountdownSeconds: number,
    RequireAllReady: boolean,
}

export type State = {
    players: { [number]: boolean },
    order: { number },
}

local DEFAULTS: Config = {
    MinPlayers = 2,
    MaxPlayers = 12,
    CountdownSeconds = 5,
    RequireAllReady = false,
}

local function positiveInt(value: any, fallback: number): number
    if type(value) == "number" and value == value and value >= 1 then
        return math.floor(value)
    end
    return fallback
end

local function nonNegativeNumber(value: any, fallback: number): number
    if type(value) == "number" and value == value and value >= 0 then
        return value
    end
    return fallback
end

function Queue.resolve(config: any): Config
    local raw = if type(config) == "table" then config.Lobby else nil
    if type(raw) ~= "table" then
        return table.clone(DEFAULTS)
    end
    local minPlayers = positiveInt(raw.MinPlayers, DEFAULTS.MinPlayers)
    local maxPlayers = math.max(minPlayers, positiveInt(raw.MaxPlayers, DEFAULTS.MaxPlayers))
    return {
        MinPlayers = minPlayers,
        MaxPlayers = maxPlayers,
        CountdownSeconds = nonNegativeNumber(raw.CountdownSeconds, DEFAULTS.CountdownSeconds),
        RequireAllReady = if type(raw.RequireAllReady) == "boolean"
            then raw.RequireAllReady
            else DEFAULTS.RequireAllReady,
    }
end

function Queue.new(): State
    return {
        players = {},
        order = {},
    }
end

function Queue.addPlayer(state: State, userId: number, maxPlayers: number?): boolean
    if state.players[userId] ~= nil then
        return false
    end
    if type(maxPlayers) == "number" and #state.order >= maxPlayers then
        return false
    end
    state.players[userId] = false
    table.insert(state.order, userId)
    return true
end

function Queue.removePlayer(state: State, userId: number): boolean
    if state.players[userId] == nil then
        return false
    end
    state.players[userId] = nil
    for index, id in ipairs(state.order) do
        if id == userId then
            table.remove(state.order, index)
            break
        end
    end
    return true
end

function Queue.setReady(state: State, userId: number, ready: boolean): boolean
    if state.players[userId] == nil then
        return false
    end
    state.players[userId] = ready
    return true
end

function Queue.counts(state: State): (number, number)
    local total = #state.order
    local readyCount = 0
    for _, id in ipairs(state.order) do
        if state.players[id] then
            readyCount += 1
        end
    end
    return total, readyCount
end

function Queue.canStart(state: State, config: Config): boolean
    local total, readyCount = Queue.counts(state)
    if total < config.MinPlayers then
        return false
    end
    if config.RequireAllReady then
        return readyCount == total
    end
    return readyCount >= config.MinPlayers
end

return Queue
