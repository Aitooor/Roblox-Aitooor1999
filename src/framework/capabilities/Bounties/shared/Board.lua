--!strict
-- Bounties: pure wanted-level state (escalation, claim, reset, ranking).

local BoardMath = require("./BoardMath")
local Types = require("./BoardTypes")

export type Config = Types.Config
export type State = Types.State
export type KillResult = Types.KillResult
export type Row = Types.Row
export type Snapshot = Types.Snapshot

local Board = {}

function Board.normalise(config: any): Config
    local raw: any = if type(config) == "table" and type(config.Bounties) == "table" then config.Bounties else {}
    local base = BoardMath.num(raw.BaseBounty, 50, 0)
    local max = math.max(base, BoardMath.num(raw.MaxBounty, 2500, 0))
    return {
        BaseBounty = base,
        PerKillStep = BoardMath.num(raw.PerKillStep, 25, 0),
        MaxBounty = max,
        ClaimShare = math.min(1, BoardMath.num(raw.ClaimShare, 1.0, 0)),
    }
end

function Board.createState(): State
    return { bounties = {}, names = {} }
end

function Board.bountyOf(state: State, playerId: string): number
    return state.bounties[playerId] or 0
end

function Board.recordKill(
    state: State,
    config: Config,
    killerId: string,
    killerName: string,
    victimId: string
): KillResult
    local claimed = 0
    if victimId ~= killerId then
        claimed = BoardMath.payout(Board.bountyOf(state, victimId), config.ClaimShare)
        state.bounties[victimId] = nil
    end
    local current = Board.bountyOf(state, killerId)
    local new = BoardMath.escalate(current, config.BaseBounty, config.PerKillStep, config.MaxBounty)
    state.bounties[killerId] = new
    state.names[killerId] = killerName
    return { NewBounty = new, ClaimedCoins = claimed }
end

function Board.topWanted(state: State, limit: number?): { Row }
    local rows: { Row } = {}
    for id, bounty in state.bounties do
        table.insert(rows, { PlayerId = id, Name = state.names[id] or id, Bounty = bounty })
    end
    table.sort(rows, function(a: Row, b: Row): boolean
        if a.Bounty ~= b.Bounty then
            return a.Bounty > b.Bounty
        end
        return a.PlayerId < b.PlayerId
    end)
    local cap = limit or #rows
    while #rows > cap do
        table.remove(rows)
    end
    return rows
end

function Board.snapshot(state: State, config: Config): Snapshot
    return { Top = Board.topWanted(state, 10), Config = config }
end

return Board
