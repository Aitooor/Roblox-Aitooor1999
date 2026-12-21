--!strict
-- Builds expressive 3D pet models with bright eyes and mutation glow for the player's squad.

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
        local prim = c:FindFirstChildWhichIsA("BasePart", true)
        c.Parent = model
        if prim then
            model.PrimaryPart = prim
        end
        return model
    end
    local body = Instance.new("Part")
    body.Size, body.Shape = Vector3.new(2.0, 2.0, 2.0), Enum.PartType.Ball
    body.Anchored, body.CanCollide, body.CanTouch, body.CanQuery = true, false, false, false
    body.Color = col
    body.Material = if m and m.id ~= "normal" then Enum.Material.Neon else Enum.Material.SmoothPlastic
    body.Parent = model
    model.PrimaryPart = body
    if m and m.id ~= "normal" then
        local light = Instance.new("PointLight")
        light.Color, light.Brightness, light.Range, light.Parent = col, 1.4, 8, body
    end
    for _, side in { -1, 1 } do
        local eye = Instance.new("Part")
        eye.Size, eye.Shape = Vector3.new(0.55, 0.62, 0.25), Enum.PartType.Ball
        eye.Anchored, eye.CanCollide, eye.CanTouch, eye.CanQuery = true, false, false, false
        eye.Color, eye.CFrame, eye.Parent =
            Color3.new(1, 1, 1), body.CFrame * CFrame.new(side * 0.42, 0.28, -0.82), body
        local pupil = Instance.new("Part")
        pupil.Size, pupil.Shape = Vector3.new(0.28, 0.34, 0.14), Enum.PartType.Ball
        pupil.Anchored, pupil.CanCollide, pupil.CanTouch, pupil.CanQuery = true, false, false, false
        pupil.Color, pupil.CFrame, pupil.Parent = Color3.fromRGB(20, 18, 38), eye.CFrame * CFrame.new(0, 0, -0.1), body
    end
    return model
end
