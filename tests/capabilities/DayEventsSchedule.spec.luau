--!strict
-- Run headless: luau tests/capabilities/DayEventsSchedule.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Schedule = require("../../src/framework/capabilities/DayEvents/shared/Schedule")

local events = Schedule.DEFAULT_EVENTS
Assert.equal(#events, 3, "default schedule defines three rotating events")

local first, remFirst = Schedule.currentEvent(events, 0)
Assert.isTrue(first ~= nil, "elapsed 0 resolves an event")
if first then
    Assert.equal(first.Id, "coins_fever", "elapsed 0 starts with coins_fever")
end
Assert.equal(remFirst, 90, "full 90s remaining at elapsed 0")

local midSecond, remSecond = Schedule.currentEvent(events, 100)
if midSecond then
    Assert.equal(midSecond.Id, "meteor_shower", "elapsed 100 is inside meteor_shower")
end
Assert.equal(remSecond, 80, "80s remaining in meteor_shower at elapsed 100")

local nextAfterSecond, untilNext = Schedule.nextEvent(events, 100)
if nextAfterSecond then
    Assert.equal(nextAfterSecond.Id, "boss_rush", "next event after meteor_shower is boss_rush")
end
Assert.equal(untilNext, 80, "nextEvent reports time until next rotation")

local wrapped, remWrapped = Schedule.currentEvent(events, 270)
if wrapped then
    Assert.equal(wrapped.Id, "coins_fever", "elapsed 270 wraps back to coins_fever")
end
Assert.equal(remWrapped, 90, "wrapped cycle resets remaining duration")

local nextFromLast, untilFirst = Schedule.nextEvent(events, 200)
if nextFromLast then
    Assert.equal(nextFromLast.Id, "coins_fever", "nextEvent from last event wraps to first")
end
Assert.equal(untilFirst, 70, "70s remaining in boss_rush at elapsed 200")

-- Empty schedule returns nil cleanly.
local emptyCur, emptyRem = Schedule.currentEvent({}, 10)
Assert.isTrue(emptyCur == nil, "empty schedule returns nil currentEvent")
Assert.equal(emptyRem, 0, "empty schedule returns 0 remaining")

local emptyNext = Schedule.nextEvent({}, 10)
Assert.isTrue(emptyNext == nil, "empty schedule returns nil nextEvent")

-- Custom config resolution overrides defaults and filters invalid entries.
local custom = Schedule.resolve({
    DayEvents = {
        Events = {
            { Id = "double_xp", Title = "2x XP", Subtitle = "Level up fast!", Duration = 45 },
            { Id = "broken", Title = "No Duration", Duration = 0 },
        },
    },
})
Assert.equal(#custom, 1, "resolve filters out non-positive duration entries")
Assert.equal(custom[1].Id, "double_xp", "resolve keeps valid configured event")

print("DayEvents/Schedule tests passed")
