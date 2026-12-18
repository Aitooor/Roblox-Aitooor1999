--!strict
-- Pure prestige progression: next rung, affordability, multiplier, and rebirth plan.

local Ladder = require("./Ladder")
local Validation = require("./Validation")

local Progression = {}

export type Level = Ladder.Level

export type Next = {
    Index: number,
    Coins: number,
    Multiplier: number,
}

export type Plan = {
    Count: number,
    Resets: { string },
    Multiplier: number,
}

export type Result = {
    Ok: boolean,
    Reason: string?,
    Plan: Plan?,
}

function Progression.next(levels: { Level }, count: number): Next?
    local done = Validation.whole(count, "the rebirth count", 0)
    local level = levels[done + 1]
    if level == nil then
        return nil
    end
    return { Index = done + 1, Coins = level.Coins, Multiplier = level.Multiplier }
end

function Progression.available(levels: { Level }, count: number, coins: number): boolean
    local step = Progression.next(levels, count)
    if step == nil then
        return false
    end
    return Validation.whole(coins, "the coins", 0) >= step.Coins
end

function Progression.multiplier(levels: { Level }, count: number): number
    local done = Validation.whole(count, "the rebirth count", 0)
    local level = levels[done]
    if level == nil then
        return 1
    end
    return level.Multiplier
end

-- The decision, and nothing else: what a rebirth would do, or why it will not. Pure, so
-- "refused means nothing is reset" is a fact a test states.
function Progression.plan(levels: { Level }, resettable: { string }, count: number, coins: number): Result
    local step = Progression.next(levels, count)
    if step == nil then
        return { Ok = false, Reason = "no rebirth left" }
    end
    if not Progression.available(levels, count, coins) then
        return { Ok = false, Reason = "not enough coins" }
    end
    return {
        Ok = true,
        Plan = { Count = step.Index, Resets = resettable, Multiplier = step.Multiplier },
    }
end

return Progression
