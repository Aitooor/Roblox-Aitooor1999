--!strict
-- Pure DayEvents rotation schedule: no Roblox APIs, deterministic, unit-tested.

local Schedule = {}

export type EventSpec = {
    Id: string,
    Title: string,
    Subtitle: string,
    Duration: number,
}

local DEFAULT_EVENTS: { EventSpec } = {
    {
        Id = "coins_fever",
        Title = "2x Coins Fever",
        Subtitle = "Bonus coins active!",
        Duration = 90,
    },
    {
        Id = "meteor_shower",
        Title = "Meteor Shower",
        Subtitle = "Watch the skies for falling stars!",
        Duration = 90,
    },
    {
        Id = "boss_rush",
        Title = "Boss Rush",
        Subtitle = "Powerful foes are spawning!",
        Duration = 90,
    },
}

Schedule.DEFAULT_EVENTS = DEFAULT_EVENTS

local function cloneEvent(ev: EventSpec): EventSpec
    return {
        Id = ev.Id,
        Title = ev.Title,
        Subtitle = ev.Subtitle,
        Duration = ev.Duration,
    }
end

function Schedule.resolve(config: any): { EventSpec }
    local raw = if type(config) == "table" then config.DayEvents else nil
    local list = if type(raw) == "table" then raw.Events else nil
    if type(list) == "table" then
        local valid: { EventSpec } = {}
        for _, entry: any in ipairs(list) do
            if
                type(entry) == "table"
                and type(entry.Id) == "string"
                and entry.Id ~= ""
                and type(entry.Title) == "string"
                and entry.Title ~= ""
                and type(entry.Duration) == "number"
                and entry.Duration > 0
            then
                table.insert(valid, {
                    Id = entry.Id,
                    Title = entry.Title,
                    Subtitle = if type(entry.Subtitle) == "string" then entry.Subtitle else "",
                    Duration = entry.Duration,
                })
            end
        end
        if #valid > 0 then
            return valid
        end
    end

    local fallback: { EventSpec } = {}
    for _, ev in ipairs(DEFAULT_EVENTS) do
        table.insert(fallback, cloneEvent(ev))
    end
    return fallback
end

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

function Schedule.currentEvent(events: { EventSpec }, elapsed: number): (EventSpec?, number)
    local index, remaining = locate(events, elapsed)
    if not index then
        return nil, 0
    end
    return events[index], remaining
end

function Schedule.nextEvent(events: { EventSpec }, elapsed: number): (EventSpec?, number)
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

return Schedule
