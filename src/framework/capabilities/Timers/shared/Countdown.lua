--!strict
-- Pure countdown model. No Roblox API, so "does it expire once or on every tick?" is a
-- question a test answers rather than a bug a round discovers.

local Countdown = {}

export type State = {
    Remaining: number,
    Running: boolean,
}

local function positive(value: any, label: string): number
    if type(value) ~= "number" or value ~= value or value <= 0 then
        error(`{label} must be a positive number`, 3)
    end
    return value
end

function Countdown.start(seconds: number): State
    return { Remaining = positive(seconds, "the length"), Running = true }
end

-- Returns the new clock and whether this tick is the one that reached zero.
function Countdown.tick(state: State, seconds: number): (State, boolean)
    if type(seconds) ~= "number" or seconds ~= seconds or seconds < 0 then
        error("a tick must be a non-negative number", 3)
    end
    if not state.Running then
        return state, false
    end

    local remaining = state.Remaining - seconds
    if remaining > 0 then
        return { Remaining = remaining, Running = true }, false
    end
    -- Clamped at zero, and spent: a tick past the end must not expire again.
    return { Remaining = 0, Running = false }, true
end

function Countdown.remaining(state: State): number
    return state.Remaining
end

return Countdown
