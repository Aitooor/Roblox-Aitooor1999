--!strict
-- Pure luck state management, source stacking, surge, and expiration pruning.

local LuckMath = require("./LuckMath")
local Types = require("./LuckTypes")

export type Config = Types.Config
export type SourceEntry = Types.SourceEntry
export type SurgeState = Types.SurgeState
export type LuckState = Types.LuckState
export type Snapshot = Types.Snapshot

local Luck = {}

Luck.normalise = LuckMath.normalise
Luck.total = LuckMath.total
Luck.snapshot = LuckMath.snapshot

function Luck.createState(): LuckState
    return {
        sources = {} :: { [string]: SourceEntry },
        surge = nil,
    }
end

function Luck.setSource(state: LuckState, key: string, bonus: number, expiresAt: number?): LuckState
    if type(key) ~= "string" or key == "" then
        return state
    end
    if type(bonus) ~= "number" or bonus <= 0 then
        state.sources[key] = nil
    else
        state.sources[key] = { key = key, bonus = bonus, expiresAt = expiresAt }
    end
    return state
end

function Luck.setSurge(state: LuckState, multiplier: number, expiresAt: number, label: string?): LuckState
    if type(multiplier) ~= "number" or multiplier <= 1 or type(expiresAt) ~= "number" or expiresAt <= 0 then
        state.surge = nil
    else
        state.surge = { multiplier = multiplier, expiresAt = expiresAt, label = label }
    end
    return state
end

function Luck.tick(state: LuckState, now: number): (LuckState, boolean)
    local changed = false
    for key, entry in pairs(state.sources) do
        if entry.expiresAt ~= nil and entry.expiresAt <= now then
            state.sources[key] = nil
            changed = true
        end
    end
    if state.surge ~= nil and state.surge.expiresAt <= now then
        state.surge = nil
        changed = true
    end
    return state, changed
end

return Luck
