--!strict
-- Pure Lobby ready-up queue state transitions and readiness evaluation.

local QueueConfig = require("./QueueConfig")

export type State = {
    players: { [number]: boolean },
    order: { number },
}

local QueueState = {}

function QueueState.new(): State
    return {
        players = {},
        order = {},
    }
end

function QueueState.addPlayer(state: State, userId: number, maxPlayers: number?): boolean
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

function QueueState.removePlayer(state: State, userId: number): boolean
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

function QueueState.setReady(state: State, userId: number, ready: boolean): boolean
    if state.players[userId] == nil then
        return false
    end
    state.players[userId] = ready
    return true
end

function QueueState.counts(state: State): (number, number)
    local total = #state.order
    local readyCount = 0
    for _, id in ipairs(state.order) do
        if state.players[id] then
            readyCount += 1
        end
    end
    return total, readyCount
end

function QueueState.canStart(state: State, config: QueueConfig.Config): boolean
    local total, readyCount = QueueState.counts(state)
    if total < config.MinPlayers then
        return false
    end
    if config.RequireAllReady then
        return readyCount == total
    end
    return readyCount >= config.MinPlayers
end

return QueueState
