--!strict
-- Default presets and pure clamping/normalisation helpers for ScreenJuice.

export type JuicePreset = {
    color: { number },
    opacity: number,
    duration: number,
    fovPunch: number,
    vignette: boolean,
    pitch: number,
}

export type JuiceConfig = {
    Enabled: boolean,
    Intensity: number,
    MaxFovPunch: number,
    MaxOpacity: number,
    BasePitch: number,
    PitchStep: number,
    MaxPitch: number,
    Presets: { [string]: JuicePreset },
}

export type JuicePulse = {
    enabled: boolean,
    preset: string,
    color: { number },
    opacity: number,
    duration: number,
    fovPunch: number,
    vignette: boolean,
    pitch: number,
}

local PresetDefaults = {}

PresetDefaults.PRESETS = {
    hit = { color = { 255, 255, 255 }, opacity = 0.16, duration = 0.12, fovPunch = 2, vignette = false, pitch = 1.0 },
    crit = { color = { 255, 224, 96 }, opacity = 0.34, duration = 0.22, fovPunch = 6, vignette = false, pitch = 1.15 },
    levelup = {
        color = { 120, 235, 255 },
        opacity = 0.42,
        duration = 0.45,
        fovPunch = 10,
        vignette = false,
        pitch = 1.25,
    },
    fever = { color = { 255, 95, 210 }, opacity = 0.36, duration = 0.35, fovPunch = 8, vignette = true, pitch = 1.2 },
    chest = { color = { 255, 200, 70 }, opacity = 0.38, duration = 0.38, fovPunch = 7, vignette = false, pitch = 1.18 },
    robux = { color = { 85, 235, 130 }, opacity = 0.35, duration = 0.36, fovPunch = 6, vignette = false, pitch = 1.22 },
    damage = { color = { 235, 45, 55 }, opacity = 0.45, duration = 0.28, fovPunch = -5, vignette = true, pitch = 0.9 },
} :: { [string]: JuicePreset }

function PresetDefaults.clampColor(raw: any, fallback: { number }): { number }
    if type(raw) == "table" and #raw == 3 then
        local r, g, b = raw[1], raw[2], raw[3]
        if type(r) == "number" and type(g) == "number" and type(b) == "number" then
            return {
                math.clamp(math.round(r), 0, 255),
                math.clamp(math.round(g), 0, 255),
                math.clamp(math.round(b), 0, 255),
            }
        end
    end
    return table.clone(fallback)
end

function PresetDefaults.clonePreset(p: JuicePreset): JuicePreset
    return {
        color = table.clone(p.color),
        opacity = p.opacity,
        duration = p.duration,
        fovPunch = p.fovPunch,
        vignette = p.vignette,
        pitch = p.pitch,
    }
end

function PresetDefaults.mergePreset(raw: any, fallback: JuicePreset): JuicePreset
    if type(raw) ~= "table" then
        return PresetDefaults.clonePreset(fallback)
    end
    return {
        color = PresetDefaults.clampColor(raw.color, fallback.color),
        opacity = if type(raw.opacity) == "number" then math.clamp(raw.opacity, 0, 1) else fallback.opacity,
        duration = if type(raw.duration) == "number" then math.clamp(raw.duration, 0.04, 2.0) else fallback.duration,
        fovPunch = if type(raw.fovPunch) == "number" then math.clamp(raw.fovPunch, -25, 25) else fallback.fovPunch,
        vignette = if type(raw.vignette) == "boolean" then raw.vignette else fallback.vignette,
        pitch = if type(raw.pitch) == "number" then math.clamp(raw.pitch, 0.25, 3.0) else fallback.pitch,
    }
end

return PresetDefaults
