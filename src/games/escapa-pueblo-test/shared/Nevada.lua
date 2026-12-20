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
    for _, v in festival:GetChildren() do
        if v:IsA("BasePart") and v:GetAttribute("Secuencia") then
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
        { 6.5, 24.40 },
        { 12.2, 23.80 },
        { 18.0, 23.30 },
        { 23.8, 23.00 },
        { 30.0, 23.00 },
        { 35.8, 23.00 },
        { 41.5, 23.00 },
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
    local outlineColor = Color3.fromHex("100c20")
    local wingAngle = math.rad(50)
    for _, cfg in trailConfigs do
        for i, wp in ipairs(waypoints) do
            local px = wp[1] * cfg.xSign
            local pz = wp[2] * cfg.zSign
            local py = (math.abs(px) <= 28.5) and 0.44 or 0.24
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
                local offset = baseCF * CFrame.new(side * 0.84, 0, 0.96) * CFrame.Angles(0, -side * wingAngle, 0)
                table.insert(
                    backs,
                    makeGuidePart(
                        V(2.95, 0.08, 0.96),
                        outlineColor,
                        Enum.Material.SmoothPlastic,
                        offset * CFrame.new(0, -0.02, 0)
                    )
                )
                table.insert(neons, makeGuidePart(V(2.60, 0.11, 0.62), cfg.main, Enum.Material.Neon, offset))
            end
            local coreCF = baseCF * CFrame.new(0, 0.03, -0.18) * CFrame.Angles(0, math.rad(45), 0)
            local core = makeGuidePart(V(0.88, 0.13, 0.88), cfg.core, Enum.Material.Neon, coreCF)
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

    -- Upgrade all 4 Plaza shop floor pads (outer breathing halo, orbiting diamonds, double forward chevron, rising ring).
    local shopConfigs = {
        { name = "RULETA", main = Color3.fromHex("a864ff"), core = Color3.fromHex("ebd6ff") },
        { name = "DISFRACES", main = Color3.fromHex("ff4d84"), core = Color3.fromHex("ffd4e5") },
        { name = "HUEVOS Y COFRES", main = Color3.fromHex("1ae6d2"), core = Color3.fromHex("cafffa") },
        { name = "PASE DE BATALLA", main = Color3.fromHex("ff9d3b"), core = Color3.fromHex("ffe4b8") },
    }
    local shopPads = {}
    local feria = workspace.Pueblo:FindFirstChild("Feria")
    if feria then
        for _, scfg in shopConfigs do
            local booth = feria:FindFirstChild(scfg.name)
            local entrada = booth and booth:FindFirstChild("Entrada")
            local tarima = booth and booth:FindFirstChild("Tarima")
            if booth and entrada and tarima then
                for _, ch in booth:GetChildren() do
                    if ch:IsA("BasePart") and ch.Name == "Marca" then
                        ch.LocalTransparencyModifier = 1
                    end
                end
                local center = V(entrada.Position.X, 0.34, entrada.Position.Z)
                local dir = V(tarima.Position.X - center.X, 0, tarima.Position.Z - center.Z).Unit
                local baseCF = CFrame.lookAt(center, center + dir)
                local cylRot = CFrame.Angles(0, 0, math.rad(90))
                local halo = makeGuidePart(
                    V(0.06, 6.85, 6.85),
                    scfg.main,
                    Enum.Material.Neon,
                    CFrame.new(center - V(0, 0.14, 0)) * cylRot
                )
                halo.Shape = Enum.PartType.Cylinder
                local ringBase = CFrame.new(center + V(0, 0.08, 0)) * cylRot
                local ring = makeGuidePart(V(0.08, 5.75, 5.75), scfg.main, Enum.Material.Neon, ringBase)
                ring.Shape = Enum.PartType.Cylinder
                local orbs = {}
                for k = 1, 4 do
                    local orb = makeGuidePart(
                        V(0.46, 0.08, 0.46),
                        scfg.core,
                        Enum.Material.Neon,
                        CFrame.new(center)
                    )
                    table.insert(orbs, { part = orb, phase = (k - 1) * math.pi * 0.5 })
                end
                local padChevs = {}
                for s = 1, 2 do
                    local cOrigin = baseCF * CFrame.new(0, 0.02, 0.65 - (s - 1) * 1.15)
                    local pBacks = {}
                    local pNeons = {}
                    for side = -1, 1, 2 do
                        local off = cOrigin * CFrame.new(side * 0.62, 0, 0.46) * CFrame.Angles(0, -side * wingAngle, 0)
                        table.insert(
                            pBacks,
                            makeGuidePart(
                                V(1.65, 0.05, 0.58),
                                outlineColor,
                                Enum.Material.SmoothPlastic,
                                off * CFrame.new(0, -0.02, 0)
                            )
                        )
                        table.insert(pNeons, makeGuidePart(V(1.45, 0.08, 0.36), scfg.main, Enum.Material.Neon, off))
                    end
                    local pCoreCF = cOrigin * CFrame.new(0, 0.02, -0.14) * CFrame.Angles(0, math.rad(45), 0)
                    local pCore = makeGuidePart(V(0.50, 0.09, 0.50), scfg.core, Enum.Material.Neon, pCoreCF)
                    table.insert(padChevs, { seq = s, backs = pBacks, neons = pNeons, core = pCore })
                end
                table.insert(shopPads, {
                    center = center,
                    halo = halo,
                    ring = ring,
                    ringBase = ringBase,
                    orbs = orbs,
                    chevs = padChevs,
                })
            end
        end
    end

    local last = 0
    local wasLobby = nil
    local wasShowShops = nil
    local moveParts = {}
    local moveCFrames = {}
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
        local showShops = lobby and feria ~= nil and feria.Parent == workspace.Pueblo
        local mCount = 0
        if not showShops then
            if wasShowShops ~= false then
                wasShowShops = false
                for _, pad in shopPads do
                    pad.halo.LocalTransparencyModifier = 1
                    pad.ring.LocalTransparencyModifier = 1
                    for _, o in pad.orbs do
                        o.part.LocalTransparencyModifier = 1
                    end
                    for _, pc in pad.chevs do
                        for _, b in pc.backs do
                            b.LocalTransparencyModifier = 1
                        end
                        for _, n in pc.neons do
                            n.LocalTransparencyModifier = 1
                        end
                        pc.core.LocalTransparencyModifier = 1
                    end
                end
            end
        else
            wasShowShops = true
            for _, pad in shopPads do
                local breath = 0.5 + 0.5 * math.sin(t * 2.8)
                pad.halo.LocalTransparencyModifier = 0.45 - 0.25 * breath
                local cycle = (t * 0.65) % 1
                mCount += 1
                moveParts[mCount] = pad.ring
                moveCFrames[mCount] = pad.ringBase + V(0, cycle * 0.77, 0)
                pad.ring.LocalTransparencyModifier = 0.52 + 0.48 * cycle
                for _, o in pad.orbs do
                    local ang = t * 1.45 + o.phase
                    local opos = pad.center + V(math.cos(ang) * 2.35, 0.04, math.sin(ang) * 2.35)
                    mCount += 1
                    moveParts[mCount] = o.part
                    moveCFrames[mCount] = CFrame.new(opos) * CFrame.Angles(0, -ang + math.rad(45), 0)
                    o.part.LocalTransparencyModifier = 0.15
                end
                for _, pc in pad.chevs do
                    local w = 0.5 + 0.5 * math.cos(t * 5.0 - pc.seq * 1.2)
                    for _, b in pc.backs do
                        b.LocalTransparencyModifier = 0.18
                    end
                    for _, n in pc.neons do
                        n.LocalTransparencyModifier = 0.52 - 0.52 * (w ^ 1.5)
                    end
                    pc.core.LocalTransparencyModifier = 0.80 - 0.80 * (w ^ 2.2)
                end
            end
        end
        if not lobby then
            if wasLobby ~= false then
                wasLobby = false
                for _, ch in chevrons do
                    for _, b in ch.backs do
                        b.LocalTransparencyModifier = 1
                    end
                    for _, n in ch.neons do
                        n.LocalTransparencyModifier = 1
                    end
                    ch.core.LocalTransparencyModifier = 1
                end
            end
        else
            wasLobby = true
            for _, ch in chevrons do
                local w = 0.5 + 0.5 * math.cos(t * 5.2 - ch.seq * 0.75)
                local lift = w * 0.07
                local neonTrans = 0.22 - 0.22 * (w ^ 1.4)
                local coreTrans = 0.40 - 0.40 * (w ^ 1.8)
                for _, b in ch.backs do
                    b.LocalTransparencyModifier = 0.06
                end
                for idx, n in ch.neons do
                    n.LocalTransparencyModifier = neonTrans
                    mCount += 1
                    moveParts[mCount] = n
                    moveCFrames[mCount] = ch.neonBase[idx] + V(0, lift, 0)
                end
                ch.core.LocalTransparencyModifier = coreTrans
                mCount += 1
                moveParts[mCount] = ch.core
                moveCFrames[mCount] = ch.coreBase + V(0, lift, 0)
            end
        end
        if mCount > 0 then
            for i = mCount + 1, #moveParts do
                moveParts[i] = nil
                moveCFrames[i] = nil
            end
            workspace:BulkMoveTo(moveParts, moveCFrames, Enum.BulkMoveMode.FireCFrameChanged)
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
