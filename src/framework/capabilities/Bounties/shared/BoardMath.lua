--!strict
-- Pure helpers for Bounties: numeric config reading and bounty arithmetic.

local BoardMath = {}

function BoardMath.num(value: any, default: number, min: number): number
    if type(value) == "number" and value == value and value >= min then
        return value
    end
    return default
end

function BoardMath.escalate(current: number, base: number, step: number, max: number): number
    local start = if current > 0 then current else base
    return math.min(max, start + step)
end

function BoardMath.payout(bounty: number, share: number): number
    return math.floor(bounty * share)
end

return BoardMath
