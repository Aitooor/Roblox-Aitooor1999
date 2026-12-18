--!strict
-- Pure step progression, clamping, evaluation, and advancement.

local Types = require("./Types")

type Step = Types.Step
type Progress = Types.Progress

local Progression = {}

local function clampCompleted(steps: { Step }, completedCount: number): number
    if type(completedCount) ~= "number" or completedCount ~= completedCount or completedCount < 0 then
        return 0
    end
    local floored = math.floor(completedCount)
    if floored > #steps then
        return #steps
    end
    return floored
end

function Progression.evaluate(steps: { Step }, completedCount: number, dismissed: boolean?): Progress
    local total = #steps
    local clamped = clampCompleted(steps, completedCount)
    local isDismissed = dismissed == true
    local completed = isDismissed or total == 0 or clamped >= total
    local currentIndex = if completed then total else clamped + 1
    local currentStep = if completed then nil else steps[currentIndex]

    return {
        CurrentIndex = currentIndex,
        Total = total,
        Completed = completed,
        Dismissed = isDismissed,
        Step = currentStep,
    }
end

function Progression.advance(steps: { Step }, completedCount: number, stepId: string?): number
    local clamped = clampCompleted(steps, completedCount)
    if clamped >= #steps then
        return #steps
    end
    if stepId ~= nil then
        local current = steps[clamped + 1]
        if not current or current.Id ~= stepId then
            return clamped
        end
    end
    return clamped + 1
end

function Progression.isComplete(steps: { Step }, completedCount: number, dismissed: boolean?): boolean
    return Progression.evaluate(steps, completedCount, dismissed).Completed
end

return Progression
