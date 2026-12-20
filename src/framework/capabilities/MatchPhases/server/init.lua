--!strict
-- MatchPhases (server): authoritative match phase state and change signal.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PhaseMath = require(ReplicatedStorage.Framework.Capability.MatchPhases.PhaseMath)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)

local MatchPhases = { Id = "MatchPhases" }
local DEFINITION = { Folder = "MatchPhases", Events = { "PhaseChanged" }, Functions = {} }

function MatchPhases.Init(ctx: any): any
    local remotes = ctx.Remotes.server(DEFINITION)
    local event = remotes.PhaseChanged :: RemoteEvent
    local cfg = if type(ctx.Config) == "table" and type(ctx.Config.MatchPhases) == "table"
        then ctx.Config.MatchPhases
        else {}
    local initial = if type(cfg.InitialPhase) == "string" then cfg.InitialPhase else "Lobby"
    local state = PhaseMath.new(initial)
    local changed = Signal.new()

    local function setPhase(nextPhase: string, durationSeconds: number?, now: number?): number
        local stamp = now or workspace:GetServerTimeNow()
        state = PhaseMath.transition(state, nextPhase, stamp, durationSeconds)
        changed:fire(state.phase, state.deadline, state.round)
        event:FireAllClients(state.phase, state.deadline, state.round)
        return state.deadline
    end

    local function advanceRound(): number
        state = PhaseMath.nextRound(state)
        return state.round
    end

    return {
        changed = changed,
        phase = function(): string
            return state.phase
        end,
        deadline = function(): number
            return state.deadline
        end,
        round = function(): number
            return state.round
        end,
        setPhase = setPhase,
        advanceRound = advanceRound,
        isExpired = function(now: number?): boolean
            return PhaseMath.isExpired(state, now or workspace:GetServerTimeNow())
        end,
    }
end

return MatchPhases
