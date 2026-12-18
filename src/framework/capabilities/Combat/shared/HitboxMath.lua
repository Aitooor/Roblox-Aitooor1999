--!strict
-- Pure Combat cooldown, arc geometry, and knockback vector calculations.

local HitboxTypes = require("./HitboxTypes")

type Point = HitboxTypes.Point

local HitboxMath = {}

function HitboxMath.canSwing(lastSwingAt: number?, now: number, cooldown: number): boolean
    if lastSwingAt == nil then
        return true
    end
    if cooldown <= 0 then
        return true
    end
    return (now - lastSwingAt) >= cooldown
end

function HitboxMath.inArc(origin: Point, forward: Point, target: Point, range: number, arcDegrees: number): boolean
    if range <= 0 or arcDegrees <= 0 then
        return false
    end

    local dx = target.X - origin.X
    local dy = target.Y - origin.Y
    local dz = target.Z - origin.Z
    local distSq = dx * dx + dy * dy + dz * dz
    if distSq > range * range then
        return false
    end
    if distSq < 1e-8 or arcDegrees >= 360 then
        return true
    end

    local flatDistSq = dx * dx + dz * dz
    if flatDistSq < 1e-8 then
        return true
    end

    local fwdLenSq = forward.X * forward.X + forward.Z * forward.Z
    if fwdLenSq < 1e-8 then
        return true
    end

    local flatDist = math.sqrt(flatDistSq)
    local fwdLen = math.sqrt(fwdLenSq)
    local dot = (dx / flatDist) * (forward.X / fwdLen) + (dz / flatDist) * (forward.Z / fwdLen)
    local minDot = math.cos(math.rad(arcDegrees * 0.5))
    return dot >= (minDot - 1e-6)
end

function HitboxMath.knockbackVector(origin: Point, target: Point, force: number, lift: number?): Point
    local safeLift = if type(lift) == "number" then lift else 0
    if force <= 0 then
        return { X = 0, Y = safeLift, Z = 0 }
    end

    local dx = target.X - origin.X
    local dz = target.Z - origin.Z
    local magSq = dx * dx + dz * dz
    if magSq < 1e-8 then
        return { X = 0, Y = safeLift, Z = -force }
    end

    local mag = math.sqrt(magSq)
    return {
        X = (dx / mag) * force,
        Y = safeLift,
        Z = (dz / mag) * force,
    }
end

return HitboxMath
