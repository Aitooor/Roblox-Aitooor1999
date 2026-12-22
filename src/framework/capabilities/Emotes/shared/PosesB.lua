--!strict
-- Procedural R15 joint poses (part B: VictoryPose, BrainrotVibe, Griddy, Levitate, SigmaPose).

local function j(rx: number, ry: number, rz: number, py: number?): any
    return { rx = rx, ry = ry, rz = rz, py = py }
end

return {
    VictoryPose = function(t: number)
        local p, breath = math.min(1, t * 2.5), math.sin(t * 5) * 0.06
        return {
            Root = j(-0.08 * p, 0.32 * p, 0, 0.18 * math.sin(p * math.pi)),
            Waist = j(-0.12 * p, -0.15 * p, 0.05),
            Neck = j(-0.18 * p, -0.12 * p, 0),
            RightShoulder = j(0.2, 0, 2.55 * p + breath),
            LeftShoulder = j(0.35 * p, 0.4 * p, -0.75 * p),
            LeftElbow = j(1.1 * p, 0, 0),
            LeftHip = j(0.2 * p, 0, -0.12 * p),
            RightHip = j(-0.12 * p, 0, 0.12 * p),
        }
    end,
    BrainrotVibe = function(t: number)
        local s, c = math.sin(t * 9.5), math.cos(t * 4.75)
        return {
            Root = j(0.12 * c, 0.35 * s, 0.14 * c, math.abs(s) * 0.28),
            Waist = j(0.18 * math.abs(c), -0.45 * s, 0.22 * c),
            Neck = j(0.22 * s, 0.4 * c, 0.35 * s),
            LeftShoulder = j(0.9 + 0.7 * s, 0, -1.6 + 0.55 * c),
            RightShoulder = j(0.9 - 0.7 * s, 0, 1.6 - 0.55 * c),
            LeftElbow = j(0.95 + 0.35 * c, 0, 0),
            RightElbow = j(0.95 - 0.35 * c, 0, 0),
            LeftHip = j(0.45 * math.max(0, s), 0, -0.18),
            RightHip = j(0.45 * math.max(0, -s), 0, 0.18),
            LeftKnee = j(-0.7 * math.max(0, s), 0, 0),
            RightKnee = j(-0.7 * math.max(0, -s), 0, 0),
        }
    end,
    Griddy = function(t: number)
        local s = math.sin(t * 7.2)
        return {
            Root = j(0.16, 0, 0, 0.18 * math.abs(s)),
            Waist = j(0.22, 0.18 * s, 0.08 * s),
            Neck = j(-0.18, 0, -0.06 * s),
            LeftShoulder = j(1.15 - 0.55 * s, 0.2, -0.35),
            RightShoulder = j(1.15 + 0.55 * s, -0.2, 0.35),
            LeftElbow = j(1.35 + 0.3 * s, 0, 0),
            RightElbow = j(1.35 - 0.3 * s, 0, 0),
            LeftHip = j(0.55 * math.max(0, s), 0, -0.1),
            RightHip = j(0.55 * math.max(0, -s), 0, 0.1),
            LeftKnee = j(-0.85 * math.max(0, s), 0, 0),
            RightKnee = j(-0.85 * math.max(0, -s), 0, 0),
        }
    end,
    Levitate = function(t: number)
        local f = math.sin(t * 2.6)
        return {
            Root = j(-0.15 + 0.06 * f, 0.25 * math.sin(t * 1.4), 0, 1.35 + 0.32 * f),
            Waist = j(-0.12, 0, 0.04 * f),
            Neck = j(0.18, 0, 0),
            LeftShoulder = j(0.1, 0, -0.95 - 0.15 * f),
            RightShoulder = j(0.1, 0, 0.95 + 0.15 * f),
            LeftElbow = j(0.35, 0, 0),
            RightElbow = j(0.35, 0, 0),
            LeftHip = j(-0.22, 0, -0.16),
            RightHip = j(0.35, 0, 0.18),
            LeftKnee = j(-0.25, 0, 0),
            RightKnee = j(-0.78, 0, 0),
        }
    end,
    SigmaPose = function(t: number)
        local b = math.sin(t * 2.2) * 0.05
        return {
            Root = j(0, 0.18, 0, b * 0.5),
            Waist = j(-0.08 + b, -0.12, 0.04),
            Neck = j(0.12, -0.22, -0.06 + b),
            LeftShoulder = j(0.95, 0.55, -0.18),
            RightShoulder = j(0.95, -0.55, 0.18),
            LeftElbow = j(1.25, 0, 0.45),
            RightElbow = j(1.25, 0, -0.45),
            LeftHip = j(0.08, 0, -0.14),
            RightHip = j(-0.08, 0, 0.14),
        }
    end,
}
