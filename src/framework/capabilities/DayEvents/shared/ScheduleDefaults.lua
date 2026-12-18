--!strict
-- Default DayEvents rotation entries and cloning helper.

local ScheduleTypes = require("./ScheduleTypes")

export type EventSpec = ScheduleTypes.EventSpec

local ScheduleDefaults = {}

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

ScheduleDefaults.DEFAULT_EVENTS = DEFAULT_EVENTS

function ScheduleDefaults.cloneList(): { EventSpec }
    local fallback: { EventSpec } = {}
    for _, ev in ipairs(DEFAULT_EVENTS) do
        table.insert(fallback, {
            Id = ev.Id,
            Title = ev.Title,
            Subtitle = ev.Subtitle,
            Duration = ev.Duration,
        })
    end
    return fallback
end

return ScheduleDefaults
