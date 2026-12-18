--!strict
-- Pure 30-second onboarding steps and completion tracking. No Roblox APIs so
-- step progression and edge cases can be verified headlessly.

local Normalise = require("./Normalise")
local Progression = require("./Progression")
local Types = require("./Types")

export type Step = Types.Step
export type Progress = Types.Progress

local Steps = {}

Steps.normalise = Normalise.normalise
Steps.evaluate = Progression.evaluate
Steps.advance = Progression.advance
Steps.isComplete = Progression.isComplete

return Steps
