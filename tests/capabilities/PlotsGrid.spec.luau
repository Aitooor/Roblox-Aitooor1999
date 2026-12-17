--!strict
-- Run headless: luau tests/capabilities/PlotsGrid.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Grid = require("../../src/framework/capabilities/Plots/shared/Grid")

local props = Grid.defaultProps()
Assert.equal(#props, 4, "default props has 4 items")

local lamp = Grid.getProp(props, "Lamp")
Assert.notNil(lamp, "includes Lamp")
Assert.notNil(Grid.getProp(props, "Fountain"), "includes Fountain")
Assert.notNil(Grid.getProp(props, "Statue"), "includes Statue")
Assert.notNil(Grid.getProp(props, "GardenBed"), "includes GardenBed")
Assert.equal(Grid.getProp(props, "Missing"), nil, "unknown prop returns nil")

local s1 = Grid.slotOffset(1)
local s2 = Grid.slotOffset(2)
local s4 = Grid.slotOffset(4)
Assert.equal(#s1, 3, "slotOffset returns 3 coordinates")
Assert.isTrue(s1[1] ~= s2[1], "adjacent slots differ in X")
Assert.isTrue(s1[3] ~= s4[3], "next row differs in Z")

local okPoor, reasonPoor = Grid.canPlace(0, 9, 10, lamp :: Grid.Prop)
Assert.equal(okPoor, false, "cannot place without enough coins")
Assert.equal(reasonPoor, "not enough coins", "reports insufficient coins")

local okFull, reasonFull = Grid.canPlace(9, 9, 999, lamp :: Grid.Prop)
Assert.equal(okFull, false, "cannot place when plot is full")
Assert.equal(reasonFull, "plot is full", "reports full plot")

local okPlace, reasonPlace = Grid.canPlace(2, 9, 40, lamp :: Grid.Prop)
Assert.isTrue(okPlace, "can place with exact cost and free slot")
Assert.equal(reasonPlace, nil, "no refusal reason when placeable")

local snap = Grid.snapshot(props, 9, 9)
Assert.isTrue(snap[1].Full, "snapshot marks full when at maxProps")

print("Plots/Grid tests passed")
