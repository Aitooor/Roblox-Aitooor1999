--!strict
-- Unit tests for EggBulk quantity validation and bulk pricing.

local EggBulk = require("../../src/games/grow-brainrot-egg/shared/EggBulk")
local Eggs = require("../../src/games/grow-brainrot-egg/shared/Eggs")

assert(EggBulk.isValidQty(1) == true)
assert(EggBulk.isValidQty(5) == true)
assert(EggBulk.isValidQty(10) == true)
assert(EggBulk.isValidQty(0) == false)
assert(EggBulk.isValidQty(2) == false)
assert(EggBulk.isValidQty(-5) == false)
assert(EggBulk.isValidQty("5") == false)

assert(EggBulk.normalizeQty(nil) == 1)
assert(EggBulk.normalizeQty(1) == 1)
assert(EggBulk.normalizeQty(5) == 5)
assert(EggBulk.normalizeQty(10) == 10)
assert(EggBulk.normalizeQty(3) == nil)
assert(EggBulk.normalizeQty(99) == nil)

local meteor = Eggs.byId("meteor_egg")
assert(meteor ~= nil)
local unit = Eggs.quote(meteor :: any, 1800)
assert(EggBulk.totalCost(unit, 1) == unit)
assert(EggBulk.totalCost(unit, 5) == unit * 5)
assert(EggBulk.totalCost(unit, 10) == unit * 10)

local ok = pcall(function()
    EggBulk.totalCost(unit, 3)
end)
assert(not ok, "Expected totalCost to reject invalid qty")

print("EggBulk OK")
