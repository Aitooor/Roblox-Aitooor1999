--!strict
-- Per-player run state tracking and summary calculation for RunLoop.

local RunTracker = {}

export type RunSummary = {
    wave: number,
    kills: number,
    coins: number,
    durationSeconds: number,
}

function RunTracker.reset(api: any, player: Player)
    api.deadPlayers[player] = nil
    api.runStartedAt[player] = os.clock()
    api.runKills[player] = 0
    api.runCoins[player] = 0
end

function RunTracker.clear(api: any, player: Player)
    api.deadPlayers[player] = nil
    api.runStartedAt[player] = nil
    api.runKills[player] = nil
    api.runCoins[player] = nil
end

function RunTracker.recordKill(api: any, attacker: Player?)
    if attacker then
        api.runKills[attacker] = (api.runKills[attacker] or 0) + 1
    end
end

function RunTracker.recordCoins(api: any, player: Player, delta: number)
    if delta > 0 then
        api.runCoins[player] = (api.runCoins[player] or 0) + delta
    end
end

function RunTracker.buildSummary(api: any, player: Player, enemies: any, economy: any, progress: any): RunSummary
    local wave = if enemies then math.max(1, enemies.currentWave()) else 1
    local kills = api.runKills[player] or (if progress then progress.get(player, "enemies_killed") else 0)
    local coins = api.runCoins[player] or (if economy then economy.get(player) else 0)
    local durationSeconds = math.max(0, os.clock() - (api.runStartedAt[player] or os.clock()))
    return {
        wave = wave,
        kills = kills,
        coins = coins,
        durationSeconds = durationSeconds,
    }
end

return RunTracker
