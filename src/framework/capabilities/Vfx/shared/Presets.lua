--!strict
-- Pure VFX presets facade: exposes deterministic effect specs (Burst, Shake, LevelUp, Unlock)
-- and pure camera-shake falloff maths for headless verification.

local Defaults = require("./Defaults")
local Normaliser = require("./Normaliser")
local ShakeMath = require("./ShakeMath")

export type Kind = Defaults.Kind
export type Channel = Defaults.Channel
export type EffectSpec = Defaults.EffectSpec

local Presets = {}

Presets.get = Defaults.get
Presets.names = Defaults.names
Presets.normalise = Normaliser.normalise
Presets.shakeOffset = ShakeMath.offset

return Presets
