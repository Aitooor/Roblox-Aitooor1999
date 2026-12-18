--!strict
-- Pure Combat hitbox & cooldown math: no Roblox APIs, deterministic, unit-tested.

local HitboxConfig = require("./HitboxConfig")
local HitboxMath = require("./HitboxMath")
local HitboxTypes = require("./HitboxTypes")

export type Point = HitboxTypes.Point
export type Config = HitboxTypes.Config

local Hitbox = {
    resolve = HitboxConfig.resolve,
    canSwing = HitboxMath.canSwing,
    inArc = HitboxMath.inArc,
    knockbackVector = HitboxMath.knockbackVector,
}

return Hitbox
