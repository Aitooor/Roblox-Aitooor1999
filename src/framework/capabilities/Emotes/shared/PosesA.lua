--!strict
-- Procedural R15 joint poses (part A: Wave, JumpJoy, DiscoDance, Spin, Floss).

local function j(rx: number, ry: number, rz: number, py: number?): any
    return { rx = rx, ry = ry, rz = rz, py = py }
end

return {
    Wave = function(t: number)
        local w = math.sin(t * 10)
        return {
            Waist = j(0.04, 0.12, -0.06),
            Neck = j(-0.08, -0.1, 0.08 * math.sin(t * 5)),
            RightShoulder = j(0.25, 0, 2.35 + 0.28 * w),
            RightElbow = j(0.2, 0, 0.35 + 0.32 * w),
            LeftShoulder = j(0.1, 0, -0.22),
            LeftElbow = j(0.25, 0, 0),
        }
    end,
    JumpJoy = function(t: number)
        local h = math.abs(math.sin(t * 5.2))
        return {
            Root = j(-0.12 * h, 0, 0, h * 0.9),
            Waist = j(-0.08, 0, 0.08 * math.sin(t * 5.2)),
            LeftShoulder = j(0, 0, -2.2 - 0.35 * h),
            RightShoulder = j(0, 0, 2.2 + 0.35 * h),
            LeftHip = j(0.35 * h, 0, -0.18 * h),
            RightHip = j(0.35 * h, 0, 0.18 * h),
            LeftKnee = j(-0.65 * h, 0, 0),
            RightKnee = j(-0.65 * h, 0, 0),
        }
    end,
    DiscoDance = function(t: number)
        local b, c = math.sin(t * 6.5), math.cos(t * 6.5)
        return {
            Root = j(0, 0.22 * b, 0, math.abs(c) * 0.16),
            Waist = j(0.08 * math.abs(b), -0.28 * b, 0.14 * c),
            Neck = j(0.08 * c, 0.2 * b, -0.1 * c),
            RightShoulder = j(0.2, 0, 2.15 + 0.45 * b),
            RightElbow = j(0.25, 0, 0.25 * math.abs(b)),
            LeftShoulder = j(0.35, 0.25, -0.45 - 0.35 * c),
            LeftElbow = j(0.85, 0, 0),
            LeftHip = j(0.25 * b, 0, -0.08),
            RightHip = j(-0.25 * b, 0, 0.08),
            LeftKnee = j(-0.22 * math.abs(b), 0, 0),
            RightKnee = j(-0.22 * math.abs(c), 0, 0),
        }
    end,
    Spin = function(t: number)
        local a = (t * 6.8) % (math.pi * 2)
        return {
            Root = j(0, a, 0, 0.25 + 0.1 * math.sin(t * 8)),
            LeftShoulder = j(0, 0, -1.45),
            RightShoulder = j(0, 0, 1.45),
            LeftElbow = j(0.2, 0, 0),
            RightElbow = j(0.2, 0, 0),
            LeftHip = j(0.22, 0, -0.15),
            RightHip = j(-0.18, 0, 0.15),
            LeftKnee = j(-0.25, 0, 0),
            RightKnee = j(-0.15, 0, 0),
        }
    end,
    Floss = function(t: number)
        local s, c, f = math.sin(t * 8.2), math.cos(t * 8.2), math.sin(t * 4.1)
        return {
            Root = j(0, 0.1 * s, 0.12 * s, math.abs(c) * 0.08),
            Waist = j(0.06, -0.22 * s, -0.24 * s),
            LeftShoulder = j(0.55 * f, 0.45 * s, -0.22 + 0.85 * s),
            RightShoulder = j(0.55 * f, 0.45 * s, 0.22 + 0.85 * s),
            LeftElbow = j(0.25, 0, 0),
            RightElbow = j(0.25, 0, 0),
            LeftHip = j(0.12, 0, 0.18 * s),
            RightHip = j(0.12, 0, 0.18 * s),
        }
    end,
}
