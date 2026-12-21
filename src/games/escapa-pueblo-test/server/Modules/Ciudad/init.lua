local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Chance = require(RS.Framework.Capability.ReceiptLedger.SecondChance)
local Grid = require(script.Grid)
local District = require(script.District)
local build = require(script.City)
local Progreso = require(script.Parent.Progreso)
local V, C = Vector3.new, CFrame.new
local roles = { "Ciudadano", "Guardia" }
local colors = { "63f4b8", "59cdfc" }
local function outfit(char, role, hasFlashlight)
    local kit = Instance.new("Folder")
    kit.Name = "Brigada"
    kit.Parent = char
    local function attach(body, size, offset, color)
        if not body then
            return
        end
        local p = Instance.new("Part")
        p.Color = Color3.fromHex(color)
        p.Size = size
        p.CanCollide = false
        p.CanTouch = false
        p.CanQuery = false
        p.Massless = true
        p.CFrame = body.CFrame * C(offset)
        p.Parent = kit
        local weld = Instance.new("WeldConstraint")
        weld.Part0 = body
        weld.Part1 = p
        weld.Parent = p
        return p
    end
    local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
    local head = char:FindFirstChild("Head")
    if torso then
        local w = torso.Size.X + 0.19
        local d = torso.Size.Z + 0.26
        attach(torso, V(w, 1.56, d), V(0, 0, 0), if role == 2 then "20334c" else "2b3847")
        for _, s in { -1, 1 } do
            attach(torso, V(0.23, 1.6, d + 0.05), V(w * 0.31 * s, 0, 0), colors[role]).Material = Enum.Material.Neon
        end
        attach(torso, V(1.34, 1.48, 0.65), V(0, 0, d * 0.5 + 0.29), "1b2230")
    end
    if head and role == 2 then
        attach(head, V(1.52, 0.59, 1.49), V(0, 0.52, 0), "14273d")
        attach(head, V(1.65, 0.12, 1.86), V(0, 0.29, -0.15), colors[2])
    end
    local beam = nil
    if torso and hasFlashlight then
        local lamp = attach(torso, V(0.42, 0.42, 1.15), V(0.95, 0.2, -1.05), "1c202c")
        if lamp then
            lamp.Name = "Linterna"
            local lens = attach(torso, V(0.36, 0.36, 0.12), V(0.95, 0.2, -1.65), "fff4b8")
            if lens then
                lens.Material = Enum.Material.Neon
            end
            beam = Instance.new("SpotLight")
            beam.Name = "LinternaBeam"
            beam.Face = Enum.NormalId.Front
            beam.Angle = 54
            beam.Range = 52
            beam.Brightness = 8
            beam.Color = Color3.fromHex("fff6d2")
            beam.Shadows = false
            beam.Enabled = false
            beam.Parent = lamp
        end
    end
    return kit, beam
end
local function gate(town)
    local houses = town:WaitForChild("Casas")
    local festival = town:FindFirstChild("Festival")
    local door = town:FindFirstChild("Ciudad", true)
    if door and not door:IsA("BasePart") then
        door = door:FindFirstChild("Entrada")
    end
    local labels = {}
    if festival then
        for _, obj in festival:GetDescendants() do
            if obj:IsA("TextLabel") and string.find(string.upper(obj.Text), "CIUDAD", 1, true) then
                local board = obj:FindFirstAncestorWhichIsA("BasePart")
                if board then
                    table.insert(labels, board)
                end
            end
        end
    end
    local best = 16
    for _, house in houses:GetChildren() do
        local entry = house:FindFirstChild("Entrada")
        if not entry or house.Name == "Casa 2" or house.Name == "Casa 3" then
            continue
        end
        for _, board in labels do
            local dist = (board.Position - entry.Position).Magnitude
            if dist < best then
                best = dist
                door = entry
            end
        end
    end
    if not door and festival then
        local house = houses:FindFirstChild("Casa 7")
        local entry = house and house:FindFirstChild("Entrada")
        if entry and not entry:FindFirstChildOfClass("ProximityPrompt") then
            for _, obj in festival:GetChildren() do
                if obj:IsA("BasePart") and obj.Name == "Nombre" and (obj.Position - entry.Position).Magnitude < 16 then
                    local text = obj:FindFirstChildWhichIsA("TextLabel", true)
                    local upper = if text then text.Text:upper() else ""
                    if upper:find("XIMAMENTE", 1, true) or upper:find("CIUDAD", 1, true) then
                        door = entry
                        text.Text = "CIUDAD"
                    end
                end
            end
        end
    end
    if door and festival then
        for _, obj in festival:GetChildren() do
            if obj:IsA("BasePart") and obj.Name == "Clausura" and (obj.Position - door.Position).Magnitude < 10 then
                obj:Destroy()
            elseif obj:IsA("BasePart") and obj.Name == "Misterio" and (obj.Position - door.Position).Magnitude < 16 then
                local icon = obj:FindFirstChildWhichIsA("TextLabel", true)
                if icon then
                    icon.Text = "⚡"
                    icon.TextColor3 = Color3.fromHex("72fff0")
                end
            end
        end
    end
    if not door then
        -- No city sign on older clones. Add a dedicated gate without repurposing another house.
        door = Instance.new("Part")
        door.Name = "Ciudad"
        door.Size = V(8, 10, 1)
        door.Anchored = true
        door.CFrame = C(-15, 5, 30) * CFrame.Angles(0, math.pi / 2, 0)
        door.Color = Color3.fromHex("182945")
        door.Parent = town
        for _, x in { -4, 4, 0 } do
            local bar = door:Clone()
            bar.Size = if x == 0 then V(8, 0.42, 1.1) else V(0.42, 10, 1.1)
            bar.CFrame = door.CFrame * C(x, if x == 0 then 5 else 0, 0)
            bar.Color = Color3.fromHex("7ef4ff")
            bar.Material = Enum.Material.Neon
            bar.Name = "Marco"
            bar.Parent = town
        end
    end
    return door
end
return function(town, enter, leave, onEscape, registerReplay)
    local door = gate(town)
    local net = Instance.new("RemoteEvent")
    net.Name = "CiudadApagon"
    net.Parent = RS
    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = "JugarCiudad"
    prompt.ObjectText = "CIUDAD  /  APAGÓN"
    prompt.ActionText = "Entrar en la brigada"
    prompt.RequiresLineOfSight = false
    prompt.MaxActivationDistance = 11
    prompt.HoldDuration = 0.35
    prompt.Parent = door
    local banner = Instance.new("BillboardGui")
    banner.Size = UDim2.fromOffset(184, 40)
    banner.StudsOffsetWorldSpace = V(0, 6, 0)
    banner.MaxDistance = 76
    banner.Parent = door
    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundColor3 = Color3.fromHex("101829")
    label.TextColor3 = Color3.fromHex("91f7ff")
    label.TextSize = 16
    label.Font = Enum.Font.GothamBlack
    label.Parent = banner
    local members = {}
    local running = false
    local currentLevel = 2
    local queueSec = 0
    local function tallyVotes()
        local counts = { 0, 0, 0 }
        for _, m in members do
            if m.vote == 1 or m.vote == 2 or m.vote == 3 then
                counts[m.vote] += 1
            end
        end
        local best = 2
        if counts[1] > counts[best] then
            best = 1
        end
        if counts[3] > counts[best] then
            best = 3
        end
        if counts[1] == counts[3] and counts[1] > counts[2] then
            best = 2
        end
        return best, counts
    end
    local function broadcastQueue()
        local lvl, counts = tallyVotes()
        currentLevel = lvl
        for p in members do
            net:FireClient(p, "queue", queueSec, lvl, counts)
        end
    end
    local function buildMvpSummary()
        local bestAura, bestBread, bestDodge, bestRescue
        for player, m in members do
            if not bestAura or (m.score or 0) > (bestAura.v or -1) then
                bestAura = { name = player.DisplayName, v = m.score or 0 }
            end
            if not bestBread or (m.breadsTotal or 0) > (bestBread.v or -1) then
                bestBread = { name = player.DisplayName, v = m.breadsTotal or 0 }
            end
            if not bestDodge or (m.dodges or 0) > (bestDodge.v or -1) then
                bestDodge = { name = player.DisplayName, v = m.dodges or 0 }
            end
            if (m.rescues or 0) > 0 and (not bestRescue or (m.rescues or 0) > (bestRescue.v or -1)) then
                bestRescue = { name = player.DisplayName, v = m.rescues or 0 }
            end
        end
        local mvpParts = {}
        if bestAura then
            table.insert(mvpParts, "🥇 MVP: " .. bestAura.name)
        end
        if bestBread and bestBread.v > 0 then
            table.insert(mvpParts, "🍞 PAN: " .. bestBread.name .. " (" .. bestBread.v .. ")")
        end
        if bestDodge and bestDodge.v > 0 then
            table.insert(mvpParts, "⚡ ESQUIVE: " .. bestDodge.name .. " (" .. bestDodge.v .. ")")
        end
        if bestRescue and bestRescue.v > 0 then
            table.insert(mvpParts, "🆘 ÁNGEL: " .. bestRescue.name)
        end
        return if #mvpParts > 0 then table.concat(mvpParts, "  •  ") else nil
    end
    local action, previousPlan
    local function remove(p, result, rank, toPueblo, mvpSummary)
        local m = members[p]
        if not m then
            return
        end
        members[p] = nil
        Chance.cancel(p)
        if (m.down or m.crossed) and m.r.Parent then
            m.r.Anchored = false
        end
        p:SetAttribute("ContinueLife", nil)
        p:SetAttribute("ContinueUntil", nil)
        if m.kit then
            m.kit:Destroy()
        end
        if m.h.Parent then
            m.h.WalkSpeed = m.speed
            m.h.UseJumpPower = true
            m.h.JumpPower = 50
        end
        if p.Parent == Players then
            if rank == "S" or rank == "S+" then
                Progreso.award(p, "Ciudad", "RangoS")
            end
            p:SetAttribute("EnCiudad", nil)
            p:SetAttribute("Guia", nil)
            p:SetAttribute("GuiaTipo", nil)
            leave(p, m.data, toPueblo == true)
            net:FireClient(
                p,
                "exit",
                result,
                m.score or 0,
                rank,
                toPueblo == true,
                m.repairs or 0,
                m.rescues or 0,
                m.dodges or 0,
                mvpSummary
            )
        end
    end
    Players.PlayerRemoving:Connect(function(p)
        Chance.cancel(p)
        members[p] = nil
    end)
    net.OnServerEvent:Connect(function(p, cmd, arg)
        local m = members[p]
        if cmd == "support" and m and action and time() >= (m.nextAction or 0) then
            m.nextAction = time() + 0.3
            action(p, m, arg)
        elseif cmd == "dash" and not (m and m.crossed) and m and m.ready and not m.down and time() >= m.ready then
            m.ready = time() + Grid.levelConfig(currentLevel).turboCd
            m.dash = time() + 0.68
            net:FireClient(p, "pop", "¡TURBO!", 0)
        elseif cmd == "vote" and m and not running and (arg == 1 or arg == 2 or arg == 3) then
            m.vote = arg
            broadcastQueue()
        elseif
            cmd == "checkout"
            and m
            and m.down
            and not m.noSale
            and not m.waiting
            and workspace:GetServerTimeNow() < m.down
        then
            m.waiting = true
            m.down = workspace:GetServerTimeNow() + 55
            p:SetAttribute("ContinueUntil", m.down)
            Chance.open(p, m.life, m.down, m.restore)
        elseif cmd == "leave" then
            remove(p, "ABANDONASTE LA BRIGADA")
        end
    end)
    local arena
    local function play(level)
        local cfg = Grid.levelConfig(level)
        currentLevel = if level == 1 or level == 3 then level else 2
        local plan = District.generate(math.random(1, 1000000000), previousPlan, Grid)
        previousPlan = plan
        local city, nodes, stations, blocks, shelters, venues, boostPads = build(plan, cfg)
        local points = {}
        for i, s in stations do
            points[i] = s.pos - stations[5].pos
        end
        arena = city
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Include
        params.FilterDescendantsInstances = { blocks }
        local function clear(a, b)
            return not workspace:Raycast(a + V(0, 3, 0), b - a, params)
        end
        local function flat(r)
            return V(r.Position.X, nodes[1].Y, r.Position.Z)
        end
        local origin = stations[5].pos
        local spacing = (nodes[1] - nodes[2]).Magnitude
        local drops = {}
        for i, v in nodes do
            local x, z = Grid.xy(i)
            for _, axis in { V(1, 0, 0), V(0, 0, 1) } do
                if (axis.X == 1 and x < 5) or (axis.Z == 1 and z < 5) then
                    if Grid.closed(plan.closures, i, i + (if axis.X == 1 then 1 else 6)) then
                        continue
                    end
                    for _, k in { spacing / 4, spacing / 2, spacing * 0.75 } do
                        table.insert(drops, v + axis * k)
                    end
                end
            end
        end
        for i = 0, 7 do
            local d = V(math.cos(i * math.pi / 4), 0, math.sin(i * math.pi / 4))
            table.insert(drops, origin + d * 17)
            table.insert(drops, origin + d * 28)
        end
        local streetSpots = {}
        for _, v in drops do
            if (v - origin).Magnitude > 34 then
                table.insert(streetSpots, v)
            end
        end
        drops = {} -- Removed excessive coin/bread spam for horror atmosphere.

        local roster = {}
        for p, m in members do
            table.insert(roster, { p = p, m = m })
        end
        for i = #roster, 2, -1 do
            local j = math.random(i)
            roster[i], roster[j] = roster[j], roster[i]
        end
        local guardQuota = if #roster >= 2 then math.max(1, math.floor(#roster / 3)) else 0
        local initial = 0
        for idx, entry in roster do
            local p, m = entry.p, entry.m
            initial += 1
            local isGuard = idx <= guardQuota
            local role = if isGuard then 2 else 1
            m.role = role
            m.hasFlashlight = isGuard or (#roster == 1)
            m.hasPistol = isGuard
            m.battery = if isGuard then 100 elseif #roster == 1 then 65 else 0
            m.flashlightOn = false
            m.flashStunCd = 0
            m.pistolCd = 0
            m.frozenUntil = 0
            m.score = 0
            m.combo = 0
            m.streak = 0
            m.breadsTotal = 0
            m.frenzy = 0
            m.frenzyBumpUsed = false
            m.speedBoost = 0
            m.magnet = 0
            m.padCd = 0
            m.padBoost = 0
            m.bountyCur = 0
            m.bountyDone = false
            m.runSec = 0
            m.last = 0
            m.dash = 0
            m.ready = 0
            m.immune = 0
            m.taken = {}
            local kit, beamInst = outfit(p.Character, role, m.hasFlashlight)
            m.kit = kit
            m.beam = beamInst
            m.h.WalkSpeed = if role == 2 then 20 else 21
            m.h.UseJumpPower = true
            m.h.JumpPower = 50
            local a = initial * 2.4
            p.Character:PivotTo(C(origin + V(9 * math.sin(a), 4, 9 * math.cos(a))))
            m.r.AssemblyLinearVelocity = V(0, 0, 0)
            net:FireClient(p, "start", roles[role], origin, drops, currentLevel, points, plan.order)
        end
        local start = time()
        local ROUND_TIME = cfg.roundTime
        local duration = District.duration(initial, cfg.genBoost)
        local lit = {}
        local held = 0
        local sealProgress = 0
        local currentPhase = 1
        local lastPhase = 1
        local deadline
        local charges = { focus = true, siren = true, rescue = true }
        local focus, decoy, mark, markName, markOwner
        local focusUntil, decoyUntil, markUntil = 0, 0, 0
        local search, searchUntil, warningUntil, burstUntil, recoverUntil, nextBurst = nil, 0, 0, 0, 0, 0
        local beam, train, shutter
        local cinema = venues[1]
        local function effect(name, color, width)
            local p = Instance.new("Part")
            p.Name = name
            p.Color = Color3.fromHex(color)
            p.Material = Enum.Material.Neon
            p.Anchored = true
            p.CanCollide = false
            p.CanQuery = false
            p.CanTouch = false
            p.Size = V(width, 0.2, width)
            p.Transparency = 0.55
            p.Parent = city
            return p
        end
        beam = effect("Proyector", "ce96ff", 12)
        train = effect("Tranvía", "7effff", 22)
        shutter = effect("Persiana", "ff9438", 1)
        shutter.Size = V(16 * spacing / 68, 12, 1)
        shutter.Parent = blocks
        local spotlight = effect("Foco", "fff5a0", 34)
        local siren = effect("Señuelo", "ff3820", 6)
        siren.Size = V(3, 10, 3)
        local goldId = nil
        local goldPos = nil
        local nextGold = math.huge
        local powerup = nil
        local nextPowerup = math.huge
        local bounty = nil
        local nextBounty = math.huge
        local bountyIndex = 0

        -- Horror mechanics: scarce batteries (respawn 22s), floor traps with bell, electric door + key + alarms, global scan
        local batteries = {}
        local function makeBatteryPart(pos)
            local part = Instance.new("Part")
            part.Name = "BateriaLinterna"
            part.Shape = Enum.PartType.Cylinder
            part.Size = V(2.0, 1.15, 1.15)
            part.CFrame = C(pos + V(0, 1.5, 0)) * CFrame.Angles(0, 0, math.pi / 2)
            part.Anchored = true
            part.CanCollide = false
            part.CanTouch = false
            part.CanQuery = false
            part.Material = Enum.Material.Neon
            part.Color = Color3.fromHex("a6ff4d")
            local gl = Instance.new("PointLight")
            gl.Color = Color3.fromHex("a6ff4d")
            gl.Range = 16
            gl.Brightness = 2.6
            gl.Parent = part
            local ring = Instance.new("Part")
            ring.Name = "AroBateria"
            ring.Shape = Enum.PartType.Cylinder
            ring.Size = V(0.12, 3.4, 3.4)
            ring.CFrame = C(pos + V(0, 0.14, 0)) * CFrame.Angles(0, 0, math.pi / 2)
            ring.Anchored = true
            ring.CanCollide = false
            ring.CanTouch = false
            ring.CanQuery = false
            ring.Material = Enum.Material.Neon
            ring.Color = Color3.fromHex("a6ff4d")
            ring.Transparency = 0.55
            ring.Parent = part
            part.Parent = city
            return part
        end
        local function pickBatterySpot()
            if #streetSpots == 0 then
                return nil
            end
            for _ = 1, 25 do
                local cand = streetSpots[math.random(#streetSpots)]
                local far = true
                for _, b in batteries do
                    if b.part and (cand - b.pos).Magnitude < 38 then
                        far = false
                        break
                    end
                end
                if far then
                    return cand
                end
            end
            return streetSpots[math.random(#streetSpots)]
        end
        if #streetSpots > 0 then
            for _ = 1, math.min(6, #streetSpots) do
                local spot = pickBatterySpot()
                if spot then
                    table.insert(batteries, { pos = spot, part = makeBatteryPart(spot), respawnAt = 0 })
                end
            end
        end

        local traps = {}
        local function makeTrapPart(pos)
            local padT = Instance.new("Part")
            padT.Name = "TrampaSuelo"
            padT.Shape = Enum.PartType.Cylinder
            padT.Size = V(0.28, 4.6, 4.6)
            padT.CFrame = C(pos + V(0, 0.16, 0)) * CFrame.Angles(0, 0, math.pi / 2)
            padT.Anchored = true
            padT.CanCollide = false
            padT.CanTouch = false
            padT.CanQuery = false
            padT.Material = Enum.Material.CorrodedMetal
            padT.Color = Color3.fromHex("231c22")
            local led = Instance.new("Part")
            led.Name = "Led"
            led.Shape = Enum.PartType.Ball
            led.Size = V(0.5, 0.5, 0.5)
            led.CFrame = C(pos + V(0, 0.35, 0))
            led.Anchored = true
            led.CanCollide = false
            led.CanTouch = false
            led.CanQuery = false
            led.Material = Enum.Material.Neon
            led.Color = Color3.fromHex("ff2640")
            local ledLight = Instance.new("PointLight")
            ledLight.Name = "LedLight"
            ledLight.Color = Color3.fromHex("ff2640")
            ledLight.Range = 6
            ledLight.Brightness = 1.2
            ledLight.Parent = led
            led.Parent = padT
            padT.Parent = city
            return padT
        end
        if #streetSpots > 0 then
            local usedTrap = {}
            for _ = 1, math.min(7, #streetSpots) do
                local idx = math.random(#streetSpots)
                if not usedTrap[idx] then
                    usedTrap[idx] = true
                    local spot = streetSpots[idx]
                    table.insert(traps, { pos = spot, part = makeTrapPart(spot), rearmAt = 0 })
                end
            end
        end

        local alarmSound = Instance.new("Sound")
        alarmSound.Name = "AlarmaCiudad"
        alarmSound.SoundId = "rbxasset://sounds/electronicpingshort.wav"
        alarmSound.PlaybackSpeed = 0.42
        alarmSound.Volume = 0.75
        alarmSound.Looped = true
        alarmSound.Parent = city

        local bellSound = Instance.new("Sound")
        bellSound.Name = "CampanaTrampa"
        bellSound.SoundId = "rbxasset://sounds/electronicpingshort.wav"
        bellSound.PlaybackSpeed = 0.72
        bellSound.Volume = 0.9
        bellSound.Parent = city

        local electricDoor = Instance.new("Part")
        electricDoor.Name = "PuertaElectrica"
        electricDoor.Size = V(10, 10, 1.2)
        electricDoor.CFrame = C(origin + V(0, 5, -14))
        electricDoor.Anchored = true
        electricDoor.CanCollide = true
        electricDoor.Material = Enum.Material.Neon
        electricDoor.Color = Color3.fromHex("ff4060")
        electricDoor.Transparency = 0.35
        electricDoor.Parent = city

        local keyPos = origin + V(0, 2.4, -20)
        local keyPart = Instance.new("Part")
        keyPart.Name = "LlaveEscape"
        keyPart.Shape = Enum.PartType.Ball
        keyPart.Size = V(1.1, 1.1, 1.1)
        keyPart.CFrame = C(keyPos)
        keyPart.Anchored = true
        keyPart.CanCollide = false
        keyPart.CanTouch = false
        keyPart.CanQuery = false
        keyPart.Material = Enum.Material.Neon
        keyPart.Color = Color3.fromHex("ffd45a")
        keyPart.Transparency = 1
        local keyParts = {}
        local function addKeyPiece(name, size, offset, shape)
            local piece = Instance.new("Part")
            piece.Name = name
            piece.Shape = shape or Enum.PartType.Block
            piece.Size = size
            piece.CFrame = C(keyPos + offset)
            piece.Anchored = true
            piece.CanCollide = false
            piece.CanTouch = false
            piece.CanQuery = false
            piece.Material = Enum.Material.Neon
            piece.Color = Color3.fromHex("ffd45a")
            piece.Transparency = 1
            piece.Parent = keyPart
            table.insert(keyParts, piece)
        end
        addKeyPiece("Aro", V(0.45, 1.7, 1.7), V(-1.2, 0.2, 0), Enum.PartType.Cylinder)
        addKeyPiece("Cuerpo", V(2.4, 0.36, 0.36), V(0.4, 0.2, 0))
        addKeyPiece("Diente1", V(0.32, 0.7, 0.32), V(1.0, -0.25, 0))
        addKeyPiece("Diente2", V(0.32, 0.9, 0.32), V(1.45, -0.35, 0))
        local keyLight = Instance.new("PointLight")
        keyLight.Color = Color3.fromHex("ffd45a")
        keyLight.Range = 22
        keyLight.Brightness = 4
        keyLight.Enabled = false
        keyLight.Parent = keyPart
        local keyBeam = Instance.new("Part")
        keyBeam.Name = "HazLlave"
        keyBeam.Shape = Enum.PartType.Cylinder
        keyBeam.Size = V(24, 2.2, 2.2)
        keyBeam.CFrame = C(keyPos + V(0, 10, 0)) * CFrame.Angles(0, 0, math.pi / 2)
        keyBeam.Anchored = true
        keyBeam.CanCollide = false
        keyBeam.CanTouch = false
        keyBeam.CanQuery = false
        keyBeam.Material = Enum.Material.Neon
        keyBeam.Color = Color3.fromHex("ffd45a")
        keyBeam.Transparency = 1
        keyBeam.Parent = keyPart
        local keyTag = Instance.new("BillboardGui")
        keyTag.Name = "LlaveTag"
        keyTag.Size = UDim2.fromOffset(180, 34)
        keyTag.StudsOffset = V(0, 4.5, 0)
        keyTag.AlwaysOnTop = true
        keyTag.Enabled = false
        keyTag.Parent = keyPart
        local keyLbl = Instance.new("TextLabel")
        keyLbl.Size = UDim2.fromScale(1, 1)
        keyLbl.BackgroundColor3 = Color3.fromHex("16142c")
        keyLbl.BackgroundTransparency = 0.1
        keyLbl.BorderSizePixel = 0
        keyLbl.TextColor3 = Color3.fromHex("ffd45a")
        keyLbl.Font = Enum.Font.GothamBlack
        keyLbl.TextSize = 14
        keyLbl.Text = "🔑 LLAVE DE ESCAPE"
        keyLbl.Parent = keyTag
        Instance.new("UICorner", keyLbl).CornerRadius = UDim.new(0, 8)
        local keyStroke = Instance.new("UIStroke")
        keyStroke.Color = Color3.fromHex("ffd45a")
        keyStroke.Thickness = 1.5
        keyStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        keyStroke.Parent = keyLbl
        keyPart.Parent = city

        local doorOpen = false
        local hasKey = false
        local gateOpened = false
        local gateLurePending = false
        local alarmActive = false
        local nextScan = start + (if currentLevel == 3 then 22 else 28)
        local lastScanWarn = 0
        local lastTauntAt = 0
        local function vigiaTaunt(text)
            local nowT = time()
            if nowT - lastTauntAt < 2.2 then
                return
            end
            lastTauntAt = nowT
            for member in members do
                net:FireClient(member, "taunt", text)
            end
        end
        local function streakMult(streak)
            if streak >= 10 then
                return 6.7
            elseif streak >= 7 then
                return 5
            elseif streak >= 5 then
                return 3
            elseif streak >= 3 then
                return 2
            end
            return 1
        end

        local escapePos = nil
        local escapeGate = nil
        local pad = Instance.new("Part")
        pad.Name = "Sello"
        pad.Size = V(9, 0.3, 9)
        pad.Anchored = true
        pad.CanCollide = false
        pad.CanQuery = false
        pad.Color = Color3.fromHex("ff298a")
        pad.Material = Enum.Material.Neon
        pad.Transparency = 1
        pad.Parent = city
        local padBeam = Instance.new("Part")
        padBeam.Name = "FaroSello"
        padBeam.Size = V(2.2, 42, 2.2)
        padBeam.Anchored = true
        padBeam.CanCollide = false
        padBeam.CanQuery = false
        padBeam.Color = Color3.fromHex("ff298a")
        padBeam.Material = Enum.Material.Neon
        padBeam.Transparency = 1
        padBeam.Parent = city
        local padTag = Instance.new("BillboardGui")
        padTag.Name = "SelloTag"
        padTag.Size = UDim2.fromOffset(124, 28)
        padTag.StudsOffsetWorldSpace = V(0, 8, 0)
        padTag.AlwaysOnTop = true
        padTag.Enabled = false
        padTag.Parent = pad
        local padLabel = Instance.new("TextLabel")
        padLabel.Size = UDim2.fromScale(1, 1)
        padLabel.BackgroundColor3 = Color3.fromHex("101829")
        padLabel.TextColor3 = Color3.fromHex("ff62b0")
        padLabel.Font = Enum.Font.GothamBlack
        padLabel.TextSize = 14
        padLabel.Text = "🎯 SELLO"
        padLabel.Parent = padTag
        local sealAngle = math.random() * math.pi * 2
        local function nextPad()
            sealAngle += 2 * math.pi / 3
            pad.Position = origin + V(math.cos(sealAngle) * 13, 0.3, math.sin(sealAngle) * 13)
            padBeam.Position = pad.Position + V(0, 21, 0)
        end
        nextPad()
        local function spawnEscapeGate()
            local idx = plan.gate
            escapePos = nodes[idx]
            -- Show the shortest open street at every junction.
            local _, dist = Grid.routes(idx, {}, plan.closures)
            for i, d in dist do
                if d == 0 then
                    continue
                end
                for _, j in { i - 1, i + 1, i - 6, i + 6 } do
                    if
                        dist[j] == d - 1
                        and (nodes[i] - nodes[j]).Magnitude < 70
                        and not Grid.closed(plan.closures, i, j)
                    then
                        local cf = CFrame.lookAt(nodes[i] + V(0, 0.24, 0), nodes[j] + V(0, 0.24, 0)) * C(0, 0, -10)
                        for _, sign in { -1, 1 } do
                            local stripe = effect("Salida", "6dfff0", 1)
                            stripe.Size = V(1, 0.15, 5)
                            stripe.Transparency = 0.1
                            stripe.CFrame = cf * C(sign * 1.6, 0, 0) * CFrame.Angles(0, sign * math.pi / 4, 0)
                        end
                        break
                    end
                end
            end
            for p, m in members do
                m.noSale = true
                if m.down and not m.waiting then
                    Chance.cancel(p)
                    p:SetAttribute("ContinueLife", nil)
                    p:SetAttribute("ContinueUntil", nil)
                end
            end
            local gateModel = Instance.new("Model")
            gateModel.Name = "PortonCiudad"
            gateModel.Parent = city
            local gateCF = CFrame.lookAt(escapePos, V(origin.X, escapePos.Y, origin.Z))
            local function addPart(parent, name, size, cf, colorHex, mat, collide, transp)
                local part = Instance.new("Part")
                part.Name = name
                part.Size = size
                part.CFrame = cf
                part.Anchored = true
                part.CanCollide = collide == true
                part.CanTouch = false
                part.CanQuery = false
                part.Material = mat or Enum.Material.Metal
                part.Color = Color3.fromHex(colorHex)
                part.Transparency = transp or 0
                part.Parent = parent
                return part
            end
            for _, side in { -1, 1 } do
                addPart(gateModel, "Zocalo", V(4.0, 1.8, 4.0), gateCF * C(side * 7.6, 0.9, 0), "2d2536", Enum.Material.DiamondPlate, true)
                addPart(gateModel, "Pilar", V(3.0, 16.0, 3.2), gateCF * C(side * 7.6, 8.2, 0), "363042", Enum.Material.Brick, true)
                addPart(gateModel, "RematePilar", V(3.6, 1.0, 3.8), gateCF * C(side * 7.6, 16.5, 0), "242938", Enum.Material.Metal, true)
                local lamp = addPart(gateModel, "FaroPilar", V(1.9, 1.6, 1.9), gateCF * C(side * 7.6, 17.8, 0), "ffd45a", Enum.Material.Neon, false)
                lamp.Shape = Enum.PartType.Ball
                local lgt = Instance.new("PointLight")
                lgt.Color = Color3.fromHex("ffd45a")
                lgt.Range = 24
                lgt.Brightness = 2.6
                lgt.Parent = lamp
            end
            addPart(gateModel, "Dintel", V(18.6, 2.6, 3.4), gateCF * C(0, 15.6, 0), "1d2230", Enum.Material.Metal, true)
            local signBoard = addPart(gateModel, "CartelPorton", V(13.8, 2.1, 0.38), gateCF * C(0, 15.6, -1.78), "101829", Enum.Material.SmoothPlastic, false)
            for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
                local sg = Instance.new("SurfaceGui")
                sg.Face = face
                sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
                sg.PixelsPerStud = 32
                sg.Parent = signBoard
                local sl = Instance.new("TextLabel")
                sl.Size = UDim2.fromScale(1, 1)
                sl.BackgroundTransparency = 1
                sl.Font = Enum.Font.GothamBlack
                sl.TextScaled = true
                sl.TextColor3 = Color3.fromHex("6dfff0")
                sl.Text = "SALIDA • PUEBLO"
                sl.Parent = sg
            end
            -- Collect every sub-part of each iron door leaf so all bars & trim slide together with zero floating parts.
            local leafLeftParts = {}
            local leafRightParts = {}
            local leafLeft = addPart(gateModel, "HojaIzq", V(6.1, 13.6, 0.85), gateCF * C(-3.1, 6.9, 0), "1a1f2c", Enum.Material.CorrodedMetal, true)
            local leafRight = addPart(gateModel, "HojaDer", V(6.1, 13.6, 0.85), gateCF * C(3.1, 6.9, 0), "1a1f2c", Enum.Material.CorrodedMetal, true)
            table.insert(leafLeftParts, leafLeft)
            table.insert(leafRightParts, leafRight)
            local accents = {}
            for _, info in { { leafLeft, 2.85, leafLeftParts }, { leafRight, -2.85, leafRightParts } } do
                local leaf, xEdge, list = info[1], info[2], info[3]
                local acc = addPart(leaf, "BordeEstado", V(0.34, 13.4, 0.98), leaf.CFrame * C(xEdge, 0, 0), "ff3860", Enum.Material.Neon, false)
                table.insert(accents, acc)
                table.insert(list, acc)
                local hazard = addPart(leaf, "FranjaPeligro", V(5.95, 0.58, 0.94), leaf.CFrame * C(0, -1.2, 0), "ffd45a", Enum.Material.Neon, false, 0.15)
                table.insert(list, hazard)
                local topRail = addPart(leaf, "TravesanoSup", V(6.0, 0.45, 0.96), leaf.CFrame * C(0, 5.9, 0), "121622", Enum.Material.Metal, false)
                local botRail = addPart(leaf, "TravesanoInf", V(6.0, 0.55, 0.96), leaf.CFrame * C(0, -5.8, 0), "121622", Enum.Material.Metal, false)
                table.insert(list, topRail)
                table.insert(list, botRail)
                for r = -2, 2 do
                    local bar = addPart(leaf, "Barrote", V(0.3, 13.4, 1.02), leaf.CFrame * C(r * 1.15, 0, 0), "121622", Enum.Material.Metal, false)
                    table.insert(list, bar)
                end
            end
            -- Invisible while closed so there is NO blue light wall before opening the real iron gate.
            escapeGate = addPart(gateModel, "PortonEscape", V(12.4, 13.6, 1.0), gateCF * C(0, 6.8, 0), "5ceeff", Enum.Material.Neon, false, 1)
            local threshRing = addPart(gateModel, "AroSalida", V(0.14, 13, 13), gateCF * C(0, 0.14, 0) * CFrame.Angles(0, 0, math.pi / 2), "ff3860", Enum.Material.Neon, false, 0.55)
            threshRing.Shape = Enum.PartType.Cylinder
            addPart(gateModel, "FaroEscape", V(2.4, 90, 2.4), gateCF * C(0, 48, 0), "5ceeff", Enum.Material.Neon, false, 0.72)
            local glow = Instance.new("PointLight")
            glow.Color = Color3.fromHex("5bffb0")
            glow.Range = 52
            glow.Brightness = 0
            glow.Parent = escapeGate

            -- Industrial visual lever console (Medianoche Palanca style) with glowing beacon & ground circle.
            local consoleCF = gateCF * C(9.4, 0, -3.4)
            local console = Instance.new("Model")
            console.Name = "ConsolaPorton"
            console.Parent = gateModel
            local basePlate = addPart(console, "Base", V(0.42, 3.0, 3.0), consoleCF * C(0, 0.21, 0) * CFrame.Angles(0, 0, math.pi / 2), "2d2536", Enum.Material.DiamondPlate, true)
            basePlate.Shape = Enum.PartType.Cylinder
            addPart(console, "Motor", V(3.6, 3.0, 2.4), consoleCF * C(0, 1.9, 0), "364052", Enum.Material.CorrodedMetal, true)
            local trims = {}
            for _, s in { -1, 1 } do
                local tr = addPart(console, "Laton", V(0.28, 3.2, 2.6), consoleCF * C(s * 1.75, 2.0, 0), "ff3860", Enum.Material.Metal, false)
                table.insert(trims, tr)
            end
            local bulb = addPart(console, "LuzConsola", V(1.5, 2.2, 1.5), consoleCF * C(0, 4.5, 0), "ff3860", Enum.Material.Neon, false)
            local btnLight = Instance.new("PointLight")
            btnLight.Color = Color3.fromHex("ff3860")
            btnLight.Range = 18
            btnLight.Brightness = 2.8
            btnLight.Parent = bulb
            local leverArmCF = consoleCF * C(0, 4.1, 1.55) * CFrame.Angles(0.45, 0, 0)
            local leverArm = addPart(console, "Palanca", V(0.32, 3.2, 0.32), leverArmCF, "aca08f", Enum.Material.Metal, false)
            local leverHandleCF = consoleCF * C(0, 5.55, 2.25)
            local leverHandle = addPart(console, "Mango", V(2.2, 0.58, 0.62), leverHandleCF, "ff3860", Enum.Material.Neon, false)
            local signalRay = addPart(console, "SenalConsola", V(0.24, 18, 0.24), consoleCF * C(0, 14.5, 0), "ff3860", Enum.Material.Neon, false, 0.5)
            local btnRing = addPart(console, "AroBoton", V(0.12, 8.5, 8.5), consoleCF * C(0, 0.14, 0) * CFrame.Angles(0, 0, math.pi / 2), "ff3860", Enum.Material.Neon, false, 0.45)
            btnRing.Shape = Enum.PartType.Cylinder
            local openPrompt = Instance.new("ProximityPrompt")
            openPrompt.Name = "AbrirPorton"
            openPrompt.ObjectText = "PORTÓN DE ESCAPE"
            openPrompt.ActionText = "Abrir portón"
            openPrompt.HoldDuration = 0.35
            openPrompt.MaxActivationDistance = 12
            openPrompt.RequiresLineOfSight = false
            openPrompt.Parent = bulb
            local openSound = Instance.new("Sound")
            openSound.Name = "AbrirPortonSonido"
            openSound.SoundId = "rbxasset://sounds/electronicpingshort.wav"
            openSound.PlaybackSpeed = 0.6
            openSound.Volume = 0.85
            openSound.Parent = bulb
            openPrompt.Triggered:Connect(function(triggerPlayer)
                local tm = members[triggerPlayer]
                if gateOpened or not tm or tm.down then
                    return
                end
                gateOpened = true
                openPrompt.Enabled = false
                local green = Color3.fromHex("5bffb0")
                bulb.Color = green
                btnLight.Color = green
                btnRing.Color = green
                leverHandle.Color = green
                signalRay.Color = green
                threshRing.Color = green
                for _, tr in trims do
                    tr.Color = green
                end
                for _, acc in accents do
                    acc.Color = green
                end
                openSound:Play()
                local tween = game:GetService("TweenService")
                local ti = TweenInfo.new(1.1, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
                local leverTi = TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
                tween:Create(leverArm, leverTi, { CFrame = consoleCF * C(0, 3.6, 1.85) * CFrame.Angles(1.35, 0, 0) }):Play()
                tween:Create(leverHandle, leverTi, { CFrame = consoleCF * C(0, 3.9, 3.15) }):Play()
                leafLeft.CanCollide = false
                leafRight.CanCollide = false
                for _, part in leafLeftParts do
                    tween:Create(part, ti, { CFrame = part.CFrame * C(-5.6, 0, 0) }):Play()
                end
                for _, part in leafRightParts do
                    tween:Create(part, ti, { CFrame = part.CFrame * C(5.6, 0, 0) }):Play()
                end
                tween:Create(escapeGate, ti, { Transparency = 0.58 }):Play()
                tween:Create(glow, ti, { Brightness = 4.2 }):Play()
                tm.score = (tm.score or 0) + 150
                for p in members do
                    net:FireClient(p, "pop", "🚪 ¡PORTÓN ABIERTO! ¡CRUZA YA!", if p == triggerPlayer then 150 else 0)
                end
                gateLurePending = true
            end)
        end
        local monster = nodes[15]
        local stun = 0
        local function pop(p, m, what, value)
            m.score += value
            net:FireClient(p, "pop", what, value)
        end
        local function caught(p, m)
            vigiaTaunt("👁️ TE HA DETECTADO")
            if m.noSale and not deadline then
                remove(p, "EL VIGÍA TE ATRAPÓ", Grid.rank(m.score or 0, lastPhase, false))
                return
            end
            if m.noSale then
                m.down = workspace:GetServerTimeNow() + 16
                m.trapped = true
                m.r.Anchored = true
                m.station = nil
                net:FireClient(p, "pop", "¡ATRAPADO! • ESPERA RESCATE", 0)
                return
            end
            m.down = workspace:GetServerTimeNow() + 20
            m.waiting = false
            m.life = game.HttpService:GenerateGUID(false)
            m.r.Anchored = true
            m.station = nil
            m.combo = 0
            m.streak = 0
            m.restore = function()
                if members[p] ~= m or not m.down or m.h.Health <= 0 or p.Character ~= m.r.Parent or not p.Character then
                    return false
                end
                m.down = nil
                m.r.Anchored = false
                p.Character:PivotTo(C(origin + V(8, 4, 0)))
                m.immune = time() + 5
                m.ready = 0
                p:SetAttribute("Fuera", false)
                p:SetAttribute("ContinueLife", nil)
                p:SetAttribute("ContinueUntil", nil)
                pop(p, m, "¡VOLVISTE!  ESCUDO 5 s", 0)
                return true
            end
            Chance.open(p, m.life, m.down, m.restore)
            p:SetAttribute("ContinueLife", m.life)
            p:SetAttribute("ContinueUntil", m.down)
            p:SetAttribute("Fuera", true)
        end
        local function nearestNode(point)
            local best, id = math.huge, 1
            for i, v in nodes do
                local d = (v - point).Magnitude
                if d < best and clear(v, point) then
                    best, id = d, i
                end
            end
            return id
        end
        local function distract(point, seconds)
            decoy = point
            decoyUntil = time() + seconds
            siren.Position = point + V(0, 5, 0)
            search = nil
            burstUntil = 0
            warningUntil = 0
        end
        action = function(p, m, arg)
            local now = time()
            if m.down or not m.r.Parent then
                return
            end
            if not m.crossed then
                if arg == "flashlight" and m.hasFlashlight then
                    if m.battery > 0 then
                        m.flashlightOn = not m.flashlightOn
                    else
                        m.flashlightOn = false
                        pop(p, m, "🔋 SIN BATERÍA", 0)
                    end
                    return
                elseif arg == "pistol" and m.hasPistol and now >= (m.pistolCd or 0) then
                    m.pistolCd = now + 16
                    local pPos = flat(m.r)
                    distract(pPos, 6)
                    local dir = monster - pPos
                    if dir.Magnitude <= 50 and clear(pPos, monster) and (dir.Magnitude < 0.01 or m.r.CFrame.LookVector:Dot(dir.Unit) >= 0.2) then
                        stun = math.max(stun, now + 2.5)
                        pop(p, m, "🔫 ¡MONSTRUO ATURDIDO!", 200)
                    else
                        pop(p, m, "🔫 ¡DISPARO DE DISTRACCIÓN!", 120)
                    end
                    return
                end
                return
            end
            if not deadline or now >= deadline then
                return
            end
            local inward = V(-math.sign(escapePos.X - origin.X), 0, 0)
            local side = V(0, 0, -math.sign(escapePos.Z - origin.Z))
            if (arg == "left" or arg == "right") and charges.focus then
                charges.focus = false
                focus = escapePos + (if arg == "left" then inward else side) * 32
                spotlight.Position = focus + V(0, 0.23, 0)
                focusUntil = now + 4
            elseif arg == "siren" and charges.siren then
                charges.siren = false
                distract(escapePos + (if focus and focus.X ~= escapePos.X then side else inward) * spacing, 3)
            elseif type(arg) == "number" and charges.rescue then
                for q, t in members do
                    if
                        q.UserId == arg
                        and District.canRescue(deadline, now, t)
                        and q.Character
                        and t.r.Parent == q.Character
                        and t.h.Health > 0
                    then
                        charges.rescue = false
                        t.trapped = nil
                        t.down = nil
                        t.r.Anchored = false
                        q.Character:PivotTo(C(escapePos + side * 35 + V(0, 4, 0)))
                        t.immune = now + 2
                        m.rescues = (m.rescues or 0) + 1
                        pop(p, m, "¡RESCATE!", 0)
                        pop(q, t, "¡CORRE AL PORTÓN!", 0)
                        break
                    end
                end
            end
        end
        local dest = 15
        local previous = 15
        local function update(s, on)
            local color = Color3.fromHex(if on then "76fff1" else "ff8245")
            s.bulb.Color = color
            s.glow.Color = color
            s.light.Color = color
            s.light.Range = if on then 30 else 10
            s.light.Brightness = if on then 4 else 1
            for _, line in s.ring do
                line.Color = color
            end
            s.on = on
        end
        local function safe(pos)
            if time() < focusUntil and (pos - focus).Magnitude <= 17 then
                return true
            end
            if
                currentPhase < 3 and ((pos - beam.Position).Magnitude <= 6 or (pos - train.Position).Magnitude <= 11)
            then
                return true
            end
            if currentPhase < 4 then
                for _, s in shelters do
                    if s.on and (pos - s.pos).Magnitude <= cfg.shelterR then
                        return true
                    end
                end
            end
            if currentPhase < 3 then
                for _, s in stations do
                    if s.on and (pos - s.pos).Magnitude <= cfg.stationR then
                        return true
                    end
                end
            end
            return false
        end
        local function choose()
            local first, dist = Grid.routes(dest, lit, plan.closures)
            local best, nextNode = math.huge, nil
            local goal = if time() < decoyUntil then decoy elseif time() < searchUntil then search else nil
            if goal then
                local i = nearestNode(goal)
                if first[i] and (i ~= dest or clear(monster, goal)) then
                    return if i == dest then goal else first[i]
                end
            end
            for _, m in members do
                local pos = flat(m.r)
                if
                    m.down
                    or m.crossed
                    or time() < m.immune
                    or safe(pos)
                    -- Pursue along dark streets even if the player turned a corner.
                    -- Only the last segment and contact require line of sight.
                then
                    continue
                end
                for i, d in dist do
                    local gap = (pos - nodes[i]).Magnitude
                    if gap <= spacing and clear(nodes[i], pos) then
                        local score = d * spacing + gap
                        if score < best then
                            best = score
                            nextNode = if i == dest then pos else first[i]
                        end
                    end
                end
            end
            if nextNode then
                return nextNode
            end
            local choices = {}
            for i, d in dist do
                if d == 1 then
                    table.insert(choices, i)
                end
            end
            return if #choices > 0 then choices[math.random(#choices)] else dest
        end
        local lockedDirection
        local function move(dt, speed)
            if safe(monster) then
                local best = math.huge
                for i, v in nodes do
                    local gap = (v - monster).Magnitude
                    if not safe(v) and gap < best and clear(monster, v) then
                        best = gap
                        dest = i
                    end
                end
            end
            if lit[dest] then
                dest, previous = previous, dest
            end
            local target = nodes[dest]
            if (target - monster).Magnitude < 0.1 then
                local nextNode = choose()
                if typeof(nextNode) == "Vector3" then
                    target = nextNode
                else
                    previous, dest = dest, nextNode
                    target = nodes[dest]
                end
            else
                -- Intercept a survivor on the current street instead of running past them.
                local limit = if time() < decoyUntil then 0 else 53
                for _, m in members do
                    local pos = flat(m.r)
                    local d = (pos - monster).Magnitude
                    if
                        not m.down
                        and not m.crossed
                        and time() >= m.immune
                        and not safe(monster)
                        and d < limit
                        and not safe(pos)
                        and clear(monster, pos)
                    then
                        target = pos
                        limit = d
                        search = pos
                        searchUntil = time() + 3
                    end
                end
            end
            if time() < decoyUntil and clear(monster, decoy) then
                target = decoy
            end
            local delta = target - monster
            local now = time()
            if now >= warningUntil and now < burstUntil and not safe(monster) and delta.Magnitude > 0.01 then
                lockedDirection = lockedDirection or delta.Unit
                delta = lockedDirection * 6
                if not clear(monster, monster + delta) or safe(monster + delta) then
                    burstUntil = now
                    lockedDirection = nil
                    return
                end
            else
                lockedDirection = nil
            end
            if delta.Magnitude < 0.01 then
                return
            end
            local step = monster + delta.Unit * math.min(delta.Magnitude, speed * dt)
            if safe(step) and not safe(monster) then
                dest, previous = previous, dest
            elseif clear(monster, step) then
                monster = step
            else
                local nearest = math.huge
                for i, v in nodes do
                    local d = (v - monster).Magnitude
                    if d < nearest and not lit[i] and clear(monster, v) then
                        dest = i
                        nearest = d
                    end
                end
            end
        end
        local nextWaveAt = 32
        local waveIndex = 0
        local waveEvent = 0
        local waveEnd = 0
        local waveAnnounced = false
        local horn = false
        local last = start
        while next(members) do
            task.wait(0.075)
            local now = time()
            local dt = math.min(now - last, 0.25)
            last = now
            local standing = 0
            local pending = 0
            for p, m in members do
                if m.crossed and (m.h.Health <= 0 or p.Character ~= m.r.Parent) then
                    remove(p, "FUERA DE SERVICIO", Grid.rank(m.score, lastPhase, false))
                elseif m.down then
                    if
                        workspace:GetServerTimeNow() >= m.down
                        or m.h.Health <= 0
                        or not p.Character
                        or m.r.Parent ~= p.Character
                    then
                        Progreso.resetStreak(p)
                        remove(p, "FIN DE LA RONDA", Grid.rank(m.score or 0, lastPhase, false), false, buildMvpSummary())
                    else
                        pending += 1
                    end
                else
                    standing += 1
                end
            end
            local newDuration = District.duration(standing + pending, cfg.genBoost)
            if newDuration > duration then
                for _, s in stations do
                    if s.expires > now then
                        s.expires += newDuration - duration
                    end
                end
                duration = newDuration
            end
            if standing == 0 and pending > 0 and not deadline and not escapePos then
                start += dt
                for _, station in stations do
                    station.expires += dt
                end
                continue
            end
            local elapsed = now - start
            local canWave = currentPhase <= 2 and pending == 0
            if canWave then
                if waveEvent == 0 then
                    if elapsed >= nextWaveAt - 3 and not waveAnnounced then
                        waveAnnounced = true
                        local nextKind = ((plan.event - 1 + waveIndex) % 6) + 1
                        for p in members do
                            net:FireClient(
                                p,
                                "pop",
                                ({
                                    "🚋 TRANVÍA FANTASMA",
                                    "⚠ ¡VIGÍA ACELERADO!",
                                    "⚡ ¡APAGÓN RELÁMPAGO!",
                                    "⚠ ¡SOMBRAS DENSA!",
                                    "🤸 ¡GRAVEDAD LUNAR!",
                                    "🚨 ¡TENSIÓN MÁXIMA!",
                                })[nextKind],
                                0
                            )
                        end
                    end
                    if elapsed >= nextWaveAt then
                        waveEvent = ((plan.event - 1 + waveIndex) % 6) + 1
                        waveEnd = elapsed + (if waveEvent == 5 then 14 elseif waveEvent == 4 then 12 else 10)
                        waveIndex += 1
                        nextWaveAt = elapsed + 35
                        waveAnnounced = false
                        if waveEvent == 2 and not goldId and #drops > 0 then
                            goldId = math.random(#drops)
                            goldPos = drops[goldId]
                            for p in members do
                                net:FireClient(p, "gold", goldId, goldPos)
                            end
                        elseif waveEvent == 4 and #drops > 0 then
                            for _, m in members do
                                local resetCount = 0
                                for id in m.taken do
                                    if resetCount >= 8 then
                                        break
                                    end
                                    m.taken[id] = nil
                                    resetCount += 1
                                end
                            end
                        elseif waveEvent == 6 then
                            vigiaTaunt("¡6-7 DENEGADO! 👁️")
                        end
                    end
                elseif elapsed >= waveEnd then
                    waveEvent = 0
                end
            end
            local event = if canWave then waveEvent else 0
            local ohioMult = if event == 6 then 3 else 1
            if canWave and not bounty and now >= nextBounty then
                bountyIndex = bountyIndex % 3 + 1
                local defs = {
                    { kind = 1, text = "🍞 Pilla 3 panes", goal = 3, reward = 250 },
                    { kind = 2, text = "⚡ Esquiva al Vigía", goal = 1, reward = 300 },
                    { kind = 3, text = "🏃 Corre 10s seguidos", goal = 10, reward = 200 },
                }
                local d = defs[bountyIndex]
                bounty = { kind = d.kind, text = d.text, goal = d.goal, reward = d.reward, untilAt = now + 15 }
                for p, m in members do
                    m.bountyCur = 0
                    m.bountyDone = false
                    m.runSec = 0
                    net:FireClient(p, "pop", "🎯 RETO: " .. d.text, 0)
                end
            elseif bounty and (now >= bounty.untilAt or not canWave) then
                bounty = nil
                nextBounty = now + 26
            end
            if not powerup and canWave and now >= nextPowerup and #drops > 0 then
                local kind = if math.random(2) == 1 then "turbo" else "magnet"
                local pos = drops[math.random(#drops)]
                powerup = { kind = kind, pos = pos }
                for p in members do
                    net:FireClient(p, "powerup", kind, pos)
                end
            end
            beam.Position = cinema.base * V(0, 0.2, math.sin(elapsed * (if event == 3 then 3 else 1)) * 15)
            train.Position = if event == 1
                then origin + V((elapsed - (waveEnd - 10) - 5) * 44, 0.25, spacing / 2)
                else origin - V(0, 30, 0)
            local cycle = elapsed % 23
            local marketDoor = venues[2].base * C(0, 6, -21 * spacing / 68)
            local shut = cycle > 17 and event ~= 2 and (monster - marketDoor.Position).Magnitude > 12
            for _, m in members do
                if (m.r.Position - marketDoor.Position).Magnitude < 13 then
                    shut = false
                end
            end
            shutter.CFrame = if shut then marketDoor else marketDoor * C(0, 13, 0)
            shutter.Transparency = if cycle > 15 and not shut then 0.1 else 0.4
            shutter.CanCollide = shut
            shutter.CanQuery = shut
            spotlight.Transparency = if now < focusUntil then 0.45 else 1
            siren.Transparency = if now < decoyUntil then 0.25 else 1
            beam.Transparency = if currentPhase < 3 then 0.5 else 1
            if not goldId and (now >= nextGold or event == 3) and #drops > 0 then
                goldId = math.random(#drops)
                goldPos = drops[goldId]
                for p in members do
                    net:FireClient(p, "gold", goldId, goldPos)
                end
            end
            for p, m in members do
                if m.down or m.crossed then
                    continue
                end
                local pos = flat(m.r)
                if
                    not horn
                    and currentPhase < 3
                    and (pos - venues[3].center).Magnitude < 5
                    and not clear(monster, pos)
                then
                    horn = true
                    distract(pos, 3)
                    pop(p, m, "¡BOCINAZO!", 0)
                end
                if now < markUntil and (pos - mark).Magnitude < 10 and (initial == 1 or m ~= markOwner) then
                    markUntil = 0
                    for owner, other in members do
                        if other == markOwner then
                            pop(owner, other, "GUÍA LOCAL", 0)
                        end
                    end
                end
                if now - m.last > 4.5 then
                    m.combo = 0
                    m.streak = 0
                end
                if boostPads and now >= (m.padCd or 0) then
                    for _, padPos in boostPads do
                        if (pos - padPos).Magnitude < 5.5 then
                            m.padCd = now + 3.0
                            m.padBoost = now + 1.5
                            pop(p, m, "🚀 ¡IMPULSO NEÓN!", 50 * ohioMult)
                            break
                        end
                    end
                end
                if powerup and (pos - powerup.pos).Magnitude < 7.5 then
                    if powerup.kind == "turbo" then
                        m.ready = 0
                        m.speedBoost = math.max(m.speedBoost or 0, now + 4.5)
                        pop(p, m, "☕ ¡TURBO AURA 67!", 120 * ohioMult)
                    else
                        m.magnet = math.max(m.magnet or 0, now + 6.5)
                        pop(p, m, "🧲 ¡IMÁN DE PANES!", 120 * ohioMult)
                    end
                    powerup = nil
                    nextPowerup = now + math.random(18, 24)
                    for member in members do
                        net:FireClient(member, "powerup", nil, nil)
                    end
                end
                if bounty and bounty.kind == 3 and not m.bountyDone then
                    if m.r.AssemblyLinearVelocity.Magnitude > 5 then
                        m.runSec = (m.runSec or 0) + dt
                        m.bountyCur = math.floor(m.runSec)
                        if m.runSec >= bounty.goal then
                            m.bountyDone = true
                            m.ready = 0
                            pop(p, m, "🎯 ¡RETO COMPLETADO!", bounty.reward * ohioMult)
                        end
                    end
                end
                if goldId and goldPos and (pos - goldPos).Magnitude < 7.5 then
                    local baseReward = if event == 2 or event == 1 or event == 4 then 500 else 250
                    m.combo = math.min(7, m.combo + 2)
                    m.streak = (m.streak or 0) + 1
                    m.breadsTotal = (m.breadsTotal or 0) + 2
                    local reward = math.floor(baseReward * streakMult(m.streak) * ohioMult)
                    m.last = now
                    m.ready = math.max(0, m.ready - 1.5)
                    Progreso.award(p, "Ciudad", "PanDorado")
                    if m.role == 3 and not m.battery then
                        m.battery = true
                        pop(p, m, "🔋 ¡BATERÍA LISTA!", 100)
                    end
                    pop(p, m, if m.combo >= 7 then "¡AURA +670!" else "¡PAN DORADO 67!", reward)
                    if m.combo >= 7 then
                        m.combo = 0
                        m.frenzy = now + 6.7
                        m.frenzyBumpUsed = false
                        vigiaTaunt("👁️ TE HA DETECTADO")
                        pop(p, m, "¡SIX SEVEN!  6.7 s", 670 * ohioMult)
                    end
                    goldId = nil
                    goldPos = nil
                    nextGold = now + math.random(16, 22)
                    for member in members do
                        net:FireClient(member, "gold", nil, nil)
                    end
                end
                local pickupR = if now < (m.magnet or 0) then 22 else 7
                for id, v in drops do
                    if (pos - v).Magnitude < pickupR and now >= (m.taken[id] or 0) then
                        m.taken[id] = now + 14
                        m.last = now
                        m.combo += 1
                        m.streak = (m.streak or 0) + 1
                        m.breadsTotal = (m.breadsTotal or 0) + 1
                        if bounty and bounty.kind == 1 and not m.bountyDone then
                            m.bountyCur = (m.bountyCur or 0) + 1
                            if m.bountyCur >= bounty.goal then
                                m.bountyDone = true
                                m.ready = 0
                                pop(p, m, "🎯 ¡RETO COMPLETADO!", bounty.reward * ohioMult)
                            end
                        end
                        if m.role == 3 and not m.battery then
                            m.toasts = (m.toasts or 0) + 1
                            if m.toasts >= 3 then
                                m.toasts = 0
                                m.battery = true
                                pop(p, m, "🔋 ¡BATERÍA LISTA!", 100)
                            end
                        end
                        local basePts = m.combo * (if event == 2 or event == 1 or event == 4 then 20 else 10)
                        local reward = math.floor(basePts * streakMult(m.streak) * ohioMult)
                        m.score += reward
                        net:FireClient(p, "bite", id, reward, m.combo)
                        if m.combo == 7 then
                            m.combo = 0
                            m.frenzy = now + 6.7
                            m.frenzyBumpUsed = false
                            vigiaTaunt("👁️ TE HA DETECTADO")
                            pop(p, m, "¡SIX SEVEN!  6.7 s", 670 * ohioMult)
                        end
                        break
                    end
                end
                local frozen = now < (m.frozenUntil or 0)
                if m.hasFlashlight then
                    if m.flashlightOn then
                        m.battery = math.max(0, (m.battery or 0) - dt * 10)
                        if m.battery <= 0 then
                            m.flashlightOn = false
                        elseif not m.down and now >= (m.flashStunCd or 0) and now >= stun then
                            local toM = monster - pos
                            if toM.Magnitude <= 42 and toM.Magnitude > 0.1 and clear(pos, monster) then
                                local look = m.r.CFrame.LookVector
                                if Vector3.new(look.X, 0, look.Z).Unit:Dot(Vector3.new(toM.X, 0, toM.Z).Unit) >= 0.55 then
                                    stun = math.max(stun, now + 3.2)
                                    m.flashStunCd = now + 6.0
                                    pop(p, m, "⚡ ¡MONSTRUO CEGADO!", 200)
                                    vigiaTaunt("👁️ ¡LUZ!")
                                end
                            end
                        end
                    end
                    if m.beam then
                        m.beam.Enabled = m.flashlightOn == true and (m.battery or 0) > 0
                    end
                    for _, bat in batteries do
                        if bat.part and (pos - bat.pos).Magnitude <= 7.5 then
                            m.battery = math.min(100, (m.battery or 0) + 65)
                            pop(p, m, "🔋 +BATERÍA", 100)
                            bat.part:Destroy()
                            bat.part = nil
                            bat.respawnAt = now + 18
                            break
                        end
                    end
                end
                if not frozen and not m.down and not m.crossed then
                    for _, tr in traps do
                        if
                            now >= tr.rearmAt
                            and (pos - tr.pos).Magnitude <= 2.7
                            and math.abs(m.r.Position.Y - (tr.pos.Y + 3)) <= 3.0
                        then
                            tr.rearmAt = now + 25
                            m.frozenUntil = now + 2.5
                            frozen = true
                            bellSound:Play()
                            distract(tr.pos, 7)
                            vigiaTaunt("🔔 ¡TRAMPA ACTIVADA!")
                            pop(p, m, "🔔 ¡TRAMPA! PARALIZADO 2.5s", 0)
                            break
                        end
                    end
                end
                m.h.JumpPower = if frozen then 0 elseif event == 5 then 72 else 50
                m.h.WalkSpeed = if frozen
                    then 0
                    elseif now < m.dash then 44
                    elseif now < (m.padBoost or 0) then 42
                    elseif m.role == 2 then 21 + (if now < (m.speedBoost or 0) then 5 else 0)
                    else 22 + (if now < (m.speedBoost or 0) then 5 else 0)
            end
            local left = if deadline then deadline - now else ROUND_TIME - elapsed
            local powered = 0
            local timers = {}
            local atCore = 0
            table.clear(lit)
            for index, s in shelters do
                local on, warnCut = Grid.shelter(index, elapsed)
                on = on and left > 0 and currentPhase < 4
                if on then
                    lit[s.node] = true
                end
                if on ~= s.on or warnCut ~= s.warning then
                    s.on = on
                    s.warning = warnCut
                    local color = Color3.fromHex(if not on then "313948" elseif warnCut then "ffbe4f" else "72fff0")
                    s.light.Enabled = on
                    s.light.Color = color
                    s.bulb.Color = color
                    for _, line in s.rim do
                        line.Color = color
                        line.Transparency = if on then 0 else 0.9
                    end
                end
            end
            local needsBackup = true
            for _, member in members do
                if member.role == 1 and not member.down and not member.crossed and member.h.Health > 0 then
                    needsBackup = false
                    break
                end
            end
            for i, s in stations do
                if i == 5 then
                    break
                end
                local on = s.expires > now and left > 0 and currentPhase < 3
                for p, m in members do
                    if
                        left > 0
                        and not m.down
                        and not m.crossed
                        and currentPhase < 3
                        and m.h.Health > 0
                        and m.r.Parent == p.Character
                        and (m.role == 1 or needsBackup)
                        and (m.r.Position - s.pos).Magnitude <= 9
                        and s.expires - now < 12
                    then
                        if m.station ~= i then
                            m.station = i
                            m.since = now
                        end
                        local usedBattery = m.role == 3 and m.battery == true
                        local usedFast = m.role == 1 and m.fastNext == true
                        local repairTime = if m.role == 1 then 1.1 else 2.2
                        if usedBattery or usedFast or m.combo >= 4 or now < m.frenzy or now - m.since >= repairTime then
                            m.repairs = (m.repairs or 0) + 1
                            local firstOn = s.expires == 0
                            Progreso.award(p, "Ciudad", "Generador")
                            if usedBattery then
                                m.battery = false
                                pop(p, m, "🔋 ¡CARGA INSTANTÁNEA!", 250 * ohioMult)
                            elseif usedFast then
                                m.fastNext = false
                                pop(p, m, "⚡ ¡LUZ INSTANTÁNEA!", 250 * ohioMult)
                            else
                                pop(
                                    p,
                                    m,
                                    if m.role == 1
                                            and s.expires > 0
                                            and s.expires < now
                                        then "¡A TIEMPO!"
                                        else "¡GENERADOR ON!",
                                    if firstOn then (if event == 3 then 500 else 250) * ohioMult else 0
                                )
                            end
                            if firstOn then
                                local vKind = plan.order[i]
                                if vKind == 1 then
                                    local freed = 0
                                    for id in m.taken do
                                        if freed >= 3 then
                                            break
                                        end
                                        m.taken[id] = nil
                                        freed += 1
                                    end
                                    pop(p, m, "🎬 ¡CINE AURORA! LUZ ON", 150)
                                elseif vKind == 2 then
                                    for q, other in members do
                                        if not other.down and not other.crossed then
                                            other.speedBoost = math.max(other.speedBoost or 0, now + 4.5)
                                            pop(q, other, "🛒 ¡MERCADO! VELOCIDAD", 100 * ohioMult)
                                        end
                                    end
                                elseif vKind == 3 then
                                    for q, other in members do
                                        if not other.down and not other.crossed then
                                            other.ready = 0
                                            other.boostReady = 0
                                            other.whistleReady = 0
                                            other.markReady = 0
                                            pop(q, other, "🔧 ¡TALLER 67! LISTO", 100)
                                        end
                                    end
                                elseif vKind == 4 then
                                    stun = math.max(stun, now + 2.5)
                                    vigiaTaunt("👁️ TE HA DETECTADO")
                                    for q, other in members do
                                        if not other.down and not other.crossed then
                                            pop(q, other, "🚇 ¡METRO 67! VIGÍA PARALIZADO", 150 * ohioMult)
                                        end
                                    end
                                end
                            end
                            m.combo = 0
                            local bonus = if m.role == 1 then 25 elseif usedBattery then 12 elseif m.role == 3 then 6 else 0
                            s.expires = math.min(start + ROUND_TIME, now + duration + bonus)
                            on = true
                            m.station = nil
                        end
                    elseif m.station == i then
                        m.station = nil
                    end
                end
                if on then
                    lit[s.node] = true
                    powered += 1
                end
                if s.on ~= on then
                    update(s, on)
                end
                timers[i] = math.max(0, math.ceil(s.expires - now))
            end
            local core = stations[5]
            local active = (powered == 4 or elapsed < 12) and currentPhase < 3
            if core.on ~= active then
                update(core, active)
            end
            for _, bat in batteries do
                if not bat.part and bat.respawnAt > 0 and now >= bat.respawnAt then
                    local spot = pickBatterySpot() or bat.pos
                    bat.pos = spot
                    bat.part = makeBatteryPart(spot)
                    bat.respawnAt = 0
                end
            end
            -- VIP Radar guide inside Ciudad
            for p, m in members do
                if not p:GetAttribute("Pase") or m.down or m.crossed then
                    if p:GetAttribute("Guia") ~= nil then
                        p:SetAttribute("Guia", nil)
                    end
                    if p:GetAttribute("GuiaTipo") ~= nil then
                        p:SetAttribute("GuiaTipo", nil)
                    end
                else
                    local gDest, gKind = nil, nil
                    local pPos = flat(m.r)
                    if currentPhase == 3 and escapeGate then
                        gDest = escapeGate.Position
                        gKind = "ESCAPE"
                    elseif type(m.battery) == "number" and m.battery < 25 then
                        local bestD = math.huge
                        for _, bat in batteries do
                            if bat.part then
                                local d = (bat.pos - pPos).Magnitude
                                if d < bestD then
                                    bestD = d
                                    gDest = bat.pos
                                    gKind = "BATERÍA"
                                end
                            end
                        end
                    end
                    if not gDest and powered < 4 then
                        local bestD = math.huge
                        for i = 1, 4 do
                            local st = stations[i]
                            if not st.on then
                                local d = (st.pos - pPos).Magnitude
                                if d < bestD then
                                    bestD = d
                                    gDest = st.pos
                                    gKind = "GENERADOR"
                                end
                            end
                        end
                    end
                    if not gDest then
                        gDest = core.pos
                        gKind = "ENERGÍA"
                    end
                    p:SetAttribute("Guia", gDest)
                    p:SetAttribute("GuiaTipo", gKind)
                end
            end
            for _, tr in traps do
                local led = tr.part and tr.part:FindFirstChild("Led")
                if led then
                    led.Color = Color3.fromHex(if now >= tr.rearmAt then "ff2640" else "35303a")
                    local ledLight = led:FindFirstChild("LedLight")
                    if ledLight then
                        ledLight.Enabled = now >= tr.rearmAt
                    end
                end
            end
            local scanCountdown = 0
            if currentPhase < 3 and pending == 0 then
                local rem = nextScan - now
                if rem <= 3 and rem > 0 then
                    scanCountdown = math.ceil(rem)
                    if scanCountdown ~= lastScanWarn then
                        lastScanWarn = scanCountdown
                        for p in members do
                            net:FireClient(p, "pop", "⚠ ESCANEO EN " .. scanCountdown, 0)
                        end
                    end
                elseif rem <= 0 then
                    nextScan = now + (if currentLevel == 3 then 22 else 28)
                    lastScanWarn = 0
                    local nearestScanned = nil
                    local bestDist = math.huge
                    for p, m in members do
                        if not m.down and not m.crossed then
                            local pPos = flat(m.r)
                            if safe(pPos) then
                                pop(p, m, "✓ PROTEGIDO POR LA LUZ", 80)
                            else
                                m.frozenUntil = now + 2.5
                                pop(p, m, "⚠ ¡ESCANEADO! PARALIZADO 2.5s", 0)
                                local hl = Instance.new("Highlight")
                                hl.Name = "ScanMark"
                                hl.FillColor = Color3.fromHex("ff2640")
                                hl.OutlineColor = Color3.fromHex("ff8899")
                                hl.FillTransparency = 0.55
                                hl.Parent = p.Character
                                task.delay(2.5, function()
                                    if hl.Parent then
                                        hl:Destroy()
                                    end
                                end)
                                local d = (pPos - monster).Magnitude
                                if d < bestDist then
                                    bestDist = d
                                    nearestScanned = pPos
                                end
                            end
                        end
                    end
                    if nearestScanned then
                        distract(nearestScanned, 6)
                        burstUntil = now + 2.5
                        vigiaTaunt("👁️ ESCANEO COMPLETADO")
                    end
                end
            end
            if powered == 4 and not doorOpen and not hasKey then
                doorOpen = true
                alarmActive = true
                electricDoor.CanCollide = false
                electricDoor.Transparency = 1
                keyPart.Transparency = 1
                for _, kp in keyParts do
                    kp.Transparency = 0
                end
                keyLight.Enabled = true
                keyBeam.Transparency = 0.52
                keyTag.Enabled = true
                alarmSound:Play()
                distract(origin, 8)
                vigiaTaunt("🚨 ¡ALARMAS ACTIVADAS!")
                for p in members do
                    net:FireClient(p, "pop", "🚨 ¡PUERTA ELÉCTRICA ABIERTA! AGARRA LA LLAVE", 0)
                end
            elseif doorOpen and not hasKey and powered < 4 then
                doorOpen = false
                alarmActive = false
                electricDoor.CanCollide = true
                electricDoor.Transparency = 0.35
                keyPart.Transparency = 1
                for _, kp in keyParts do
                    kp.Transparency = 1
                end
                keyLight.Enabled = false
                keyBeam.Transparency = 1
                keyTag.Enabled = false
                alarmSound:Stop()
                for p in members do
                    net:FireClient(p, "pop", "⚡ ¡SE APAGÓ UN GENERADOR! Vuelve a encender los 4", 0)
                end
            end
            if doorOpen and powered == 4 and not hasKey then
                for p, m in members do
                    if not m.down and not m.crossed and (flat(m.r) - keyPos).Magnitude <= 7.5 then
                        hasKey = true
                        keyPart.Transparency = 1
                        for _, kp in keyParts do
                            kp.Transparency = 1
                        end
                        keyLight.Enabled = false
                        keyBeam.Transparency = 1
                        keyTag.Enabled = false
                        held = 15
                        Progreso.award(p, "Ciudad", "Sello")
                        pop(p, m, "🔑 ¡LLAVE OBTENIDA! ¡AL PORTÓN!", 300)
                        distract(flat(m.r), 7)
                        break
                    end
                end
            end
            local newPhase = if deadline and left <= 5
                then 4
                elseif hasKey then 3
                elseif doorOpen then 2
                else 1
            if newPhase ~= currentPhase then
                currentPhase = newPhase
                if currentPhase > lastPhase then
                    lastPhase = currentPhase
                end
                if currentPhase == 3 and not escapeGate then
                    spawnEscapeGate()
                end
                for p in members do
                    net:FireClient(p, "phase", currentPhase, escapePos)
                end
            end
            if elapsed >= 4 and now >= stun then
                local chasing = now < searchUntil and now >= decoyUntil
                if chasing and now >= nextBurst and not safe(monster) then
                    warningUntil = now + 0.8
                    burstUntil = warningUntil + 1.6
                    recoverUntil = burstUntil + 2
                    nextBurst = now + 8
                end
                local speed = if now < warningUntil
                    then 12
                    elseif now < burstUntil then 32
                    elseif now < recoverUntil then 13
                    elseif chasing or now < decoyUntil then 26
                    else 20
                if alarmActive then
                    speed += 5
                end
                local waveBonus = if event == 3 or event == 6 then 2 else 0
                move(dt, (speed + waveBonus + (if currentPhase >= 3 then 4 else 0)) * cfg.speedMult)
            end
            -- Resolve the entire gate snapshot before contact, independent of dictionary order.
            if escapePos and gateLurePending then
                gateLurePending = false
                distract(escapePos, 6)
            end
            if escapePos and gateOpened then
                for p, m in members do
                    if
                        not m.down
                        and not m.crossed
                        and p.Character == m.r.Parent
                        and m.h.Health > 0
                        and math.abs(m.r.Position.Y - origin.Y) < 12
                    then
                        local entered
                        deadline, entered = District.cross(deadline, now, left, (flat(m.r) - escapePos).Magnitude)
                        if entered then
                            m.crossed = true
                            m.station = nil
                            m.r.Anchored = true
                            Progreso.award(p, "Ciudad", "Escape")
                            pop(p, m, if deadline - now < 2 then "¡POR UN PELO!" else "¡ESCAPE 10/10!", 1000 * ohioMult)
                        end
                    end
                end
            end
            local alive = 0
            for p, m in members do
                local pos = flat(m.r)
                if m.down or m.crossed then
                    continue
                end
                if safe(pos) then
                    m.immune = math.max(m.immune, now + 1)
                end
                local distance = (monster - pos).Magnitude
                if
                    now >= stun
                    and now < m.frenzy
                    and not m.frenzyBumpUsed
                    and now < m.dash
                    and distance < 8.5
                    and clear(monster, pos)
                then
                    m.frenzyBumpUsed = true
                    stun = now + 2.2
                    m.immune = math.max(m.immune, now + 1.2)
                    pop(p, m, "⚡ ¡ATURDIDO!", 200)
                    vigiaTaunt("👁️ TE HA DETECTADO")
                elseif
                    now >= stun
                    and distance >= 7.2
                    and distance < 14
                    and not safe(pos)
                    and clear(monster, pos)
                    and now >= (m.nearMissCd or 0)
                then
                    m.nearMissCd = now + 4.0
                    m.dodges = (m.dodges or 0) + 1
                    m.ready = math.max(0, m.ready - 1.5)
                    Progreso.award(p, "Ciudad", "Esquive")
                    local isAnkle = now < m.dash
                    pop(
                        p,
                        m,
                        if isAnkle then "⚡ ¡ESQUIVE!" else "⚡ ¡POR LOS PELOS!",
                        (if isAnkle then 200 else 150) * ohioMult
                    )
                    vigiaTaunt("👁️ CERCA...")
                    if bounty and bounty.kind == 2 and not m.bountyDone then
                        m.bountyCur = (m.bountyCur or 0) + 1
                        if m.bountyCur >= bounty.goal then
                            m.bountyDone = true
                            m.ready = 0
                            pop(p, m, "🎯 ¡RETO COMPLETADO!", bounty.reward * ohioMult)
                        end
                    end
                end
                if
                    m.h.Health <= 0
                    or p.Character ~= m.r.Parent
                    or math.abs(m.r.Position.Y - origin.Y) > 22
                    or (pos - origin).Magnitude > 270
                then
                    remove(p, "FUERA DE SERVICIO", Grid.rank(m.score or 0, lastPhase, false))
                elseif
                    now >= stun
                    and now >= m.immune
                    and distance < 6.8
                    and not safe(pos)
                    and clear(monster, pos)
                then
                    if m.role == 2 and not m.shield then
                        m.shield = true
                        m.immune = now + 2.0
                        pop(p, m, "🛡️ ¡ESCUDO ACTIVADO!", 300)
                        stun = now + 2.5
                        burstUntil, warningUntil, searchUntil = 0, 0, 0
                    else
                        if left > 0 then
                            caught(p, m)
                            if members[p] and m.down then
                                pending += 1
                            end
                        else
                            remove(p, "EL VIGÍA TE ATRAPÓ", Grid.rank(m.score or 0, lastPhase, false))
                        end
                    end
                end
                if members[p] and not m.down then
                    alive += 1
                    if (pos - origin).Magnitude <= 18 then
                        atCore += 1
                    end
                end
            end
            pad.Transparency = 1
            padBeam.Transparency = 1
            padTag.Enabled = false
            sealProgress = 0
            local _ = padLabel
            local _ = nextPad
            local crossed, remaining = 0, 0
            local trapped = {}
            local runners = {}
            for p, m in members do
                if m.crossed then
                    crossed += 1
                else
                    remaining += 1
                end
                if deadline and not m.crossed and not m.down then
                    table.insert(runners, p.DisplayName .. " " .. math.ceil((flat(m.r) - escapePos).Magnitude))
                end
                if m.trapped then
                    table.insert(trapped, { id = p.UserId, name = p.DisplayName })
                end
            end
            local result
            table.sort(trapped, function(a, b)
                return a.id < b.id
            end)
            if deadline then
                result = District.finish(deadline, now, crossed, remaining)
                left = deadline - now
            elseif left <= 0 then
                result = "CIUDAD PERDIDA"
            elseif pending == 0 then
                result = Grid.result(initial, alive, powered, held, left, false)
            end
            if result then
                action = nil
                local win = deadline ~= nil and crossed > 0
                if win then
                    for p, m in members do
                        if not m.crossed then
                            remove(p, "PORTÓN CERRADO", Grid.rank(m.score or 0, lastPhase, false))
                        end
                    end
                    for p, m in members do
                        local targetPos = if m.r and m.r.Parent then m.r.Position else (escapePos or origin)
                        net:FireClient(p, "seal", targetPos)
                    end
                    task.wait(2.2)
                end
                return result, win, lastPhase, currentLevel
            end
            for p, m in members do
                local skillReadyAt = if m.role == 1
                    then m.boostReady
                    elseif m.role == 2 then m.whistleReady
                    elseif m.role == 3 then m.markReady
                    else 0
                local skillCd = if currentPhase >= 3 then 0 else math.max(0, (skillReadyAt or 0) - now)
                net:FireClient(
                    p,
                    "tick",
                    monster,
                    timers,
                    math.ceil(left),
                    alive,
                    math.floor(held),
                    m.station and math.max(1, math.ceil((if m.role == 1 then 1.1 else 2.2) - (now - m.since))),
                    safe(flat(m.r)),
                    m.shield,
                    atCore,
                    m.score,
                    m.combo,
                    math.max(0, m.ready - now),
                    math.max(0, m.frenzy - now),
                    event,
                    now < stun,
                    currentPhase,
                    sealProgress,
                    goldId,
                    goldPos,
                    escapePos,
                    {
                        backup = needsBackup,
                        keyTarget = if currentPhase == 2 then keyPos else nil,
                        crossed = m.crossed,
                        trapped = m.trapped,
                        targets = if m.crossed then trapped else nil,
                        runners = if m.crossed then table.concat(runners, " • ") else nil,
                        charges = charges,
                        final = deadline ~= nil,
                        warning = now < warningUntil,
                        burst = now < burstUntil,
                        mark = if now < markUntil then mark else nil,
                        label = markName,
                        streak = streakMult(m.streak or 0),
                        bounty = if bounty and not m.bountyDone
                            then {
                                text = bounty.text,
                                cur = m.bountyCur or 0,
                                goal = bounty.goal,
                                left = math.max(0, math.ceil(bounty.untilAt - now)),
                            }
                            else nil,
                        skill = if m.hasFlashlight then (m.battery or 0) > 0 else false,
                        skillCd = skillCd,
                        hasFlashlight = m.hasFlashlight == true,
                        flashlightOn = m.flashlightOn == true,
                        battery = math.floor(m.battery or 0),
                        hasPistol = m.hasPistol == true,
                        pistolCd = math.max(0, math.ceil((m.pistolCd or 0) - now)),
                        scanCountdown = scanCountdown,
                        frozen = now < (m.frozenUntil or 0),
                        alarmActive = alarmActive,
                        hasKey = hasKey,
                        doorOpen = doorOpen,
                    }
                )
            end
        end
    end
    local function queue(skipDoor)
        local secs = if skipDoor then 4 else 8
        for _, m in members do
            m.vote = nil
        end
        for sec = secs, 1, -1 do
            queueSec = sec
            for p, m in members do
                if
                    m.h.Health <= 0
                    or p.Character ~= m.r.Parent
                    or (not skipDoor and (m.r.Position - door.Position).Magnitude > 18)
                then
                    remove(p, "SALISTE DE LA COLA")
                end
            end
            if not next(members) then
                return
            end
            local lvl = tallyVotes()
            currentLevel = lvl
            broadcastQueue()
            label.Text = "CIUDAD   •   " .. Grid.levelConfig(lvl).name .. "   •   " .. sec .. " s"
            task.wait(1)
        end
        local finalLevel = tallyVotes()
        currentLevel = finalLevel
        running = true
        prompt.Enabled = false
        label.Text = "CIUDAD   •   " .. Grid.levelConfig(finalLevel).name
        return play(finalLevel)
    end
    local pending = false
    label.Text = "CIUDAD   /   APAGÓN"
    local function finishQueue(skipDoor)
        pending = true
        local ok, result, won, finalPhase, playedLevel = pcall(queue, skipDoor)
        if not ok then
            warn(result)
            result = "RONDA INTERRUMPIDA"
            won = false
            finalPhase = 1
            playedLevel = currentLevel
        end
        action = nil
        local squad = {}
        if won == true then
            for player in members do
                table.insert(squad, player)
            end
        end
        local mvpSummary = buildMvpSummary()
        for player, m in members do
            if won ~= true then
                Progreso.resetStreak(player)
            end
            remove(player, result, Grid.rank(m.score or 0, finalPhase or 1, won == true), won == true, mvpSummary)
        end
        if arena then
            arena:Destroy()
            arena = nil
        end
        running = false
        pending = false
        prompt.Enabled = true
        label.Text = "CIUDAD   /   APAGÓN"
        if won == true and onEscape and #squad > 0 then
            onEscape(squad, playedLevel or currentLevel)
        end
    end
    if registerReplay then
        registerReplay(function(squad)
            if running or pending then
                return false
            end
            local added = 0
            for _, p in squad do
                local char = p.Character
                local r = char and char:FindFirstChild("HumanoidRootPart")
                local h = char and char:FindFirstChildOfClass("Humanoid")
                if
                    p.Parent == Players
                    and not members[p]
                    and not p:GetAttribute("EnCeredy")
                    and r
                    and h
                    and h.Health > 0
                then
                    local data = enter(p)
                    if data then
                        p:SetAttribute("EnCiudad", true)
                        members[p] = { h = h, r = r, data = data, speed = h.WalkSpeed }
                        added += 1
                    end
                end
            end
            if added == 0 then
                return false
            end
            task.spawn(finishQueue, true)
            return true
        end)
    end
    prompt.Triggered:Connect(function(p)
        local char = p.Character
        local r = char and char:FindFirstChild("HumanoidRootPart")
        local h = char and char:FindFirstChildOfClass("Humanoid")
        if
            running
            or members[p]
            or p:GetAttribute("EnCeredy")
            or not r
            or not h
            or h.Health <= 0
            or h.Sit
            or (r.Position - door.Position).Magnitude > 13
        then
            return
        end
        local data = enter(p)
        if not data then
            return
        end
        p:SetAttribute("EnCiudad", true)
        members[p] = { h = h, r = r, data = data, speed = h.WalkSpeed }
        if pending then
            return
        end
        finishQueue(false)
    end)
end
