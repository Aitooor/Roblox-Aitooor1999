--!strict
return function(plot: any, name: string, i: number, mut: any): Part
    local part = Instance.new("Part")
    part.Name = name
    part.Shape = Enum.PartType.Ball
    part.Size = Vector3.new(4.2, 4.2, 4.2)
    part.Position = plot.meteorZone + Vector3.new((i - 2) * 5.2, 0, math.sin(i * 1.4) * 4)
    part.Anchored = true
    part.Material = Enum.Material.Neon
    part.Color = Color3.fromRGB(mut.color[1], mut.color[2], mut.color[3])
    part:SetAttribute("MutationId", mut.id)
    part:SetAttribute("IsMeteor", true)
    local landing = part.Position
    part.Position += Vector3.new(0, 32, 0)
    part.CanCollide = false
    local left = Instance.new("Attachment")
    left.Position = Vector3.new(-1.25, 0, 0)
    left.Parent = part
    local right = Instance.new("Attachment")
    right.Position = Vector3.new(1.25, 0, 0)
    right.Parent = part
    local trail = Instance.new("Trail")
    trail.Attachment0 = left
    trail.Attachment1 = right
    trail.FaceCamera = true
    trail.Lifetime = 0.32
    trail.LightEmission = 1
    trail.Color = ColorSequence.new(Color3.new(1, 1, 1), part.Color)
    trail.Transparency = NumberSequence.new(0.1, 1)
    trail.WidthScale = NumberSequence.new(1, 0)
    trail.Parent = part
    part.Parent = plot.folder
    game:GetService("Debris"):AddItem(trail, 1)
    local tween = game:GetService("TweenService")
    tween
        :Create(
            part,
            TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
            { CFrame = CFrame.new(landing) }
        )
        :Play()
    for index = 1, 5 do
        local shard = Instance.new("Part")
        shard.Name = "Crystal"
        shard.CanCollide = false
        shard.CanTouch = false
        shard.CanQuery = false
        shard.Massless = true
        shard.Size = Vector3.new(1, 2.4 + index % 3 * 0.5, 1)
        shard.Color = part.Color:Lerp(Color3.new(0.1, 0.06, 0.24), 0.25 + index * 0.09)
        shard.Material = Enum.Material.Slate
        shard.CFrame = part.CFrame
            * CFrame.Angles(0, index * 1.257, 0)
            * CFrame.new(0, 0.5, 1.58)
            * CFrame.Angles(0.65, 0, 0)
        local weld = Instance.new("WeldConstraint")
        weld.Part0 = part
        weld.Part1 = shard
        weld.Parent = shard
        shard.Parent = part
    end
    return part
end
