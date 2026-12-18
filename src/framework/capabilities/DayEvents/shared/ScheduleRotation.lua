--!strict
-- Deterministic rotation math for DayEvents schedules.

local ScheduleTypes = require("./ScheduleTypes")

export type EventSpec = ScheduleTypes.EventSpec

local ScheduleRotation = {}

local function locate(events: { EventSpec }, elapsed: number): (number?, number)
    local total = 0
    for _, ev in ipairs(events) do
        if ev.Duration > 0 then
            total += ev.Duration
        end
    end
    if total <= 0 then
        return nil, 0
    end

    local pos = elapsed % total
    local cursor = 0
    for index, ev in ipairs(events) do
        if ev.Duration > 0 then
            local finish = cursor + ev.Duration
            if pos < finish then
                return index, finish - pos
            end
            cursor = finish
        end
    end
    return nil, 0
end

function ScheduleRotation.currentEvent(events: { EventSpec }, elapsed: number): (EventSpec?, number)
    local index, remaining = locate(events, elapsed)
    if not index then
        return nil, 0
    end
    return events[index], remaining
end

function ScheduleRotation.nextEvent(events: { EventSpec }, elapsed: number): (EventSpec?, number)
    local index, remaining = locate(events, elapsed)
    if not index then
        return nil, 0
    end
    local count = #events
    for offset = 1, count do
        local candidateIdx = ((index - 1 + offset) % count) + 1
        local candidate = events[candidateIdx]
        if candidate and candidate.Duration > 0 then
            return candidate, remaining
        end
    end
    return nil, 0
end

return ScheduleRotation
