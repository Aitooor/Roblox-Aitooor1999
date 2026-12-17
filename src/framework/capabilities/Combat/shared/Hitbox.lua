--!strict
-- Pure Combat hitbox & cooldown math: no Roblox APIs, deterministic, unit-tested.

local Hitbox = {}

export type Point = {
    X: number,
    Y: number,
    Z: number,
}

export type Config = {
    Damage: number,
    Range: number,
    ArcDegrees: number,
    Cooldown: number,
    Knockback: number,
    KnockbackLift: number,
    PvpEnabled: boolean,
}

local DEFAULTS: Config = {
    Damage = 25,
    Range = 9,
    ArcDegrees = 120,
    Cooldown = 0.45,
    Knockback = 42,
    KnockbackLift = 14,
    PvpEnabled = false,
}

local function positiveNumber(value: any, fallback: number): number
    if type(value) == "number" and value == value and value > 0 then
        return value
    end
    return fallback
end

local function nonNegativeNumber(value: any, fallback: number): number
    if type(value) == "number" and value == value and value >= 0 then
        return value
    end
    return fallback
end

function Hitbox.resolve(config: any): Config
    local raw = if type(config) == "table" then config.Combat else nil
    if type(raw) ~= "table" then
        return table.clone(DEFAULTS)
    end
    local arc = positiveNumber(raw.ArcDegrees, DEFAULTS.ArcDegrees)
    return {
        Damage = positiveNumber(raw.Damage, DEFAULTS.Damage),
        Range = positiveNumber(raw.Range, DEFAULTS.Range),
        ArcDegrees = math.clamp(arc, 1, 360),
        Cooldown = nonNegativeNumber(raw.Cooldown, DEFAULTS.Cooldown),
        Knockback = nonNegativeNumber(raw.Knockback, DEFAULTS.Knockback),
        KnockbackLift = nonNegativeNumber(raw.KnockbackLift, DEFAULTS.KnockbackLift),
        PvpEnabled = if type(raw.PvpEnabled) == "boolean" then raw.PvpEnabled else DEFAULTS.PvpEnabled,
    }
end

function Hitbox.canSwing(lastSwingAt: number?, now: number, cooldown: number): boolean
    if lastSwingAt == nil then
        return true
    end
    if cooldown <= 0 then
        return true
    end
    return (now - lastSwingAt) >= cooldown
end

function Hitbox.inArc(origin: Point, forward: Point, target: Point, range: number, arcDegrees: number): boolean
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

function Hitbox.knockbackVector(origin: Point, target: Point, force: number, lift: number?): Point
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

return Hitbox
