--!strict
-- Pure prestige rules: the ladder, what is affordable, what the multiplier is, what a
-- rebirth plans to reset, and what it must never touch. No Roblox API, no state.
--
-- What must survive belongs to the **game**, not here: the framework only knows its own
-- counter (`rebirth_count`) and the balance's reserved name. A game lists its own records in
-- `Rebirth.Keep`.

local Ladder = require("./Ladder")
local Progression = require("./Progression")
local ResetRules = require("./ResetRules")

local Prestige = {}

export type Level = Ladder.Level
export type Next = Progression.Next
export type Plan = Progression.Plan
export type Result = Progression.Result

Prestige.KEEP = ResetRules.KEEP
Prestige.RESERVED = ResetRules.RESERVED

Prestige.levels = Ladder.levels
Prestige.resettable = ResetRules.resettable
Prestige.next = Progression.next
Prestige.available = Progression.available
Prestige.multiplier = Progression.multiplier
Prestige.plan = Progression.plan

return Prestige
