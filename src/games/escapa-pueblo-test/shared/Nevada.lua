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
    local festival = workspace.Pueblo:WaitForChild("Festival")
    local legacyArrows = {}
    for _, v in festival:GetChildren() do
        if v:IsA("BasePart") and v:GetAttribute("Secuencia") then
            table.insert(legacyArrows, v)
            v.LocalTransparencyModifier = 1
        end
    end

    -- 3 animated high-contrast neon chevron trails guiding players to Casa 3, Casa 2, and Casa 7.
    local oldGuides = festival:FindFirstChild("GuiasPuertas")
    if oldGuides then
        oldGuides:Destroy()
    end
    local guideFolder = Instance.new("Folder")
    guideFolder.Name = "GuiasPuertas"
    guideFolder.Parent = festival

    local waypoints = {
        { 5.9, 28.85 },
        { 11.8, 26.65 },
        { 17.6, 25.15 },
        { 23.5, 24.05 },
        { 29.4, 23.45 },
        { 35.2, 23.15 },
        { 41.1, 23.05 },
        { 47.0, 23.00 },
    }
    local trailConfigs = {
        { xSign = -1, zSign = 1, main = Color3.fromHex("ff334b"), core = Color3.fromHex("ffd166") }, -- Casa 3 Roja
        { xSign = -1, zSign = -1, main = Color3.fromHex("a259ff"), core = Color3.fromHex("e6ccff") }, -- Casa 2 Ceredy
        { xSign = 1, zSign = 1, main = Color3.fromHex("18d8ff"), core = Color3.fromHex("c4ffff") }, -- Casa 7 Ciudad
    }
    local function makeGuidePart(size, color, material, cf)
        local part = Instance.new("Part")
        part.Anchored = true
        part.CanCollide = false
        part.CanTouch = false
        part.CanQuery = false
        part.CastShadow = false
        part.Size = size
        part.Color = color
        part.Material = material
        part.CFrame = cf
        part.Parent = guideFolder
        return part
    end

    local chevrons = {}
    local outlineColor = Color3.fromHex("121024")
    local wingAngle = math.rad(38)
    for _, cfg in trailConfigs do
        for i, wp in ipairs(waypoints) do
            local px = wp[1] * cfg.xSign
            local pz = wp[2] * cfg.zSign
            local py = (math.abs(px) <= 25) and 0.45 or 0.24
            local nx, nz
            if i < #waypoints then
                nx = waypoints[i + 1][1] * cfg.xSign
                nz = waypoints[i + 1][2] * cfg.zSign
            else
                nx = 61.9 * cfg.xSign
                nz = 23.0 * cfg.zSign
            end
            local dir = V(nx - px, 0, nz - pz).Unit
            local baseCF = CFrame.lookAt(V(px, py, pz), V(px + dir.X, py, pz + dir.Z))
            local backs = {}
            local neons = {}
            for side = -1, 1, 2 do
                local offset = baseCF * CFrame.new(side * 0.92, 0, 0.72) * CFrame.Angles(0, -side * wingAngle, 0)
                table.insert(
                    backs,
                    makeGuidePart(
                        V(2.75, 0.06, 0.88),
                        outlineColor,
                        Enum.Material.SmoothPlastic,
                        offset * CFrame.new(0, -0.02, 0)
                    )
                )
                table.insert(neons, makeGuidePart(V(2.45, 0.09, 0.56), cfg.main, Enum.Material.Neon, offset))
            end
            local coreCF = baseCF * CFrame.new(0, 0.02, -0.25) * CFrame.Angles(0, math.rad(45), 0)
            local core = makeGuidePart(V(0.75, 0.11, 0.75), cfg.core, Enum.Material.Neon, coreCF)
            table.insert(chevrons, {
                seq = i,
                backs = backs,
                neons = neons,
                core = core,
                neonBase = { neons[1].CFrame, neons[2].CFrame },
                coreBase = coreCF,
            })
        end
    end

    local last = 0
    game:GetService("RunService").Heartbeat:Connect(function()
        local t = os.clock()
        if t - last < 0.04 then
            return
        end
        last = t
        local cf = workspace.CurrentCamera.CFrame
        local phase = state:GetAttribute("Fase")
        local inArena = cf.Position.X > 200 or game.Players.LocalPlayer:GetAttribute("EnCeredy")
        local lobby = (phase == "Plaza" or phase == "Grupo") and not inArena
        for _, v in legacyArrows do
            v.LocalTransparencyModifier = 1
        end
        for _, ch in chevrons do
            if not lobby then
                for _, b in ch.backs do
                    b.LocalTransparencyModifier = 1
                end
                for _, n in ch.neons do
                    n.LocalTransparencyModifier = 1
                end
                ch.core.LocalTransparencyModifier = 1
            else
                local w = 0.5 + 0.5 * math.cos(t * 5.2 - ch.seq * 0.75)
                local lift = w * 0.05
                local neonTrans = 0.58 - 0.58 * (w ^ 1.6)
                local coreTrans = 0.85 - 0.85 * (w ^ 2.4)
                for _, b in ch.backs do
                    b.LocalTransparencyModifier = 0.18
                end
                for idx, n in ch.neons do
                    n.LocalTransparencyModifier = neonTrans
                    n.CFrame = ch.neonBase[idx] + V(0, lift, 0)
                end
                ch.core.LocalTransparencyModifier = coreTrans
                ch.core.CFrame = ch.coreBase + V(0, lift, 0)
            end
        end
        if inArena then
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
