--!strict
-- Pure daily-streak maths. The day belongs to the server, the cycle is data, and a
-- claim happens at most once a day. No Roblox API.

local Streak = {}

export type State = {
    Day: number?,
    Streak: number,
}

export type Options = {
    Cycle: { number },
}

export type Result = {
    Claimable: boolean,
    Reason: string?,
    Streak: number,
    Index: number,
    Coins: number,
}

local function wholeDay(value: any): number
    if type(value) ~= "number" or value ~= value or value % 1 ~= 0 or value <= 0 then
        error("the day must be a positive whole number", 3)
    end
    return value
end

local function cycleOf(options: any): { number }
    local cycle = if type(options) == "table" then options.Cycle else nil
    if type(cycle) ~= "table" or #cycle == 0 then
        error("a reward cycle needs at least one entry", 2)
    end
    for index, coins in ipairs(cycle) do
        if type(coins) ~= "number" or coins ~= coins or coins < 0 then
            error(`cycle entry #{index} must be a non-negative number`, 2)
        end
    end
    return cycle
end

function Streak.evaluate(state: State, today: number, options: Options): Result
    local day = wholeDay(today)
    local cycle = cycleOf(options)

    local last: number? = state.Day
    local streak = if type(state.Streak) == "number" and state.Streak > 0 then math.floor(state.Streak) else 0

    if last ~= nil and last == day then
        return {
            Claimable = false,
            Reason = "already claimed today",
            Streak = streak,
            Index = if streak > 0 then ((streak - 1) % #cycle) + 1 else 1,
            Coins = 0,
        }
    end

    -- Yesterday continues the streak; anything else starts a new one.
    local continues = last ~= nil and day - last == 1
    local nextStreak = if continues then streak + 1 else 1
    local index = ((nextStreak - 1) % #cycle) + 1

    return {
        Claimable = true,
        Streak = nextStreak,
        Index = index,
        Coins = cycle[index],
    }
end

return Streak
