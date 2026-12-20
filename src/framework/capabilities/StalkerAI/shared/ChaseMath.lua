--!strict
-- Pure pursuit contact, segment projection, and distraction timer math.

local ChaseMath = {}

export type Point = {
    X: number,
    Y: number,
    Z: number,
}

function ChaseMath.distanceToSegment(point: Point, a: Point, b: Point): number
    local dx = b.X - a.X
    local dy = b.Y - a.Y
    local dz = b.Z - a.Z
    local lenSq = dx * dx + dy * dy + dz * dz
    if lenSq <= 0.0001 then
        local px = point.X - b.X
        local py = point.Y - b.Y
        local pz = point.Z - b.Z
        return math.sqrt(px * px + py * py + pz * pz)
    end
    local t = ((point.X - a.X) * dx + (point.Y - a.Y) * dy + (point.Z - a.Z) * dz) / lenSq
    local clamped = math.clamp(t, 0, 1)
    local cx = a.X + dx * clamped
    local cy = a.Y + dy * clamped
    local cz = a.Z + dz * clamped
    local px = point.X - cx
    local py = point.Y - cy
    local pz = point.Z - cz
    return math.sqrt(px * px + py * py + pz * pz)
end

function ChaseMath.catchRadius(scale: number, isNearFurniture: boolean, reachOverride: number?): number
    if isNearFurniture and reachOverride then
        return reachOverride
    end
    return 2.16 + 1.51 * scale
end

function ChaseMath.lureExpiry(now: number, distance: number, chaseSpeed: number?): number
    local speed = chaseSpeed or 13
    return now + math.clamp(distance / speed + 3, 4, 12)
end

function ChaseMath.shouldClearLure(now: number, expiry: number, distanceToLure: number, arriveRadius: number?): boolean
    return now >= expiry or distanceToLure < (arriveRadius or 3.6)
end

return ChaseMath
