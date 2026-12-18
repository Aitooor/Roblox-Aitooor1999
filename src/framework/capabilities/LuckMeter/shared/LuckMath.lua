--!strict
-- Normalisation, total multiplier calculation, and snapshot builder for LuckMeter.

local Types = require("./LuckTypes")

local LuckMath = {}

local function isActive(expiresAt: number?, now: number): boolean
    return expiresAt == nil or expiresAt > now
end

function LuckMath.normalise(config: any): Types.Config
    local raw = if type(config) == "table" and type(config.LuckMeter) == "table"
        then config.LuckMeter
        elseif type(config) == "table" then config
        else {}
    local base = if type(raw.BaseLuck) == "number" and raw.BaseLuck > 0 then raw.BaseLuck else 1
    local maxMult = if type(raw.MaxMultiplier) == "number" and raw.MaxMultiplier >= 1 then raw.MaxMultiplier else 25
    local label = if type(raw.DefaultSurgeLabel) == "string" and raw.DefaultSurgeLabel ~= ""
        then raw.DefaultSurgeLabel
        else "SUPER LUCK!"
    return {
        BaseLuck = base,
        MaxMultiplier = maxMult,
        DefaultSurgeLabel = label,
    }
end

function LuckMath.total(state: Types.LuckState, config: any, now: number): number
    local cfg = LuckMath.normalise(config)
    local personal = cfg.BaseLuck
    for _, entry in pairs(state.sources) do
        if isActive(entry.expiresAt, now) then
            personal += entry.bonus
        end
    end
    local surgeMult = if state.surge ~= nil and state.surge.expiresAt > now then state.surge.multiplier else 1
    return math.clamp(personal * surgeMult, 0, cfg.MaxMultiplier)
end

function LuckMath.snapshot(state: Types.LuckState, config: any, now: number): Types.Snapshot
    local cfg = LuckMath.normalise(config)
    local personal = cfg.BaseLuck
    local sources: { [string]: Types.SourceSnapshot } = {}
    for key, entry in pairs(state.sources) do
        if isActive(entry.expiresAt, now) then
            personal += entry.bonus
            sources[key] = {
                Bonus = entry.bonus,
                Remaining = if entry.expiresAt ~= nil then math.max(0, entry.expiresAt - now) else nil,
            }
        end
    end
    local surge = state.surge
    local surgeActive = surge ~= nil and surge.expiresAt > now
    local surgeMult = if surgeActive and surge then surge.multiplier else 1
    local surgeRem = if surgeActive and surge then math.max(0, surge.expiresAt - now) else 0
    local surgeLabel = if surgeActive and surge then (surge.label or cfg.DefaultSurgeLabel) else nil
    return {
        Total = math.clamp(personal * surgeMult, 0, cfg.MaxMultiplier),
        Personal = personal,
        SurgeActive = surgeActive,
        SurgeMultiplier = surgeMult,
        SurgeRemaining = surgeRem,
        SurgeLabel = surgeLabel,
        MaxMultiplier = cfg.MaxMultiplier,
        Sources = sources,
    }
end

return LuckMath
