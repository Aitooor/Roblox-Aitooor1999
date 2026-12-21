--!strict
-- Builds lightweight 3D pet models for the player's following Brainrot squad.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

return function(b: any, m: any): Model
    local model = Instance.new("Model")
    model.Name = "FollowPet_" .. tostring(b.id)
    local meshes = ReplicatedStorage:FindFirstChild("GameMeshes")
    local tpl = if meshes then meshes:FindFirstChild("BrainrotPet") else nil
    local col = Color3.fromRGB(b.color[1], b.color[2], b.color[3])
    if tpl then
        local c = tpl:Clone()
        for _, d in ipairs(c:GetDescendants()) do
            if d:IsA("BasePart") then
                d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = true, false, false, false
            end
        end
        c.Parent = model
        return model
    end
    local body = Instance.new("Part")
    body.Size, body.Shape = Vector3.new(1.7, 1.7, 1.7), Enum.PartType.Ball
    body.Anchored, body.CanCollide, body.CanTouch, body.CanQuery = true, false, false, false
    body.Color = col
    body.Material = if m and m.id ~= "normal" then Enum.Material.Neon else Enum.Material.SmoothPlastic
    body.Parent = model
    model.PrimaryPart = body
    for _, side in { -1, 1 } do
        local eye = Instance.new("Part")
        eye.Size, eye.Shape = Vector3.new(0.45, 0.5, 0.25), Enum.PartType.Ball
        eye.Anchored, eye.CanCollide, eye.CanTouch, eye.CanQuery = true, false, false, false
        eye.Color, eye.CFrame, eye.Parent = Color3.new(1, 1, 1), CFrame.new(side * 0.35, 0.22, -0.72), body
    end
    return model
end
