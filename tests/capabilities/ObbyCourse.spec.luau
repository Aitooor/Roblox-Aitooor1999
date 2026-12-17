--!strict
-- Run headless: luau tests/capabilities/ObbyCourse.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Course = require("../../src/framework/capabilities/Obby/shared/Course")

local courseA = Course.normalise(nil)
local courseB = Course.normalise(nil)

Assert.equal(#courseA.Platforms, #courseB.Platforms, "default course platforms are deterministic")
Assert.equal(#courseA.Checkpoints, 4, "default course has 4 checkpoints")
Assert.equal(courseA.Checkpoints[4].IsFinish, true, "last checkpoint is finish")
Assert.equal(courseA.Platforms[1].Id, courseB.Platforms[1].Id, "platform ids match deterministically")

local pos1 = Course.checkpointPosition(courseA, 1)
Assert.equal(pos1[1], 0, "checkpoint 1 X matches")
Assert.equal(pos1[2], 7.5, "checkpoint 1 spawn Y is +4 above pad")
Assert.equal(pos1[3], -20, "checkpoint 1 Z matches")

Assert.isTrue(Course.canAdvanceCheckpoint(1, 2), "can advance from 1 to 2")
Assert.equal(Course.canAdvanceCheckpoint(2, 2), false, "cannot advance to same checkpoint")
Assert.equal(Course.canAdvanceCheckpoint(3, 2), false, "cannot regress checkpoint")

Assert.equal(Course.checkpointReward(courseA, 2), 25, "checkpoint 2 grants 25 coins")
Assert.equal(Course.checkpointReward(courseA, 4), 150, "finish checkpoint grants 150 coins")
Assert.equal(Course.checkpointReward(courseA, 99), 0, "unknown checkpoint grants 0")

local custom = Course.normalise({
    Obby = {
        Platforms = { { Id = "p1", Position = { 0, 2, 0 }, Size = { 10, 2, 10 } } },
        Killbricks = {},
        JumpPads = { { Id = "j1", Position = { 0, 3, 0 }, Size = { 4, 1, 4 }, BoostVelocity = 120 } },
        Checkpoints = {
            { Index = 2, Position = { 0, 4, -20 }, Size = { 6, 1, 6 }, Reward = 40, IsFinish = true },
            { Index = 1, Position = { 0, 4, 0 }, Size = { 6, 1, 6 }, Reward = 0, IsFinish = false },
        },
    },
})
Assert.equal(#custom.Platforms, 1, "custom platforms override defaults")
Assert.equal(custom.Checkpoints[1].Index, 1, "checkpoints are sorted by Index")
Assert.equal(custom.JumpPads[1].BoostVelocity, 120, "custom jump pad boost preserved")

local function rejects(value: any): boolean
    local ok = pcall(function()
        Course.normalise(value)
    end)
    return not ok
end

Assert.isTrue(rejects({ Obby = { Checkpoints = {} } }), "rejects empty checkpoints")
Assert.isTrue(
    rejects({
        Obby = {
            Checkpoints = {
                { Index = 1, Position = { 0, 0, 0 }, Size = { 4, 1, 4 } },
                { Index = 1, Position = { 0, 0, -10 }, Size = { 4, 1, 4 } },
            },
        },
    }),
    "rejects duplicate checkpoint index"
)
Assert.isTrue(rejects({ Obby = { Platforms = { { Id = "bad", Size = { 0, 2, 2 } } } } }), "rejects zero platform size")

print("Obby/Course tests passed")
