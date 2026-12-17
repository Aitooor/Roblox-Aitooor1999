--!strict
-- Run headless: luau tests/capabilities/CheckpointsCourse.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Course = require("../../src/framework/capabilities/Checkpoints/shared/Course")

local gates = Course.defaultGates()
Assert.equal(#gates, 4, "defaultGates returns 4 gates")
Assert.equal(gates[1].Index, 1, "first gate has index 1")
Assert.equal(gates[4].Label, "Finish", "last gate is Finish")

-- Advancing through gates 1..3 does not complete a lap.
local g1, l1, c1 = Course.advance(0, 4, 0)
Assert.equal(g1, 1, "advance from 0 moves to 1")
Assert.equal(l1, 0, "lap count unchanged at gate 1")
Assert.equal(c1, false, "not completed at gate 1")

local g3, l3, c3 = Course.advance(2, 4, 0)
Assert.equal(g3, 3, "advance from 2 moves to 3")
Assert.equal(l3, 0, "lap count unchanged at gate 3")
Assert.equal(c3, false, "not completed at gate 3")

-- Advancing past final gate wraps to 0 and increments laps.
local g4, l4, c4 = Course.advance(3, 4, 0)
Assert.equal(g4, 0, "advance past final gate wraps to 0")
Assert.equal(l4, 1, "lap count increments on completion")
Assert.isTrue(c4, "completed flag is true on lap finish")

-- Zero total gates is handled safely.
local gz, lz, cz = Course.advance(0, 0, 2)
Assert.equal(gz, 0, "zero total keeps gate 0")
Assert.equal(lz, 2, "zero total preserves laps")
Assert.equal(cz, false, "zero total never completes")

-- Progress ratio clamping.
Assert.equal(Course.progressRatio(0, 4), 0, "0/4 is 0")
Assert.equal(Course.progressRatio(2, 4), 0.5, "2/4 is 0.5")
Assert.equal(Course.progressRatio(6, 4), 1, "ratio clamps at 1")
Assert.equal(Course.progressRatio(2, 0), 0, "zero total ratio is 0")

-- Custom config overrides defaults.
local custom = Course.normalise({
    Checkpoints = {
        Gates = {
            { Label = "Start", Position = { 0, 4, 0 } },
            { Label = "End", Position = { 0, 4, -20 } },
        },
    },
})
Assert.equal(#custom, 2, "custom config uses 2 gates")
Assert.equal(custom[2].Label, "End", "custom gate label preserved")

print("Checkpoints/Course tests passed")
