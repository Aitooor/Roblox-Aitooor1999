--!strict
-- Run headless: luau tests/capabilities/FlightControllerMath.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local FlightMath = require("../../src/framework/capabilities/FlightController/shared/FlightMath")

Assert.equal(FlightMath.validInput(1), true, "up valid")
Assert.equal(FlightMath.validInput(0), true, "hold valid")
Assert.equal(FlightMath.validInput(-1), true, "down valid")
Assert.equal(FlightMath.validInput(2), false, "invalid rejected")

Assert.equal(FlightMath.initialAltitude(2, 3, 26), 8, "initial altitude rises")
Assert.equal(FlightMath.initialAltitude(24, 3, 26), 26, "initial altitude clamps at ceiling")
Assert.equal(FlightMath.stepAltitude(10, 1, 0.5, 3, 26, 14), 11.4, "dt clamped to 0.1s")
Assert.equal(FlightMath.shouldLand(3.0, 3.05, -1, 3, true), true, "lands when grounded descending")
Assert.equal(FlightMath.shouldLand(10, 9, 1, 3, false), false, "stays airborne ascending")

print("FlightControllerMath OK")
