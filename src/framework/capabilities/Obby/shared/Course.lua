--!strict
-- Pure obby course maths: deterministic stage layout (platforms, killbricks,
-- jump pads, checkpoints), checkpoint advancement rules, and spawn positions.
--
-- The work lives in sibling modules; this file is the stable public api.

local Catalog = require("./Catalog")
local Queries = require("./Queries")
local Types = require("./Types")

local Course = {}

export type Platform = Types.Platform
export type Killbrick = Types.Killbrick
export type JumpPad = Types.JumpPad
export type Checkpoint = Types.Checkpoint
export type CourseData = Types.CourseData

Course.STAGE_COUNTER = "obby_checkpoint"
Course.normalise = Catalog.normalise
Course.findCheckpoint = Queries.findCheckpoint
Course.checkpointPosition = Queries.checkpointPosition
Course.canAdvanceCheckpoint = Queries.canAdvanceCheckpoint
Course.checkpointReward = Queries.checkpointReward

return Course
