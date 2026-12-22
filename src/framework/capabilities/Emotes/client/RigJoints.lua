--!strict
-- Joint lookup and reset helpers for R15 procedural emotes.

local RigJoints = {}
export type Joint = Motor6D | AnimationConstraint

function RigJoints.collect(character: Model): { [string]: Joint }
    local map: { [string]: Joint } = {}
    for _, inst in ipairs(character:GetDescendants()) do
        if inst:IsA("Motor6D") or inst:IsA("AnimationConstraint") then
            map[inst.Name] = inst
        end
    end
    return map
end

function RigJoints.reset(joints: { [string]: Joint })
    for _, joint in pairs(joints) do
        if joint.Parent then
            joint.Transform = CFrame.identity
        end
    end
end

function RigJoints.apply(joints: { [string]: Joint }, pose: { [string]: any }, blend: number)
    for name, jp in pairs(pose) do
        local joint = joints[name]
        if joint and joint.Parent then
            local target = CFrame.new(0, jp.py or 0, 0) * CFrame.Angles(jp.rx, jp.ry, jp.rz)
            joint.Transform = joint.Transform:Lerp(target, blend)
        end
    end
end

return RigJoints
