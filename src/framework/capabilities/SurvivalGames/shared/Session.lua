--!strict
-- Pure non-repeating multi-round survival match state machine (no Roblox APIs).

local Types = require("./SessionTypes")

local Session = {}

export type PlayerState = Types.PlayerState
export type MatchState = Types.MatchState

function Session.new(
    gameIds: { string },
    targetRounds: number,
    entrants: { { userId: number, name: string } }
): MatchState
    local players: { [number]: PlayerState } = {}
    local count = 0
    for _, entry in ipairs(entrants) do
        if not players[entry.userId] then
            players[entry.userId] = {
                userId = entry.userId,
                name = entry.name,
                alive = true,
                roundsSurvived = 0,
                score = 0,
                eliminatedRound = nil,
            }
            count += 1
        end
    end
    return {
        allGames = table.clone(gameIds),
        usedGames = {},
        currentGame = nil,
        round = 0,
        targetRounds = math.min(math.max(1, targetRounds), math.max(1, #gameIds)),
        initialCount = count,
        players = players,
    }
end

function Session.remainingGames(state: MatchState): { string }
    local out: { string } = {}
    for _, id in ipairs(state.allGames) do
        if not state.usedGames[id] then
            table.insert(out, id)
        end
    end
    return out
end

function Session.pickGame(state: MatchState, gameId: string): boolean
    if state.usedGames[gameId] or not table.find(state.allGames, gameId) then
        return false
    end
    state.usedGames[gameId] = true
    state.currentGame = gameId
    state.round += 1
    return true
end

function Session.recordOutcome(state: MatchState, userId: number, survived: boolean, bonusScore: number): boolean
    local entry = state.players[userId]
    if not entry or not entry.alive then
        return false
    end
    if survived then
        entry.roundsSurvived += 1
        entry.score += math.max(0, bonusScore)
    else
        entry.alive = false
        entry.eliminatedRound = state.round
        entry.score += math.max(0, math.floor(bonusScore * 0.25))
    end
    return true
end

function Session.aliveIds(state: MatchState): { number }
    local ids: { number } = {}
    for userId, entry in pairs(state.players) do
        if entry.alive then
            table.insert(ids, userId)
        end
    end
    table.sort(ids)
    return ids
end

return Session
