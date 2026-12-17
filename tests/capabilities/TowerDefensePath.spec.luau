--!strict
-- Run headless: luau tests/capabilities/TowerDefensePath.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Path = require("../../src/framework/capabilities/TowerDefense/shared/Path")

-- Catalog contains Blaster, Sniper, Frost with expected fields.
local blaster = Path.getTower("Blaster")
local sniper = Path.getTower("Sniper")
local frost = Path.getTower("Frost")
Assert.isTrue(blaster ~= nil, "Blaster exists in catalog")
Assert.isTrue(sniper ~= nil, "Sniper exists in catalog")
Assert.isTrue(frost ~= nil, "Frost exists in catalog")
Assert.isTrue(Path.getTower("Missing") == nil, "unknown tower returns nil")

if blaster then
    Assert.isTrue(
        blaster.Cost > 0 and blaster.Range > 0 and blaster.Damage > 0 and blaster.Rate > 0,
        "Blaster stats positive"
    )
end
if sniper and blaster then
    Assert.isTrue(sniper.Range > blaster.Range, "Sniper outranges Blaster")
    Assert.isTrue(sniper.Damage > blaster.Damage, "Sniper deals more damage than Blaster")
end

-- Waypoints and TowerPads are populated.
Assert.isTrue(#Path.Waypoints >= 2, "at least 2 waypoints")
Assert.isTrue(#Path.TowerPads >= 1, "at least 1 tower pad")

-- Distance helper computes Euclidean distance.
Assert.equal(Path.distance({ x = 0, y = 0, z = 0 }, { x = 3, y = 4, z = 0 }), 5, "3-4-5 triangle distance")
Assert.equal(Path.distance({ x = 1, y = 2, z = 3 }, { x = 1, y = 2, z = 3 }), 0, "zero distance to self")

-- canPlace validates pad index, occupancy, coins, and tower.
local okValid, errValid = Path.canPlace(1, {}, 100, blaster)
Assert.isTrue(okValid, "canPlace succeeds when pad is free and coins suffice")
Assert.isTrue(errValid == nil, "no error when canPlace succeeds")

local okOccupied, errOccupied = Path.canPlace(1, { [1] = true }, 100, blaster)
Assert.isTrue(not okOccupied, "cannot place on occupied pad")
Assert.equal(errOccupied, "pad occupied", "occupied pad reason")

local okPoor, errPoor = Path.canPlace(2, {}, 0, sniper)
Assert.isTrue(not okPoor, "cannot place without enough coins")
Assert.equal(errPoor, "not enough coins", "insufficient coins reason")

local okBadPad, errBadPad = Path.canPlace(999, {}, 100, blaster)
Assert.isTrue(not okBadPad, "cannot place on out-of-range pad")
Assert.equal(errBadPad, "invalid pad", "invalid pad reason")

local okNilTower, errNilTower = Path.canPlace(1, {}, 100, nil)
Assert.isTrue(not okNilTower, "cannot place nil tower")
Assert.equal(errNilTower, "unknown tower", "nil tower reason")

print("TowerDefense/Path tests passed")
