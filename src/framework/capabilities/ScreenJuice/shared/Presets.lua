--!strict
-- Pure ScreenJuice preset resolution, combo pitch math, and pulse payload builder.

local PresetDefaults = require("./PresetDefaults")

export type JuicePreset = PresetDefaults.JuicePreset
export type JuiceConfig = PresetDefaults.JuiceConfig
export type JuicePulse = PresetDefaults.JuicePulse

local Presets = {}

Presets.DEFAULTS = PresetDefaults.PRESETS

local function num(raw: any, fallback: number, lo: number, hi: number): number
    if type(raw) == "number" then
        return math.clamp(raw, lo, hi)
    end
    return fallback
end

function Presets.normalise(config: any): JuiceConfig
    local raw = if type(config) == "table" and type(config.ScreenJuice) == "table" then config.ScreenJuice else {}
    local presets: { [string]: JuicePreset } = {}
    for key, def in pairs(PresetDefaults.PRESETS) do
        presets[key] = PresetDefaults.clonePreset(def)
    end
    if type(raw.Presets) == "table" then
        for key, override in pairs(raw.Presets) do
            if type(key) == "string" and type(override) == "table" then
                local base = presets[key] or PresetDefaults.PRESETS.hit
                presets[key] = PresetDefaults.mergePreset(override, base)
            end
        end
    end
    return {
        Enabled = if type(raw.Enabled) == "boolean" then raw.Enabled else true,
        Intensity = num(raw.Intensity, 1.0, 0, 2.0),
        MaxFovPunch = num(raw.MaxFovPunch, 20, 0, 30),
        MaxOpacity = num(raw.MaxOpacity, 0.65, 0, 1),
        BasePitch = num(raw.BasePitch, 1.0, 0.5, 2.0),
        PitchStep = num(raw.PitchStep, 0.06, 0, 0.5),
        MaxPitch = num(raw.MaxPitch, 1.75, 0.5, 3.0),
        Presets = presets,
    }
end

function Presets.presetOf(config: any, name: string): JuicePreset
    local cfg = Presets.normalise(config)
    local found = cfg.Presets[name] or cfg.Presets.hit or PresetDefaults.PRESETS.hit
    return PresetDefaults.clonePreset(found)
end

function Presets.comboPitch(streakCount: number, basePitch: number?, step: number?, maxPitch: number?): number
    local base = if type(basePitch) == "number" then math.clamp(basePitch, 0.5, 3.0) else 1.0
    local delta = if type(step) == "number" then math.max(0, step) else 0.06
    local cap = if type(maxPitch) == "number" then math.clamp(maxPitch, 0.5, 3.0) else 1.75
    local steps = math.max(0, streakCount - 1)
    return math.clamp(base + steps * delta, math.min(base, cap), cap)
end

function Presets.buildPulse(config: any, name: string, overrides: any?): JuicePulse
    local cfg = Presets.normalise(config)
    local base = cfg.Presets[name] or cfg.Presets.hit or PresetDefaults.PRESETS.hit
    local merged = PresetDefaults.mergePreset(overrides, base)

    local pitch = merged.pitch
    if type(overrides) == "table" and overrides.pitch == nil then
        local streak = overrides.streak or overrides.streakCount
        if type(streak) == "number" then
            pitch = Presets.comboPitch(streak, cfg.BasePitch, cfg.PitchStep, cfg.MaxPitch)
        end
    end

    return {
        enabled = cfg.Enabled,
        preset = name,
        color = merged.color,
        opacity = math.clamp(merged.opacity * cfg.Intensity, 0, cfg.MaxOpacity),
        duration = merged.duration,
        fovPunch = math.clamp(merged.fovPunch * cfg.Intensity, -cfg.MaxFovPunch, cfg.MaxFovPunch),
        vignette = merged.vignette,
        pitch = pitch,
    }
end

return Presets
