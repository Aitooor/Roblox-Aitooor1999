--!strict
-- Streak: pure dopamine combo streak & Fever multiplier logic.

local StreakTiers = require("./StreakTiers")

export type Tier = StreakTiers.Tier
export type Config = StreakTiers.Config
export type State = StreakTiers.State

local EMPTY_STATE: State = {
    Count = 0,
    LastHitAt = 0,
    ExpiresAt = 0,
}

local Streak = {}

function Streak.normalise(config: any): Config
    return StreakTiers.normalise(config)
end

function Streak.createState(): State
    return {
        Count = EMPTY_STATE.Count,
        LastHitAt = EMPTY_STATE.LastHitAt,
        ExpiresAt = EMPTY_STATE.ExpiresAt,
    }
end

function Streak.tick(state: State, _config: Config, now: number): State
    if state.Count <= 0 then
        return state
    end
    if now >= state.ExpiresAt then
        return Streak.createState()
    end
    return state
end

function Streak.hit(state: State, config: Config, now: number, amount: number?): State
    local active = Streak.tick(state, config, now)
    local delta = if type(amount) == "number" then math.max(0, math.floor(amount)) else 1
    if delta == 0 then
        return active
    end
    return {
        Count = active.Count + delta,
        LastHitAt = now,
        ExpiresAt = now + config.WindowSeconds,
    }
end

function Streak.tier(state: State, config: Config): Tier
    local chosen = config.Tiers[1]
    for _, entry in ipairs(config.Tiers) do
        if state.Count >= entry.MinCount then
            chosen = entry
        end
    end
    return chosen
end

function Streak.multiplier(state: State, config: Config): number
    if state.Count <= 0 then
        return 1
    end
    return Streak.tier(state, config).Multiplier
end

function Streak.isFever(state: State, config: Config): boolean
    if state.Count <= 0 then
        return false
    end
    local currentTier = Streak.tier(state, config)
    return state.Count >= config.FeverThreshold or currentTier.Fever == true
end

function Streak.progress(state: State, config: Config, now: number): number
    if state.Count <= 0 or config.WindowSeconds <= 0 then
        return 0
    end
    local remaining = state.ExpiresAt - now
    if remaining <= 0 then
        return 0
    end
    return math.clamp(remaining / config.WindowSeconds, 0, 1)
end

return Streak
