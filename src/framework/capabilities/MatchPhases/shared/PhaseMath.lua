--!strict
-- Pure match phase transition state (no Roblox APIs).

local PhaseMath = {}

export type State = {
    phase: string,
    deadline: number,
    round: number,
}

function PhaseMath.new(initialPhase: string): State
    return {
        phase = initialPhase,
        deadline = 0,
        round = 0,
    }
end

function PhaseMath.transition(state: State, nextPhase: string, now: number, durationSeconds: number?): State
    return {
        phase = nextPhase,
        deadline = if durationSeconds and durationSeconds > 0 then now + durationSeconds else 0,
        round = state.round,
    }
end

function PhaseMath.nextRound(state: State): State
    return {
        phase = state.phase,
        deadline = state.deadline,
        round = state.round + 1,
    }
end

function PhaseMath.isExpired(state: State, now: number): boolean
    return state.deadline > 0 and now >= state.deadline
end

return PhaseMath
