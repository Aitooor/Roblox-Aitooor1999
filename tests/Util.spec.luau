--!strict
-- Pure-logic tests for the shared Util module.
-- Run headless: luau tests/Util.spec.luau
--
-- Only functions that do not depend on Roblox datatypes (Vector3, Instance, ...)
-- are covered here; anything touching the Roblox API is exercised in-engine.

local Util = require("../src/shared/Util")

local function assertEqual(actual: any, expected: any, label: string)
    if actual ~= expected then
        error(`{label}: expected {tostring(expected)}, got {tostring(actual)}`)
    end
end

assertEqual(Util.formatNumber(0), "0", "zero")
assertEqual(Util.formatNumber(7), "7", "single digit")
assertEqual(Util.formatNumber(999), "999", "under one thousand")
assertEqual(Util.formatNumber(1000), "1,000", "one thousand")
assertEqual(Util.formatNumber(1240), "1,240", "one thousand two hundred forty")
assertEqual(Util.formatNumber(1234567), "1,234,567", "millions")

print("Util tests passed")
