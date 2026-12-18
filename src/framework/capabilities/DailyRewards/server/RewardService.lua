--!strict
-- Encapsulates daily reward state evaluation, client state publishing, and claim execution.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Streak = require(ReplicatedStorage.Framework.Capability.DailyRewards.Streak)

local DAY_SECONDS = 86400
local STREAK_COUNTER = "daily_streak"
local DAY_COUNTER = "daily_day"
local DEFAULT_CYCLE = { 10, 20, 30, 50, 75, 100, 200 }

local RewardService = {}

export type Dependencies = {
    persistence: any,
    economy: any,
    stateEvent: RemoteEvent,
    options: Streak.Options,
}

export type Service = {
    status: (player: Player) -> Streak.Result,
    push: (player: Player) -> (),
    claim: (player: Player) -> (boolean, string?, number),
}

function RewardService.resolveSettings(config: any): (Streak.Options, boolean)
    local settings: any = {}
    if type(config) == "table" and type(config.DailyRewards) == "table" then
        settings = config.DailyRewards
    end
    local options: Streak.Options = {
        Cycle = if type(settings.Cycle) == "table" then settings.Cycle else DEFAULT_CYCLE,
    }
    return options, settings.AutoClaim ~= false
end

local function today(): number
    return math.floor(os.time() / DAY_SECONDS)
end

function RewardService.new(deps: Dependencies): Service
    local persistence = deps.persistence
    local economy = deps.economy
    local stateEvent = deps.stateEvent
    local options = deps.options
    local sent: { [Player]: string } = {}

    local function stateOf(player: Player): Streak.State
        local stats = persistence.get(player).stats
        return { Day = stats[DAY_COUNTER], Streak = stats[STREAK_COUNTER] or 0 }
    end

    local function status(player: Player): Streak.Result
        return Streak.evaluate(stateOf(player), today(), options)
    end

    local function push(player: Player)
        local result = status(player)
        -- The streak, the day of the cycle and whether it can be claimed: the screen shows exactly
        -- this, and never works out for itself whether today is claimable.
        local signature = `{result.Streak}:{result.Index}:{result.Claimable}`
        if sent[player] == signature then
            return
        end
        sent[player] = signature
        stateEvent:FireClient(player, {
            Streak = result.Streak,
            Day = result.Index,
            Cycle = #options.Cycle,
            Coins = result.Coins,
            Claimable = result.Claimable,
            Reason = result.Reason,
        })
    end

    local function claim(player: Player): (boolean, string?, number)
        local result = status(player)
        if not result.Claimable then
            return false, result.Reason, 0
        end

        -- The day is recorded before the coins are paid: a crash mid-claim may cost
        -- one reward, but the same day can never be paid twice.
        persistence.setCounter(player, DAY_COUNTER, today())
        persistence.setCounter(player, STREAK_COUNTER, result.Streak)
        economy.add(player, result.Coins, "daily")
        push(player)
        return true, nil, result.Coins
    end

    return {
        status = status,
        push = push,
        claim = claim,
    }
end

return RewardService
