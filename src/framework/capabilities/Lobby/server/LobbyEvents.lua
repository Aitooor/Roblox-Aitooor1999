--!strict
-- LobbyEvents: wires player lifecycle and ready remote events to LobbyState.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LobbyBroadcast = require(script.Parent.LobbyBroadcast)
local LobbyState = require(script.Parent.LobbyState)
local Queue = require(ReplicatedStorage.Framework.Capability.Lobby.Queue)

local LobbyEvents = {}

function LobbyEvents.connect(state: LobbyState.State, readyEvent: RemoteEvent): { RBXScriptConnection }
    local connections: { RBXScriptConnection } = {}

    for _, player in ipairs(Players:GetPlayers()) do
        Queue.addPlayer(state.queue, player.UserId, state.config.MaxPlayers)
    end

    table.insert(
        connections,
        Players.PlayerAdded:Connect(function(player: Player)
            if state.phase ~= "InMatch" then
                Queue.addPlayer(state.queue, player.UserId, state.config.MaxPlayers)
            end
            LobbyBroadcast.send(state)
        end)
    )

    table.insert(
        connections,
        Players.PlayerRemoving:Connect(function(player: Player)
            Queue.removePlayer(state.queue, player.UserId)
            LobbyState.evaluateQueue(state)
        end)
    )

    table.insert(
        connections,
        readyEvent.OnServerEvent:Connect(function(player: Player, readyArg: any)
            if state.phase == "InMatch" then
                return
            end
            if state.queue.players[player.UserId] == nil then
                if not Queue.addPlayer(state.queue, player.UserId, state.config.MaxPlayers) then
                    return
                end
            end
            local nextReady = if type(readyArg) == "boolean"
                then readyArg
                else not (state.queue.players[player.UserId] == true)
            Queue.setReady(state.queue, player.UserId, nextReady)
            LobbyState.evaluateQueue(state)
        end)
    )

    return connections
end

return LobbyEvents
