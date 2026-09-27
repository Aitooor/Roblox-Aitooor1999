--!strict
-- Run headless: luau tests/capabilities/EnvironmentDayCycle.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local DayCycle = require("../../src/framework/capabilities/Environment/shared/DayCycle")

local noon = DayCycle.phase(0, 240)
Assert.equal(noon.clockTime, 12, "the cycle starts at noon")
Assert.equal(noon.nightness, 0, "noon is fully day")

local midnight = DayCycle.phase(120, 240)
Assert.equal(midnight.clockTime, 0, "half a day later is midnight")
Assert.isTrue(math.abs(midnight.nightness - 1) < 0.0001, "midnight is fully night")

local evening = DayCycle.phase(60, 240)
Assert.equal(evening.clockTime, 18, "a quarter of a day later is 18:00")
Assert.isTrue(evening.nightness > 0.4 and evening.nightness < 0.6, "dusk sits in the middle")

local wrapped = DayCycle.phase(480, 240)
Assert.isTrue(math.abs(wrapped.clockTime - 12) < 0.0001, "two days later is noon again")

Assert.equal(DayCycle.mix(10, 20, 0.5), 15, "mix at half")
Assert.equal(DayCycle.mix(10, 20, -1), 10, "mix clamps below")
Assert.equal(DayCycle.mix(10, 20, 2), 20, "mix clamps above")

local function rejects(dayLength: number): boolean
    local ok = pcall(function()
        DayCycle.phase(0, dayLength)
    end)
    return not ok
end

Assert.isTrue(rejects(0), "a zero day length is rejected")
Assert.isTrue(rejects(-1), "a negative day length is rejected")

print("Environment/DayCycle tests passed")
