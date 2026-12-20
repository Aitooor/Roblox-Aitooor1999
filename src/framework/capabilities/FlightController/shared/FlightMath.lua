--!strict
-- Pure bounded vertical flight kinematics helpers (no Roblox APIs).

local FlightMath = {}

function FlightMath.validInput(dir: any): boolean
    return dir == 1 or dir == -1 or dir == 0
end

function FlightMath.initialAltitude(currentY: number, feetHeight: number, ceiling: number, boost: number?): number
    local rise = boost or 6
    return math.clamp(currentY + rise, feetHeight + 2, ceiling)
end

function FlightMath.stepAltitude(
    targetY: number,
    dir: number,
    dt: number,
    feetHeight: number,
    ceiling: number,
    speed: number?
): number
    local clampedDt = math.min(dt, 0.1)
    local rate = speed or 14
    return math.clamp(targetY + dir * clampedDt * rate, feetHeight - 0.5, ceiling)
end

function FlightMath.shouldLand(
    targetY: number,
    currentY: number,
    dir: number,
    feetHeight: number,
    grounded: boolean
): boolean
    return targetY <= currentY + 0.1
        and (dir < 0 or targetY <= feetHeight)
        and (grounded or currentY <= feetHeight + 0.16)
end

return FlightMath
