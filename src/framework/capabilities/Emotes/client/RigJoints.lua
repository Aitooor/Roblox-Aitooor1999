--!strict
-- Motor6D lookup and reset helpers for R15 procedural emotes.

local RigJoints = {}

function RigJoints.collect(character: Model): { [string]: Motor6D }
    local map: { [string]: Motor6D } = {}
    for _, inst in ipairs(character:GetDescendants()) do
        if inst:IsA("Motor6D") then
            map[inst.Name] = inst
        end
    end
    return map
end

function RigJoints.reset(joints: { [string]: Motor6D })
    for _, joint in pairs(joints) do
        if joint.Parent then
            joint.Transform = CFrame.identity
        end
    end
end

function RigJoints.apply(joints: { [string]: Motor6D }, pose: { [string]: any }, blend: number)
    for name, jp in pairs(pose) do
        local joint = joints[name]
        if joint and joint.Parent then
            local target = CFrame.new(0, jp.py or 0, 0) * CFrame.Angles(jp.rx, jp.ry, jp.rz)
            joint.Transform = joint.Transform:Lerp(target, blend)
        end
    end
end

return RigJoints
