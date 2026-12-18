--!strict
-- Pure camera-shake falloff maths for deterministic headless verification.

local ShakeMath = {}

function ShakeMath.offset(elapsed: number, duration: number, intensity: number, seed: number?): (number, number)
    if duration <= 0 or intensity <= 0 or elapsed < 0 or elapsed >= duration then
        return 0, 0
    end
    local progress = elapsed / duration
    local falloff = 1 - progress
    local phase = (elapsed * 55) + (seed or 0)
    local x = math.sin(phase) * intensity * falloff
    local y = math.cos(phase * 1.37) * intensity * falloff
    return x, y
end

return ShakeMath
