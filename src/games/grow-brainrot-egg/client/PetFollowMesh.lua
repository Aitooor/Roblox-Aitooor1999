--!strict
-- Clones chunky 3D Brainrot meshes (Cat, Dino, Alien) tinted by species and mutation glow.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MESH_NAMES = { "BrainrotCat", "BrainrotDino", "BrainrotAlien" }

local function pickMeshName(id: any): string
    local s = tostring(id)
    local sum = 0
    for i = 1, #s do
        sum += string.byte(s, i)
    end
    return MESH_NAMES[(sum % #MESH_NAMES) + 1]
end

return function(b: any, m: any): Model
    local model = Instance.new("Model")
    model.Name = "FollowPet_" .. tostring(b.id)
    local meshes = ReplicatedStorage:FindFirstChild("GameMeshes")
    local tpl = if meshes then meshes:FindFirstChild(pickMeshName(b.id)) else nil
    local col = Color3.fromRGB(b.color[1], b.color[2], b.color[3])
    if tpl and tpl:IsA("Model") then
        local c = tpl:Clone()
        for _, d in ipairs(c:GetDescendants()) do
            if d:IsA("BasePart") then
                d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = true, false, false, false
                d.Color = d.Color:Lerp(col, 0.35)
            end
        end
        local prim = c:FindFirstChildWhichIsA("BasePart", true)
        c.Parent = model
        if prim then
            model.PrimaryPart = prim
            if m and m.id ~= "normal" then
                local hl = Instance.new("Highlight")
                hl.FillColor, hl.OutlineColor, hl.FillTransparency, hl.Parent = col, Color3.new(1, 1, 1), 0.72, model
            end
        end
        return model
    end
    local body = Instance.new("Part")
    body.Size, body.Shape = Vector3.new(2.0, 2.0, 2.0), Enum.PartType.Ball
    body.Anchored, body.CanCollide, body.CanTouch, body.CanQuery = true, false, false, false
    body.Color, body.Material = col, Enum.Material.SmoothPlastic
    body.Parent = model
    model.PrimaryPart = body
    return model
end
