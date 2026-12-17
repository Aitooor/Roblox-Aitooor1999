--!strict
-- Pure 30-second onboarding steps and completion tracking. No Roblox APIs so
-- step progression and edge cases can be verified headlessly.

local Steps = {}

export type Step = {
    Id: string,
    Title: string,
    Description: string,
}

export type Progress = {
    CurrentIndex: number,
    Total: number,
    Completed: boolean,
    Dismissed: boolean,
    Step: Step?,
}

local DEFAULTS: { Step } = {
    {
        Id = "move",
        Title = "Move & Explore",
        Description = "Use WASD or thumbstick to move around.",
    },
    {
        Id = "interact",
        Title = "Collect or Battle",
        Description = "Pick up glowing items or engage nearby foes.",
    },
    {
        Id = "menu",
        Title = "Open Upgrades",
        Description = "Tap MENU or talk to an NPC to power up.",
    },
}

local function nonEmptyString(value: any, label: string): string
    if type(value) ~= "string" or value == "" then
        error(`{label} must be a non-empty string`, 3)
    end
    return value
end

local function cloneStep(step: Step): Step
    return {
        Id = step.Id,
        Title = step.Title,
        Description = step.Description,
    }
end

function Steps.normalise(config: any): { Step }
    local rawTutorial = if type(config) == "table" then config.Tutorial else nil
    if rawTutorial == nil then
        local out: { Step } = {}
        for _, step in ipairs(DEFAULTS) do
            table.insert(out, cloneStep(step))
        end
        return out
    end

    if type(rawTutorial) ~= "table" then
        error("Config.Tutorial must be a table", 2)
    end

    local rawSteps: any
    if rawTutorial.Steps ~= nil then
        rawSteps = rawTutorial.Steps
    elseif #rawTutorial > 0 or next(rawTutorial) == nil then
        rawSteps = rawTutorial
    else
        error("Config.Tutorial must be a list of steps or contain Steps", 2)
    end

    if type(rawSteps) ~= "table" then
        error("Config.Tutorial.Steps must be a table", 2)
    end

    local result: { Step } = {}
    local seen: { [string]: boolean } = {}
    for _, raw in ipairs(rawSteps) do
        local entry: any = raw
        if type(entry) ~= "table" then
            error("tutorial step must be a table", 2)
        end
        local id = nonEmptyString(entry.Id, "step Id")
        if seen[id] then
            error(`duplicate tutorial step Id "{id}"`, 2)
        end
        seen[id] = true
        local title = if entry.Title ~= nil then nonEmptyString(entry.Title, `step {id} Title`) else id
        local description = if entry.Description ~= nil
            then nonEmptyString(entry.Description, `step {id} Description`)
            else title
        table.insert(result, {
            Id = id,
            Title = title,
            Description = description,
        })
    end
    return result
end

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

function Steps.evaluate(steps: { Step }, completedCount: number, dismissed: boolean?): Progress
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

function Steps.advance(steps: { Step }, completedCount: number, stepId: string?): number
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

function Steps.isComplete(steps: { Step }, completedCount: number, dismissed: boolean?): boolean
    return Steps.evaluate(steps, completedCount, dismissed).Completed
end

return Steps
