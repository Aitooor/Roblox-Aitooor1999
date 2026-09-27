--!strict
-- Wraps Roblox's Players service into framework signals, so capabilities do not
-- each wire their own PlayerAdded/PlayerRemoving/CharacterAdded connections.

local PlayersService = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Framework.Core.Signal)

local Players = {}

export type PlayerSignals = {
    joined: Signal.Signal,
    leaving: Signal.Signal,
    respawned: Signal.Signal,
}

local signals: PlayerSignals = {
    joined = Signal.new(),
    leaving = Signal.new(),
    respawned = Signal.new(),
}

function Players.players(): PlayerSignals
    return signals
end

function Players.start()
    PlayersService.PlayerAdded:Connect(function(player)
        signals.joined:fire(player)
        player.CharacterAdded:Connect(function(character)
            signals.respawned:fire(player, character)
        end)
        if player.Character then
            signals.respawned:fire(player, player.Character)
        end
    end)

    PlayersService.PlayerRemoving:Connect(function(player)
        signals.leaving:fire(player)
    end)

    for _, player in ipairs(PlayersService:GetPlayers()) do
        signals.joined:fire(player)
        if player.Character then
            signals.respawned:fire(player, player.Character)
        end
    end
end

return Players
