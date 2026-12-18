--!strict
-- The built-in course, used when a game configures none.

local Types = require("./Types")

local Defaults = {}

local DEFAULT_COURSE: Types.CourseData = {
    Platforms = {
        { Id = "stage1_start", Position = { 0, 2, -20 }, Size = { 16, 2, 16 }, Color = { 70, 130, 180 } },
        { Id = "stage1_bridge", Position = { 0, 3, -36 }, Size = { 8, 2, 12 }, Color = { 85, 145, 195 } },
        { Id = "stage2_pad_a", Position = { 0, 4, -52 }, Size = { 10, 2, 10 }, Color = { 90, 160, 210 } },
        { Id = "stage2_pad_b", Position = { 0, 6, -72 }, Size = { 12, 2, 14 }, Color = { 90, 160, 210 } },
        { Id = "stage3_high", Position = { 0, 16, -94 }, Size = { 14, 2, 16 }, Color = { 120, 105, 220 } },
        { Id = "stage4_finish", Position = { 0, 16, -120 }, Size = { 20, 2, 20 }, Color = { 255, 200, 65 } },
    },
    Killbricks = {
        { Id = "lava_1", Position = { 0, 4.2, -36 }, Size = { 8, 0.8, 2.5 } },
        { Id = "lava_2", Position = { 0, 7.2, -72 }, Size = { 12, 0.8, 3 } },
        { Id = "lava_pit", Position = { 0, -4, -70 }, Size = { 40, 1, 130 } },
    },
    JumpPads = {
        { Id = "jump_1", Position = { 0, 7.3, -78 }, Size = { 6, 0.8, 6 }, BoostVelocity = 95 },
    },
    Checkpoints = {
        { Index = 1, Position = { 0, 3.5, -20 }, Size = { 6, 1, 6 }, Reward = 0, IsFinish = false },
        { Index = 2, Position = { 0, 5.5, -52 }, Size = { 6, 1, 6 }, Reward = 25, IsFinish = false },
        { Index = 3, Position = { 0, 17.5, -94 }, Size = { 6, 1, 6 }, Reward = 50, IsFinish = false },
        { Index = 4, Position = { 0, 17.5, -120 }, Size = { 8, 1, 8 }, Reward = 150, IsFinish = true },
    },
}

function Defaults.course(): Types.CourseData
    return DEFAULT_COURSE
end

return Defaults
