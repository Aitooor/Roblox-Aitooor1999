--!strict
-- Lobby (server): manages ready-up queue, countdown, and matchStarted Signal.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LobbyEvents = require(script.LobbyEvents)
local LobbyState = require(script.LobbyState)
local Queue = require(ReplicatedStorage.Framework.Capability.Lobby.Queue)

local Lobby = { Id = "Lobby" }
local DEFINITION = { Folder = "Lobby", Events = { "State", "Ready" }, Functions = {} }

export type Phase = LobbyState.Phase

local TICK_SECONDS = 0.25

function Lobby.Init(ctx: any): any
    local config = Queue.resolve(ctx.Config)
    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local readyEvent = remotes.Ready :: RemoteEvent

    local state = LobbyState.new(config, stateEvent)
    local connections = LobbyEvents.connect(state, readyEvent)

    return {
        matchStarted = state.matchStarted,
        running = true,
        connections = connections,
        getPhase = function(): Phase
            return state.phase
        end,
        resetLobby = function()
            LobbyState.reset(state)
        end,
        tick = function(dt: number)
            LobbyState.tick(state, dt)
        end,
    }
end

function Lobby.Start(_ctx: any, api: any)
    task.spawn(function()
        while api.running do
            task.wait(TICK_SECONDS)
            if api.running then
                api.tick(TICK_SECONDS)
            end
        end
    end)
end

function Lobby.Destroy(_ctx: any, api: any)
    api.running = false
    for _, conn in ipairs(api.connections) do
        conn:Disconnect()
    end
    api.connections = {}
end

return Lobby
