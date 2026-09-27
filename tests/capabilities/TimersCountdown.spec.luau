--!strict
-- Run headless: luau tests/capabilities/TimersCountdown.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Countdown = require("../../src/framework/capabilities/Timers/shared/Countdown")

local clock = Countdown.start(10)
Assert.equal(clock.Remaining, 10, "a started clock knows its time")
Assert.isTrue(clock.Running, "and is running")

local after, expired = Countdown.tick(clock, 4)
Assert.equal(after.Remaining, 6, "a tick takes time off")
Assert.isTrue(not expired, "and nothing has expired yet")
Assert.equal(clock.Remaining, 10, "the input clock is not mutated")

-- Reaching zero expires once, and ticking again does not expire again.
local reached, firstExpiry = Countdown.tick(after, 6)
Assert.equal(reached.Remaining, 0, "the clock reaches zero")
Assert.isTrue(firstExpiry, "and reports it")
Assert.isTrue(not reached.Running, "a spent clock is not running")
local _, secondExpiry = Countdown.tick(reached, 5)
Assert.isTrue(not secondExpiry, "a spent clock does not expire twice")

-- Ticking past zero clamps instead of going negative.
local over, overExpired = Countdown.tick(Countdown.start(3), 99)
Assert.equal(over.Remaining, 0, "a big tick clamps at zero")
Assert.isTrue(overExpired, "and still expires once")

-- A stopped clock does not move.
local stopped: Countdown.State = { Remaining = 5, Running = false }
local still, stillExpired = Countdown.tick(stopped, 3)
Assert.equal(still.Remaining, 5, "a stopped clock does not tick")
Assert.isTrue(not stillExpired, "and does not expire")

local function rejectsSeconds(value: any): boolean
    local ok = pcall(function()
        Countdown.start(value)
    end)
    return not ok
end

local function rejectsDelta(value: any): boolean
    local ok = pcall(function()
        Countdown.tick(Countdown.start(5), value)
    end)
    return not ok
end

Assert.isTrue(rejectsSeconds(0), "a zero-length clock is refused")
Assert.isTrue(rejectsSeconds(-1), "a negative clock is refused")
Assert.isTrue(rejectsDelta(-1), "a negative tick is refused")
Assert.isTrue(rejectsDelta(0 / 0), "a nan tick is refused")

print("Timers/Countdown tests passed")
