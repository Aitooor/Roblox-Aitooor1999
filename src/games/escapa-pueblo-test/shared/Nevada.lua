-- Nieve local. La plaza sigue nevada aunque el resto del grupo esté en la casa.
return function(state)
    local V = Vector3.new
    local cloud = Instance.new("Part")
    cloud.Name = "Nevada"
    cloud.Anchored = true
    cloud.CanCollide = false
    cloud.CanTouch = false
    cloud.CanQuery = false
    cloud.CastShadow = false
    cloud.Transparency = 1
    cloud.Size = V(54, 0.2, 54)
    cloud.Parent = workspace
    local snow = Instance.new("ParticleEmitter")
    snow.Name = "Copos"
    snow.Enabled = false
    snow.EmissionDirection = Enum.NormalId.Bottom
    snow.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    snow.Rate = 98
    snow.Speed = NumberRange.new(4.3, 7.3)
    snow.Lifetime = NumberRange.new(5, 6.4)
    snow.SpreadAngle = Vector2.new(10, 10)
    snow.Acceleration = V(0.42, -0.18, 0.15)
    snow.Rotation = NumberRange.new(-180, 180)
    snow.RotSpeed = NumberRange.new(-52, 52)
    snow.Size = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.11),
        NumberSequenceKeypoint.new(0.48, 0.24, 0.095),
        NumberSequenceKeypoint.new(1, 0.12),
    })
    snow.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.09, 0.06),
        NumberSequenceKeypoint.new(0.77, 0.08),
        NumberSequenceKeypoint.new(1, 1),
    })
    snow.LightInfluence = 0.16
    snow.LightEmission = 0.14
    snow.Parent = cloud
    local arrows = {}
    for _, v in workspace.Pueblo:WaitForChild("Festival"):GetChildren() do
        if v:IsA("BasePart") and v:GetAttribute("Secuencia") then
            arrows[v] = v:GetAttribute("Secuencia")
        end
    end
    local last = 0
    game:GetService("RunService").Heartbeat:Connect(function()
        local t = os.clock()
        if t - last < 0.05 then
            return
        end
        last = t
        local cf = workspace.CurrentCamera.CFrame
        local phase = state:GetAttribute("Fase")
        local lobby = phase == "Plaza" or phase == "Grupo"
        for v, n in arrows do
            v.LocalTransparencyModifier = lobby and 0.2 - 0.2 * math.cos(t * 4 - n * 0.81) or 1
        end
        if cf.Position.X > 200 or game.Players.LocalPlayer:GetAttribute("EnCeredy") then
            if snow.Enabled then
                snow.Enabled = false
                snow:Clear()
            end
            return
        end
        local at = cf.Position + V(0, 16, 0) + cf.LookVector * V(14, 0, 14)
        local reset = not snow.Enabled or (cloud.Position - at).Magnitude > 50
        cloud.Position = at
        if reset then
            snow:Clear()
            cloud.Size = V(54, 24, 54)
            cloud.Position = at - V(0, 10, 0)
            snow:Emit(175)
            cloud.Size = V(54, 0.2, 54)
            cloud.Position = at
            snow.Enabled = true
        end
    end)
end
