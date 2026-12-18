--!strict
-- Player spawn teleportation and cleanup bindings for Obby.

local Players = game:GetService("Players")

local PlayerLifecycle = {}

function PlayerLifecycle.bind(onSpawn: (Player) -> (), onRemoving: (Player) -> ())
    local function bindCharacter(player: Player)
        player.CharacterAdded:Connect(function()
            task.wait(0.1)
            onSpawn(player)
        end)
        if player.Character then
            task.spawn(function()
                task.wait(0.1)
                onSpawn(player)
            end)
        end
    end

    Players.PlayerAdded:Connect(bindCharacter)
    for _, player in ipairs(Players:GetPlayers()) do
        bindCharacter(player)
    end

    Players.PlayerRemoving:Connect(onRemoving)
end

return PlayerLifecycle
