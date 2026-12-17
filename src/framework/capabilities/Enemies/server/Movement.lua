--!strict
-- Moves an enemy and keeps its attached parts aligned.

local Types = require(script.Parent.Types)

local Movement = {}

local function attach(enemy: Types.ActiveEnemy, name: string, base: CFrame, offset: Vector3)
    local child = enemy.part:FindFirstChild(name)
    if child and child:IsA("BasePart") then
        child.CFrame = base * CFrame.new(offset)
    end
end

function Movement.update(enemy: Types.ActiveEnemy, nextPos: Vector3, lookAt: Vector3)
    local s = enemy.sizeScale
    local targetCFrame = CFrame.lookAt(nextPos, Vector3.new(lookAt.X, nextPos.Y, lookAt.Z))
    enemy.part.CFrame = targetCFrame

    attach(enemy, "Armor", targetCFrame, Vector3.new(0, -0.4 * s, 0))
    attach(enemy, "EyeL", targetCFrame, Vector3.new(-0.6 * s, 0.85 * s, -1.5 * s))
    attach(enemy, "EyeR", targetCFrame, Vector3.new(0.6 * s, 0.85 * s, -1.5 * s))
    attach(enemy, "Crown", targetCFrame, Vector3.new(0, 2.3 * s, 0))
end

return Movement
