--!strict
-- Shared types for Combat hitbox configuration and 3D point math.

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

return {}
