--!strict
-- Effects: pure status effect state transitions, DoT ticks, and stat multipliers.

local EffectPresets = require("./EffectPresets")
local EffectQueries = require("./EffectQueries")
local EffectTypes = require("./EffectTypes")

export type EffectSpec = EffectTypes.EffectSpec
export type Config = EffectTypes.Config
export type ActiveEffect = EffectTypes.ActiveEffect
export type State = EffectTypes.State
export type DotTick = EffectTypes.DotTick
export type SnapshotEntry = EffectTypes.SnapshotEntry

local Effects = {}

Effects.normalise = EffectPresets.normalise
Effects.active = EffectQueries.active
Effects.has = EffectQueries.has
Effects.multiplier = EffectQueries.multiplier
Effects.snapshot = EffectQueries.snapshot

function Effects.createState(): State
    return {}
end

function Effects.apply(
    state: State,
    config: Config,
    effectId: string,
    now: number,
    durationOverride: number?,
    stacks: number?
): State
    local spec = config.Effects[effectId]
    if not spec then
        return state
    end
    local dur = if type(durationOverride) == "number" and durationOverride > 0 then durationOverride else spec.Duration
    local delta = if type(stacks) == "number" then math.max(1, math.floor(stacks)) else 1
    local existing = state[effectId]
    local live = existing ~= nil and existing.ExpiresAt > now
    local nextStacks = math.clamp(if live then (existing :: ActiveEffect).Stacks + delta else delta, 1, spec.MaxStacks)
    local nextTick = if live
        then (existing :: ActiveEffect).NextTickAt
        elseif spec.DotDamage > 0 then now + spec.DotInterval
        else 0
    local nextState = table.clone(state)
    nextState[effectId] = {
        Id = effectId,
        Stacks = nextStacks,
        AppliedAt = if live then (existing :: ActiveEffect).AppliedAt else now,
        ExpiresAt = now + dur,
        Duration = dur,
        NextTickAt = nextTick,
    }
    return nextState
end

function Effects.remove(state: State, effectId: string): State
    if not state[effectId] then
        return state
    end
    local nextState = table.clone(state)
    nextState[effectId] = nil
    return nextState
end

function Effects.tick(state: State, config: Config, now: number): (State, { string }, { DotTick })
    local nextState: State = {}
    local expired: { string } = {}
    local ticks: { DotTick } = {}
    for id, entry in pairs(state) do
        local spec = config.Effects[id]
        local nextTickAt = entry.NextTickAt
        if spec and spec.DotDamage > 0 and nextTickAt > 0 then
            local step = math.max(0.05, spec.DotInterval)
            while nextTickAt <= now and nextTickAt <= entry.ExpiresAt do
                table.insert(ticks, { Id = id, Damage = spec.DotDamage * entry.Stacks, Stacks = entry.Stacks })
                nextTickAt += step
            end
        end
        if now >= entry.ExpiresAt then
            table.insert(expired, id)
        elseif nextTickAt ~= entry.NextTickAt then
            local updated = table.clone(entry)
            updated.NextTickAt = nextTickAt
            nextState[id] = updated
        else
            nextState[id] = entry
        end
    end
    return nextState, expired, ticks
end

return Effects
