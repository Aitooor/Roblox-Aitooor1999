--!strict
-- Fishing catalog, timing-bar grading and catch rolls (pure). No Roblox APIs.

local CatchDefaults = require("./CatchDefaults")
local CatchRoll = require("./CatchRoll")
local CatchTypes = require("./CatchTypes")

export type Rarity = CatchTypes.Rarity
export type Grade = CatchTypes.Grade
export type Fish = CatchTypes.Fish
export type Config = CatchTypes.Config
export type Result = CatchTypes.Result

local Catch = {}

Catch.FISH = CatchDefaults.FISH
Catch.normalise = CatchDefaults.normalise
Catch.evaluateTiming = CatchRoll.evaluateTiming
Catch.rollCatch = CatchRoll.rollCatch

return Catch
