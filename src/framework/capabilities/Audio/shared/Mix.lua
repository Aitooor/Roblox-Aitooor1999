--!strict
-- Pure audio catalogue and volume maths. The framework never uploads audio (that is
-- the one asset type Roblox charges for), so a game references catalogue ids and this
-- checks their shape. No Roblox API.

local MixTypes = require("./MixTypes")
local Normalise = require("./Normalise")
local Volume = require("./Volume")

local Mix = {}

export type Sound = MixTypes.Sound
export type Hook = MixTypes.Hook
export type Spec = MixTypes.Spec

Mix.clampPitch = Volume.clampPitch
Mix.volume = Volume.volume
Mix.fade = Volume.fade
Mix.normalise = Normalise.normalise

return Mix
