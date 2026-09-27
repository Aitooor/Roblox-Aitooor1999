--!strict
-- Pure day/night cycle maths. No Roblox API.

local DayCycle = {}

export type Phase = {
    clockTime: number,
    nightness: number,
}

-- `elapsed` seconds into a cycle of `dayLengthSeconds`. The cycle starts at noon
-- (nightness 0) and is fully night half a day later (nightness 1).
function DayCycle.phase(elapsed: number, dayLengthSeconds: number): Phase
    if dayLengthSeconds <= 0 then
        error("day length must be positive", 2)
    end
    local progress = (elapsed % dayLengthSeconds) / dayLengthSeconds
    local clockTime = (12 + progress * 24) % 24
    local nightness = (1 - math.cos(progress * math.pi * 2)) / 2
    return { clockTime = clockTime, nightness = nightness }
end

-- Linear interpolation with a clamped alpha.
function DayCycle.mix(from: number, to: number, alpha: number): number
    local clamped = math.clamp(alpha, 0, 1)
    return from + (to - from) * clamped
end

return DayCycle
