--!strict
-- EffectQueries: pure read/aggregation helpers for active status effects.

local EffectTypes = require("./EffectTypes")

type ActiveEffect = EffectTypes.ActiveEffect
type Config = EffectTypes.Config
type SnapshotEntry = EffectTypes.SnapshotEntry
type State = EffectTypes.State

local EffectQueries = {}

function EffectQueries.active(state: State, now: number): { ActiveEffect }
    local list: { ActiveEffect } = {}
    for _, entry in pairs(state) do
        if entry.ExpiresAt > now then
            table.insert(list, entry)
        end
    end
    table.sort(list, function(a: ActiveEffect, b: ActiveEffect): boolean
        if a.AppliedAt ~= b.AppliedAt then
            return a.AppliedAt < b.AppliedAt
        end
        return a.Id < b.Id
    end)
    return list
end

function EffectQueries.has(state: State, effectId: string, now: number): boolean
    local entry = state[effectId]
    return entry ~= nil and entry.ExpiresAt > now
end

function EffectQueries.multiplier(state: State, config: Config, statKey: string, now: number): number
    local total = 1
    for id, entry in pairs(state) do
        if entry.ExpiresAt > now then
            local spec = config.Effects[id]
            local perStack = if spec then spec.Stats[statKey] else nil
            if type(perStack) == "number" then
                total *= math.max(0, 1 + (perStack - 1) * entry.Stacks)
            end
        end
    end
    return total
end

function EffectQueries.snapshot(state: State, config: Config, now: number): { SnapshotEntry }
    local out: { SnapshotEntry } = {}
    for _, entry in ipairs(EffectQueries.active(state, now)) do
        local spec = config.Effects[entry.Id]
        if spec then
            table.insert(out, {
                Id = entry.Id,
                Title = spec.Title,
                Icon = spec.Icon,
                Kind = spec.Kind,
                Stacks = entry.Stacks,
                Duration = entry.Duration,
                Remaining = math.max(0, entry.ExpiresAt - now),
                ExpiresAt = entry.ExpiresAt,
                Color = spec.Color,
            })
        end
    end
    return out
end

return EffectQueries
