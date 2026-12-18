--!strict
-- Questions asked of an already-normalised course.

local Types = require("./Types")

local Queries = {}

function Queries.findCheckpoint(course: Types.CourseData, index: number): Types.Checkpoint?
    for _, cp in ipairs(course.Checkpoints) do
        if cp.Index == index then
            return cp
        end
    end
    return nil
end

function Queries.checkpointPosition(course: Types.CourseData, index: number): { number }
    local cp = Queries.findCheckpoint(course, index) or course.Checkpoints[1]
    return { cp.Position[1], cp.Position[2] + 4, cp.Position[3] }
end

function Queries.canAdvanceCheckpoint(currentHighest: number, touchedIndex: number): boolean
    return touchedIndex > currentHighest
end

function Queries.checkpointReward(course: Types.CourseData, index: number): number
    local cp = Queries.findCheckpoint(course, index)
    return if cp then cp.Reward else 0
end

return Queries
