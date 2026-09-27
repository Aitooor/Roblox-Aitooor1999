--!strict
-- Run headless: luau tests/capabilities/EnvironmentSpec.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Spec = require("../../src/framework/capabilities/Environment/shared/Spec")

local defaults = Spec.normalise(nil)
Assert.equal(defaults.DayLengthSeconds, 240, "a default day length")
Assert.equal(#defaults.Day.Ambient, 3, "day ambient is an rgb triple")
Assert.isTrue(defaults.Night.Density > defaults.Day.Density, "night is hazier by default")

local configured = Spec.normalise({
    Environment = {
        DayLengthSeconds = 600,
        Day = { Ambient = { 10, 20, 30 } },
        Night = { Density = 0.5 },
    },
})
Assert.equal(configured.DayLengthSeconds, 600, "configured day length wins")
Assert.equal(configured.Day.Ambient[2], 20, "configured day ambient wins")
Assert.equal(configured.Night.Density, 0.5, "configured night density wins")
Assert.equal(configured.Night.Ambient[1], defaults.Night.Ambient[1], "unset night ambient keeps its default")

local function rejects(value: any): boolean
    local ok = pcall(function()
        Spec.normalise(value)
    end)
    return not ok
end

Assert.isTrue(rejects({ Environment = { DayLengthSeconds = 0 } }), "a zero day length is rejected")
Assert.isTrue(rejects({ Environment = { DayLengthSeconds = -5 } }), "a negative day length is rejected")
Assert.isTrue(rejects({ Environment = { Day = { Ambient = { 1, 2 } } } }), "an ambient needs three channels")
Assert.isTrue(rejects({ Environment = { Night = { Density = 2 } } }), "density must be 0..1")

print("Environment/Spec tests passed")
