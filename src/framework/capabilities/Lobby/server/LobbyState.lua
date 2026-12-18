--!strict
-- LobbyState: manages lobby queue phase, countdown, and match start transitions.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LobbyBroadcast = require(script.Parent.LobbyBroadcast)
local Queue = require(ReplicatedStorage.Framework.Capability.Lobby.Queue)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)

export type Phase = "Waiting" | "Countdown" | "InMatch"

export type State = {
    config: any,
    stateEvent: RemoteEvent,
    queue: any,
    matchStarted: any,
    phase: Phase,
    countdownRemaining: number,
}

local LobbyState = {}

function LobbyState.new(config: any, stateEvent: RemoteEvent): State
    return {
        config = config,
        stateEvent = stateEvent,
        queue = Queue.new(),
        matchStarted = Signal.new(),
        phase = "Waiting",
        countdownRemaining = 0,
    }
end

function LobbyState.startMatch(state: State)
    state.phase = "InMatch"
    state.countdownRemaining = 0
    LobbyBroadcast.send(state)
    state.matchStarted:fire(table.clone(state.queue.order))
end

function LobbyState.evaluateQueue(state: State)
    if state.phase == "InMatch" then
        return
    end
    if Queue.canStart(state.queue, state.config) then
        if state.phase == "Waiting" then
            if state.config.CountdownSeconds <= 0 then
                LobbyState.startMatch(state)
                return
            end
            state.phase = "Countdown"
            state.countdownRemaining = state.config.CountdownSeconds
        end
    elseif state.phase == "Countdown" then
        state.phase = "Waiting"
        state.countdownRemaining = 0
    end
    LobbyBroadcast.send(state)
end

function LobbyState.reset(state: State)
    state.phase = "Waiting"
    state.countdownRemaining = 0
    for _, player in ipairs(Players:GetPlayers()) do
        if state.queue.players[player.UserId] == nil then
            Queue.addPlayer(state.queue, player.UserId, state.config.MaxPlayers)
        else
            Queue.setReady(state.queue, player.UserId, false)
        end
    end
    LobbyBroadcast.send(state)
end

function LobbyState.tick(state: State, dt: number)
    if state.phase ~= "Countdown" then
        return
    end
    state.countdownRemaining -= dt
    if state.countdownRemaining <= 0 then
        LobbyState.startMatch(state)
    else
        LobbyBroadcast.send(state)
    end
end

return LobbyState
