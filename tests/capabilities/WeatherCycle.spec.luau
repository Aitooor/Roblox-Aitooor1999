--!strict
-- Run headless: luau tests/capabilities/WeatherCycle.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Cycle = require("../../src/framework/capabilities/Weather/shared/Cycle")

local modes = Cycle.defaultModes()
Assert.equal(#modes, 5, "defaultModes has 5 weather modes")
Assert.equal(modes[1], "Clear", "first mode is Clear")
Assert.equal(modes[2], "Rain", "second mode is Rain")
Assert.equal(modes[3], "Snow", "third mode is Snow")
Assert.equal(modes[4], "Ash", "fourth mode is Ash")
Assert.equal(modes[5], "NeonSparks", "fifth mode is NeonSparks")

local nextIdx, nextMode = Cycle.nextMode(modes, 1)
Assert.equal(nextIdx, 2, "nextMode advances from 1 to 2")
Assert.equal(nextMode, "Rain", "nextMode returns Rain after Clear")

local wrapIdx, wrapMode = Cycle.nextMode(modes, 5)
Assert.equal(wrapIdx, 1, "nextMode wraps from 5 back to 1")
Assert.equal(wrapMode, "Clear", "nextMode returns Clear after NeonSparks")

local clearCfg = Cycle.configOf("Clear")
Assert.equal(clearCfg.Enabled, false, "Clear disables particles")

for _, mode in ipairs({ "Rain", "Snow", "Ash", "NeonSparks" }) do
    local cfg = Cycle.configOf(mode)
    Assert.equal(cfg.Mode, mode, `{mode} config preserves Mode`)
    Assert.equal(cfg.Enabled, true, `{mode} enables particles`)
    Assert.isTrue(cfg.Rate > 0, `{mode} has positive emission rate`)
end

local fallbackCfg = Cycle.configOf("UnknownMode")
Assert.equal(fallbackCfg.Mode, "Clear", "unknown mode falls back to Clear")

print("Weather/Cycle tests passed")
