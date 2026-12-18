--!strict
-- Volume and pitch maths plus numeric validation for audio configs.

local Volume = {}

local MAX_VOLUME = 3
local MIN_PITCH = 0.5
local MAX_PITCH = 2
local DEFAULT_VOLUME = 0.5

function Volume.requireNumber(value: any, fallback: number, label: string): number
    if value == nil then
        return fallback
    end
    if type(value) ~= "number" or value ~= value then
        error(`{label} must be a number`, 3)
    end
    return value
end

function Volume.clampPitch(value: number): number
    return math.clamp(value, MIN_PITCH, MAX_PITCH)
end

function Volume.volume(base: number, delta: number?): number
    local from = math.clamp(Volume.requireNumber(base, DEFAULT_VOLUME, "the volume"), 0, MAX_VOLUME)
    local change = Volume.requireNumber(delta, 0, "the volume change")
    return math.clamp(from + change, 0, MAX_VOLUME)
end

function Volume.fade(from: number, to: number, alpha: number): number
    local clamped = math.clamp(alpha, 0, 1)
    return from + (to - from) * clamped
end

return Volume
