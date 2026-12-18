--!strict
-- Character death and restart listeners for RunLoop.

local Players = game:GetService("Players")

local RunTracker = require(script.Parent.RunTracker)

local CharacterWatcher = {}

local function hookCharacter(api: any, player: Player, character: Model, enemies: any, economy: any, progress: any)
    local humanoid = character:WaitForChild("Humanoid", 5)
    if not humanoid or not humanoid:IsA("Humanoid") then
        return
    end
    if not api.runStartedAt[player] then
        RunTracker.reset(api, player)
    end
    local diedConn = humanoid.Died:Connect(function()
        if api.deadPlayers[player] then
            return
        end
        api.deadPlayers[player] = true
        local summary = RunTracker.buildSummary(api, player, enemies, economy, progress)
        api.endedEvent:FireClient(player, summary)
    end)
    table.insert(api.connections, diedConn)
end

function CharacterWatcher.bindPlayers(api: any, enemies: any, economy: any, progress: any)
    local function watchPlayer(player: Player)
        RunTracker.reset(api, player)
        if player.Character then
            hookCharacter(api, player, player.Character, enemies, economy, progress)
        end
        local charConn = player.CharacterAdded:Connect(function(character: Model)
            hookCharacter(api, player, character, enemies, economy, progress)
        end)
        table.insert(api.connections, charConn)
    end

    for _, player in ipairs(Players:GetPlayers()) do
        watchPlayer(player)
    end

    table.insert(api.connections, Players.PlayerAdded:Connect(watchPlayer))
end

function CharacterWatcher.bindRestart(api: any, enemies: any)
    table.insert(
        api.connections,
        api.restartEvent.OnServerEvent:Connect(function(player: Player)
            if not api.deadPlayers[player] then
                return
            end
            RunTracker.reset(api, player)
            if enemies and type(enemies.resetWaves) == "function" then
                enemies.resetWaves()
            end
            player:LoadCharacter()
        end)
    )
end

return CharacterWatcher
