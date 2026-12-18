--!strict
-- Config validation and normalisation for Tutorial step lists.

local Defaults = require("./Defaults")
local Types = require("./Types")

type Step = Types.Step

local Normalise = {}

local function nonEmptyString(value: any, label: string): string
    if type(value) ~= "string" or value == "" then
        error(`{label} must be a non-empty string`, 3)
    end
    return value
end

local function extractRawSteps(rawTutorial: any): { any }
    if type(rawTutorial) ~= "table" then
        error("Config.Tutorial must be a table", 3)
    end

    local rawSteps: any
    if rawTutorial.Steps ~= nil then
        rawSteps = rawTutorial.Steps
    elseif #rawTutorial > 0 or next(rawTutorial) == nil then
        rawSteps = rawTutorial
    else
        error("Config.Tutorial must be a list of steps or contain Steps", 3)
    end

    if type(rawSteps) ~= "table" then
        error("Config.Tutorial.Steps must be a table", 3)
    end

    return rawSteps :: { any }
end

local function normaliseEntry(raw: any, seen: { [string]: boolean }): Step
    local entry: any = raw
    if type(entry) ~= "table" then
        error("tutorial step must be a table", 3)
    end

    local id = nonEmptyString(entry.Id, "step Id")
    if seen[id] then
        error(`duplicate tutorial step Id "{id}"`, 3)
    end
    seen[id] = true

    local title = if entry.Title ~= nil then nonEmptyString(entry.Title, `step {id} Title`) else id
    local description = if entry.Description ~= nil
        then nonEmptyString(entry.Description, `step {id} Description`)
        else title

    return {
        Id = id,
        Title = title,
        Description = description,
    }
end

function Normalise.normalise(config: any): { Step }
    local rawTutorial = if type(config) == "table" then config.Tutorial else nil
    if rawTutorial == nil then
        return Defaults.clone()
    end

    local rawSteps = extractRawSteps(rawTutorial)
    local result: { Step } = {}
    local seen: { [string]: boolean } = {}
    for _, raw in ipairs(rawSteps) do
        table.insert(result, normaliseEntry(raw, seen))
    end
    return result
end

return Normalise
