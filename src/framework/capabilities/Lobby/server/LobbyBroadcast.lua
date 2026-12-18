--!strict
-- LobbyBroadcast: builds per-player lobby state payloads and broadcasts to clients.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Queue = require(ReplicatedStorage.Framework.Capability.Lobby.Queue)

local LobbyBroadcast = {}

local function payloadFor(state: any, player: Player): { [string]: any }
    local total, readyCount = Queue.counts(state.queue)
    return {
        phase = state.phase,
        playerCount = total,
        readyCount = readyCount,
        minPlayers = state.config.MinPlayers,
        maxPlayers = state.config.MaxPlayers,
        countdown = math.max(0, math.ceil(state.countdownRemaining)),
        ready = state.queue.players[player.UserId] == true,
    }
end

function LobbyBroadcast.send(state: any)
    for _, player in ipairs(Players:GetPlayers()) do
        state.stateEvent:FireClient(player, payloadFor(state, player))
    end
end

return LobbyBroadcast
