--!strict
-- RunLoop (server): listens for Humanoid.Died, sends run summary, and handles Restart.

local RunTracker = require(script.RunTracker)
local CharacterWatcher = require(script.CharacterWatcher)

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

    CharacterWatcher.bindPlayers(api, enemies, economy, progress)
    CharacterWatcher.bindRestart(api, enemies)

    if enemies and enemies.killed then
        enemies.killed:connect(function(attacker: Player?, _reward: number)
            RunTracker.recordKill(api, attacker)
        end)
    end

    if economy and economy.changed then
        economy.changed:connect(function(player: Player, _balance: number, delta: number)
            RunTracker.recordCoins(api, player, delta)
        end)
    end

    if ctx.Players then
        ctx.Players.leaving:connect(function(player: Player)
            RunTracker.clear(api, player)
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
