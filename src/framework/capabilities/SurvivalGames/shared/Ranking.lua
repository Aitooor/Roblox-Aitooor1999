--!strict
-- Pure win-condition evaluation and per-match leaderboard ranking.

local Session = require("./Session")

local Ranking = {}

export type RankRow = {
    rank: number,
    userId: number,
    name: string,
    alive: boolean,
    roundsSurvived: number,
    score: number,
}

export type FinishResult = {
    finished: boolean,
    reason: string?,
    winnerIds: { number },
}

function Ranking.checkFinish(state: Session.MatchState): FinishResult
    local alive = Session.aliveIds(state)
    if #alive == 0 then
        return { finished = true, reason = "eliminated", winnerIds = {} }
    end
    if state.initialCount >= 2 and #alive == 1 then
        return { finished = true, reason = "last_standing", winnerIds = alive }
    end
    if state.round >= state.targetRounds or #Session.remainingGames(state) == 0 then
        return { finished = true, reason = "survived_all", winnerIds = alive }
    end
    return { finished = false, reason = nil, winnerIds = {} }
end

function Ranking.build(state: Session.MatchState): { RankRow }
    local rows: { RankRow } = {}
    for _, entry in pairs(state.players) do
        table.insert(rows, {
            rank = 0,
            userId = entry.userId,
            name = entry.name,
            alive = entry.alive,
            roundsSurvived = entry.roundsSurvived,
            score = entry.score,
        })
    end
    table.sort(rows, function(a: RankRow, b: RankRow): boolean
        if a.alive ~= b.alive then
            return a.alive
        end
        if a.roundsSurvived ~= b.roundsSurvived then
            return a.roundsSurvived > b.roundsSurvived
        end
        if a.score ~= b.score then
            return a.score > b.score
        end
        return a.name < b.name
    end)
    for index, row in ipairs(rows) do
        row.rank = index
    end
    return rows
end

return Ranking
