--!strict
-- Pure-logic tests for the shared Util module.
-- Run headless: luau tests/Util.spec.luau

local Assert = require("../src/test/testkit/Assert")
local Util = require("../src/shared/Util")

Assert.equal(Util.formatNumber(0), "0", "zero")
Assert.equal(Util.formatNumber(7), "7", "single digit")
Assert.equal(Util.formatNumber(999), "999", "under one thousand")
Assert.equal(Util.formatNumber(1000), "1,000", "one thousand")
Assert.equal(Util.formatNumber(1240), "1,240", "one thousand two hundred forty")
Assert.equal(Util.formatNumber(1234567), "1,234,567", "millions")

print("Util tests passed")
