--!strict
-- Spawns a faceted cosmic crystal cluster meteor with PointLight and mutation label.

local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")

local function addLabel(part: BasePart, mut: any, color: Color3)
    local gui = Instance.new("BillboardGui")
    gui.Size = UDim2.fromOffset(124, 34)
    gui.StudsOffset = Vector3.new(0, 4.1, 0)
    gui.MaxDistance = 75
    gui.Parent = part
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.fromScale(1, 1)
    lbl.BackgroundColor3 = Color3.fromRGB(16, 14, 42)
    lbl.BackgroundTransparency = 0.15
    lbl.TextColor3 = color
    lbl.Font = Enum.Font.GothamBlack
    lbl.TextScaled = true
    lbl.Text = string.upper(tostring(mut.id)) .. " x" .. tostring(mut.mult)
    lbl.Parent = gui
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = lbl
    local stroke = Instance.new("UIStroke")
    stroke.Color = color
    stroke.Thickness = 2
    stroke.Parent = lbl
end

return function(plot: any, name: string, i: number, mut: any): Part
    local color = Color3.fromRGB(mut.color[1], mut.color[2], mut.color[3])
    local part = Instance.new("Part")
    part.Name = name
    part.Shape = Enum.PartType.Ball
    part.Size = Vector3.new(4.2, 4.2, 4.2)
    local landing = plot.meteorZone + Vector3.new((i - 2) * 5.2, 0, math.sin(i * 1.4) * 4)
    part.Position = landing + Vector3.new(0, 32, 0)
    part.Anchored = true
    part.CanCollide = false
    part.Material = Enum.Material.Neon
    part.Color = color
    part:SetAttribute("MutationId", mut.id)
    part:SetAttribute("IsMeteor", true)
    local meshes = game:GetService("ReplicatedStorage"):FindFirstChild("GameMeshes")
    local rockTpl = if meshes then meshes:FindFirstChild("MeteorRock") else nil
    if rockTpl then
        local vis = rockTpl:Clone()
        if vis:IsA("Model") then
            vis:PivotTo(part.CFrame)
        elseif vis:IsA("BasePart") then
            vis.CFrame = part.CFrame
        end
        vis.Parent, part.Transparency = part, 0.85
    end

    local light = Instance.new("PointLight")
    light.Color, light.Brightness, light.Range = color, 2.2, 16
    light.Parent = part

    local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
    a0.Position, a1.Position = Vector3.new(-1.3, 0, 0), Vector3.new(1.3, 0, 0)
    a0.Parent, a1.Parent = part, part
    local trail = Instance.new("Trail")
    trail.Attachment0, trail.Attachment1 = a0, a1
    trail.FaceCamera, trail.Lifetime, trail.LightEmission = true, 0.34, 1
    trail.Color = ColorSequence.new(Color3.new(1, 1, 1), color)
    trail.Transparency = NumberSequence.new(0.08, 1)
    trail.WidthScale = NumberSequence.new(1, 0)
    trail.Parent = part
    Debris:AddItem(trail, 1)

    for index = 1, 3 do
        local shard = Instance.new("Part")
        shard.Name = "NeonShard" .. tostring(index)
        shard.CanCollide, shard.CanTouch, shard.CanQuery, shard.Massless = false, false, false, true
        shard.Size = Vector3.new(1.05, 3.2 + (index % 2) * 0.7, 1.05)
        shard.Color = color:Lerp(Color3.new(1, 1, 1), 0.18)
        shard.Material = Enum.Material.Neon
        local yaw = index * (math.pi * 2 / 3)
        shard.CFrame = part.CFrame * CFrame.Angles(0, yaw, 0) * CFrame.new(0, 0.7, 1.4) * CFrame.Angles(0.55, 0, 0.18)
        local weld = Instance.new("WeldConstraint")
        weld.Part0, weld.Part1 = part, shard
        weld.Parent = shard
        shard.Parent = part
    end

    addLabel(part, mut, color)
    part.Parent = plot.folder
    TweenService
        :Create(
            part,
            TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
            { CFrame = CFrame.new(landing) }
        )
        :Play()
    return part
end
