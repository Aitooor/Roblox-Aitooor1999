--!strict
-- Config resolution and validation for DayEvents schedules.

local ScheduleDefaults = require("./ScheduleDefaults")
local ScheduleTypes = require("./ScheduleTypes")

export type EventSpec = ScheduleTypes.EventSpec

local ScheduleResolver = {}

local function parseEntry(entry: any): EventSpec?
    if
        type(entry) == "table"
        and type(entry.Id) == "string"
        and entry.Id ~= ""
        and type(entry.Title) == "string"
        and entry.Title ~= ""
        and type(entry.Duration) == "number"
        and entry.Duration > 0
    then
        return {
            Id = entry.Id,
            Title = entry.Title,
            Subtitle = if type(entry.Subtitle) == "string" then entry.Subtitle else "",
            Duration = entry.Duration,
        }
    end
    return nil
end

function ScheduleResolver.resolve(config: any): { EventSpec }
    local raw = if type(config) == "table" then config.DayEvents else nil
    local list = if type(raw) == "table" then raw.Events else nil
    if type(list) == "table" then
        local valid: { EventSpec } = {}
        for _, entry: any in ipairs(list) do
            local parsed = parseEntry(entry)
            if parsed then
                table.insert(valid, parsed)
            end
        end
        if #valid > 0 then
            return valid
        end
    end

    return ScheduleDefaults.cloneList()
end

return ScheduleResolver
