--!strict
-- Pure DayEvents rotation schedule: no Roblox APIs, deterministic, unit-tested.

local ScheduleDefaults = require("./ScheduleDefaults")
local ScheduleResolver = require("./ScheduleResolver")
local ScheduleRotation = require("./ScheduleRotation")
local ScheduleTypes = require("./ScheduleTypes")

export type EventSpec = ScheduleTypes.EventSpec

local Schedule = {}

Schedule.DEFAULT_EVENTS = ScheduleDefaults.DEFAULT_EVENTS
Schedule.resolve = ScheduleResolver.resolve
Schedule.currentEvent = ScheduleRotation.currentEvent
Schedule.nextEvent = ScheduleRotation.nextEvent

return Schedule
