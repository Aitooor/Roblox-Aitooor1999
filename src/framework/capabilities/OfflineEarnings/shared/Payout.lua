--!strict
-- OfflineEarnings: pure payout math. Elapsed time is clamped to the cap, so leaving a game for a
-- month pays the same as leaving it for the maximum.

local Types = require("./PayoutTypes")

export type Config = Types.Config
export type Result = Types.Result

local Payout = {}

local function number(value: any, default: number, minimum: number): number
    if type(value) ~= "number" or value ~= value or value < minimum then
        return default
    end
    return value
end

function Payout.normalise(config: any): Config
    local source: { [string]: any } = if type(config) == "table" then config else {}
    return {
        RatePerMinute = number(source.RatePerMinute, 10, 0),
        MinOfflineSeconds = number(source.MinOfflineSeconds, 60, 0),
        MaxOfflineSeconds = number(source.MaxOfflineSeconds, 28800, 0),
        VipMultiplier = number(source.VipMultiplier, 2.0, 0),
    }
end

function Payout.calculate(
    config: any,
    lastSeenAt: number,
    now: number,
    rateMultiplier: number?,
    isVip: boolean?
): Result
    local cfg = Payout.normalise(config)
    local elapsed = math.clamp(now - lastSeenAt, 0, cfg.MaxOfflineSeconds)
    local multiplier = number(rateMultiplier, 1, 0)
    if isVip then
        multiplier *= cfg.VipMultiplier
    end
    local base = math.floor(elapsed / 60 * cfg.RatePerMinute)
    local eligible = now - lastSeenAt >= cfg.MinOfflineSeconds and base > 0
    return {
        Eligible = eligible,
        ElapsedSeconds = elapsed,
        Coins = if eligible then math.floor(base * multiplier) else 0,
        BaseCoins = if eligible then base else 0,
        Multiplier = multiplier,
    }
end

function Payout.formatDuration(seconds: number): string
    local total = math.max(0, math.floor(seconds))
    local hours = total // 3600
    local minutes = (total % 3600) // 60
    if hours > 0 then
        return `{hours}h {minutes}m`
    elseif minutes > 0 then
        return `{minutes}m`
    end
    return `{total}s`
end

return Payout
