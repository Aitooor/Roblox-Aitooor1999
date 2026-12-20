--!strict
-- Sweep the rider's footprint before committing a vertical target.
return function(root: BasePart, target: number): number
    local origin = root.Position
    local character = root.Parent
    if not character or target < origin.Y - 4 then
        return target
    end
    local head = character:FindFirstChild("Head")
    local margin = 2.8
    if head and head:IsA("BasePart") then
        margin = math.max(margin, head.Position.Y + head.Size.Y / 2 - origin.Y + 0.45)
    end
    local params = RaycastParams.new()
    params.FilterDescendantsInstances = { character }
    params.RespectCanCollide = true
    local height = math.max(0, target - origin.Y) + margin + 1
    local hit = workspace:Blockcast(CFrame.new(origin), Vector3.new(2.3, 0.1, 2.3), Vector3.yAxis * height, params)
    return if hit then math.min(target, origin.Y + hit.Distance - margin) else target
end
