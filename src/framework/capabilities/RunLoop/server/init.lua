--!strict
-- RunLoop (server): listens for Humanoid.Died, sends run summary, and handles Restart.

local Players = game:GetService("Players")

local RunLoop = { Id = "RunLoop" }
local DEFINITION = { Folder = "RunLoop", Events = { "Ended", "Restart" }, Functions = {} }

function RunLoop.Init(ctx: any): any
    local remotes = ctx.Remotes.server(DEFINITION)
    local endedEvent = remotes.Ended :: RemoteEvent
    local restartEvent = remotes.Restart :: RemoteEvent

    return {
        endedEvent = endedEvent,
        restartEvent = restartEvent,
        runStartedAt = {} :: { [Player]: number },
        runKills = {} :: { [Player]: number },
        runCoins = {} :: { [Player]: number },
        deadPlayers = {} :: { [Player]: boolean },
        connections = {} :: { RBXScriptConnection },
    }
end

function RunLoop.Start(ctx: any, api: any)
    local enemies = ctx.get("Enemies")
    local economy = ctx.get("Economy")
    local progress = ctx.get("Progress")

    local function resetPlayerRun(player: Player)
        api.deadPlayers[player] = nil
        api.runStartedAt[player] = os.clock()
        api.runKills[player] = 0
        api.runCoins[player] = 0
    end

    local function hookCharacter(player: Player, character: Model)
        local humanoid = character:WaitForChild("Humanoid", 5)
        if not humanoid or not humanoid:IsA("Humanoid") then
            return
        end
        if not api.runStartedAt[player] then
            resetPlayerRun(player)
        end
        local diedConn = humanoid.Died:Connect(function()
            if api.deadPlayers[player] then
                return
            end
            api.deadPlayers[player] = true
            local wave = if enemies then math.max(1, enemies.currentWave()) else 1
            local kills = api.runKills[player] or (if progress then progress.get(player, "enemies_killed") else 0)
            local coins = api.runCoins[player] or (if economy then economy.get(player) else 0)
            local durationSeconds = math.max(0, os.clock() - (api.runStartedAt[player] or os.clock()))
            api.endedEvent:FireClient(player, {
                wave = wave,
                kills = kills,
                coins = coins,
                durationSeconds = durationSeconds,
            })
        end)
        table.insert(api.connections, diedConn)
    end

    local function watchPlayer(player: Player)
        resetPlayerRun(player)
        if player.Character then
            hookCharacter(player, player.Character)
        end
        local charConn = player.CharacterAdded:Connect(function(character: Model)
            hookCharacter(player, character)
        end)
        table.insert(api.connections, charConn)
    end

    for _, player in ipairs(Players:GetPlayers()) do
        watchPlayer(player)
    end

    table.insert(api.connections, Players.PlayerAdded:Connect(watchPlayer))

    if enemies and enemies.killed then
        enemies.killed:connect(function(attacker: Player?, _reward: number)
            if attacker then
                api.runKills[attacker] = (api.runKills[attacker] or 0) + 1
            end
        end)
    end

    if economy and economy.changed then
        economy.changed:connect(function(player: Player, _balance: number, delta: number)
            if delta > 0 then
                api.runCoins[player] = (api.runCoins[player] or 0) + delta
            end
        end)
    end

    table.insert(
        api.connections,
        api.restartEvent.OnServerEvent:Connect(function(player: Player)
            if not api.deadPlayers[player] then
                return
            end
            resetPlayerRun(player)
            if enemies and type(enemies.resetWaves) == "function" then
                enemies.resetWaves()
            end
            player:LoadCharacter()
        end)
    )

    if ctx.Players then
        ctx.Players.leaving:connect(function(player: Player)
            api.deadPlayers[player] = nil
            api.runStartedAt[player] = nil
            api.runKills[player] = nil
            api.runCoins[player] = nil
        end)
    end
end

function RunLoop.Destroy(_ctx: any, api: any)
    for _, conn in ipairs(api.connections) do
        conn:Disconnect()
    end
    table.clear(api.connections)
    table.clear(api.deadPlayers)
    table.clear(api.runStartedAt)
    table.clear(api.runKills)
    table.clear(api.runCoins)
end

return RunLoop
