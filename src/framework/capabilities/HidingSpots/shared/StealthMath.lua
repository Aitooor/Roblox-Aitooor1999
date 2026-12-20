--!strict
-- Pure stealth detection range and timed protection shield helpers.

local StealthMath = {}

function StealthMath.isShielded(now: number, shieldUntil: number): boolean
    return now < shieldUntil
end

function StealthMath.extendShield(now: number, currentUntil: number, bonusSeconds: number): number
    return math.max(now, currentUntil) + bonusSeconds
end

function StealthMath.detectionRange(isHidden: boolean, scentRange: number, defaultRange: number?): number
    if isHidden then
        return scentRange
    end
    return defaultRange or 27
end

function StealthMath.canTriggerSafeSpot(now: number, nextCooldownAt: number, distance: number, radius: number): boolean
    return now > nextCooldownAt and distance < radius
end

return StealthMath
