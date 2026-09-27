--!strict
-- Run headless: luau tests/core/Util.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Util = require("../../src/framework/core/Util")

Assert.equal(Util.formatNumber(0), "0", "formatNumber zero")
Assert.equal(Util.formatNumber(1240), "1,240", "formatNumber thousands")
Assert.equal(Util.formatNumber(1234567), "1,234,567", "formatNumber millions")

Assert.equal(Util.clamp(5, 1, 10), 5, "clamp inside")
Assert.equal(Util.clamp(-1, 1, 10), 1, "clamp below")
Assert.equal(Util.clamp(99, 1, 10), 10, "clamp above")

Assert.equal(Util.lerp(0, 10, 0.5), 5, "lerp mid")
Assert.equal(Util.lerp(0, 10, -1), 0, "lerp clamps alpha below")
Assert.equal(Util.lerp(0, 10, 2), 10, "lerp clamps alpha above")

print("core/Util tests passed")
