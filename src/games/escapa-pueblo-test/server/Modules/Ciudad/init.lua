local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Chance = require(RS.Framework.Capability.ReceiptLedger.SecondChance)
local Grid = require(script.Grid)
local build = require(script.City)
local V, C = Vector3.new, CFrame.new
local roles = { "Ingeniería", "Guardia", "Civil" }
local colors = { "ffc352", "59cdfc", "ce94ff" }
local function outfit(char, role)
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
        attach(torso, V(w, 1.56, d), V(0, 0, 0), ({ "99502a", "20334c", "513964" })[role])
        for _, s in { -1, 1 } do
            attach(torso, V(0.23, 1.6, d + 0.05), V(w * 0.31 * s, 0, 0), colors[role]).Material = Enum.Material.Neon
        end
        attach(torso, V(1.34, 1.48, 0.65), V(0, 0, d * 0.5 + 0.29), "253244")
    end
    if head and role ~= 3 then
        attach(head, V(1.52, 0.59, 1.49), V(0, 0.52, 0), if role == 1 then colors[1] else "14273d")
        attach(head, V(1.65, 0.12, 1.86), V(0, 0.29, -0.15), colors[role])
    end
    return kit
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
                if obj:IsA("BasePart") and obj.Name == "Nombre" and (obj.Position - entry.Position).Magnitude < 14 then
                    local text = obj:FindFirstChildWhichIsA("TextLabel", true)
                    if text and text.Text:upper():find("PRÓXIMAMENTE", 1, true) then
                        door = entry
                        text.Text = "CIUDAD"
                    end
                end
            end
        end
    end
    if door and festival then
        for _, obj in festival:GetChildren() do
            if obj:IsA("BasePart") and obj.Name == "Clausura" and (obj.Position - door.Position).Magnitude < 6 then
                obj:Destroy()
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
    local function remove(p, result, rank, toPueblo)
        local m = members[p]
        if not m then
            return
        end
        members[p] = nil
        Chance.cancel(p)
        if m.down and m.r.Parent then
            m.r.Anchored = false
        end
        p:SetAttribute("ContinueLife", nil)
        p:SetAttribute("ContinueUntil", nil)
        if m.kit then
            m.kit:Destroy()
        end
        if m.h.Parent then
            m.h.WalkSpeed = m.speed
        end
        if p.Parent == Players then
            p:SetAttribute("EnCiudad", nil)
            leave(p, m.data, toPueblo == true)
            net:FireClient(p, "exit", result, m.score or 0, rank, toPueblo == true)
        end
    end
    Players.PlayerRemoving:Connect(function(p)
        Chance.cancel(p)
        members[p] = nil
    end)
    net.OnServerEvent:Connect(function(p, cmd, arg)
        local m = members[p]
        if cmd == "dash" and m and m.ready and not m.down and time() >= m.ready then
            m.ready = time() + Grid.levelConfig(currentLevel).turboCd
            m.dash = time() + 0.68
            net:FireClient(p, "pop", "¡TURBO!", 0)
        elseif cmd == "vote" and m and not running and (arg == 1 or arg == 2 or arg == 3) then
            m.vote = arg
            broadcastQueue()
        elseif cmd == "checkout" and m and m.down and not m.waiting and workspace:GetServerTimeNow() < m.down then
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
        local city, nodes, stations, blocks, shelters = build()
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
        local drops = {}
        for i, v in nodes do
            local x, z = Grid.xy(i)
            for _, axis in { V(1, 0, 0), V(0, 0, 1) } do
                if (axis.X == 1 and x < 5) or (axis.Z == 1 and z < 5) then
                    for _, k in { 17, 34, 51 } do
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
        local initial = 0
        local offset = math.random(0, 2)
        for p, m in members do
            initial += 1
            local role = (initial + offset - 1) % 3 + 1
            m.role = role
            m.score = 0
            m.combo = 0
            m.frenzy = 0
            m.last = 0
            m.dash = 0
            m.ready = 0
            m.immune = 0
            m.taken = {}
            m.kit = outfit(p.Character, role)
            m.h.WalkSpeed = if role == 3 then 23 else 19
            local a = initial * 2.4
            p.Character:PivotTo(C(origin + V(9 * math.sin(a), 4, 9 * math.cos(a))))
            m.r.AssemblyLinearVelocity = V(0, 0, 0)
            net:FireClient(p, "start", roles[role], origin, drops, currentLevel)
        end
        local start = time()
        local ROUND_TIME = cfg.roundTime
        local duration = math.max(40, (if initial == 1 then 90 elseif initial == 2 then 70 else 56) + cfg.genBoost)
        local lit = {}
        local held = 0
        local sealProgress = 0
        local currentPhase = 1
        local lastPhase = 1
        local escaped = false
        local parryImmunity = 0
        local goldId = nil
        local goldPos = nil
        local nextGold = start + 6
        local cornerNodes = { 1, 6, 31, 36 }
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
        local sealAngle = math.random() * math.pi * 2
        local function nextPad()
            sealAngle += 2 * math.pi / 3
            pad.Position = origin + V(math.cos(sealAngle) * 13, 0.3, math.sin(sealAngle) * 13)
        end
        nextPad()
        local function spawnEscapeGate()
            local idx = cornerNodes[math.random(#cornerNodes)]
            escapePos = nodes[idx]
            escapeGate = Instance.new("Part")
            escapeGate.Name = "PortonEscape"
            escapeGate.Size = V(13, 14, 1.8)
            escapeGate.Anchored = true
            escapeGate.CanCollide = false
            escapeGate.CanQuery = false
            escapeGate.Material = Enum.Material.Neon
            escapeGate.Color = Color3.fromHex("72fff0")
            escapeGate.Transparency = 0.28
            escapeGate.CFrame = C(escapePos + V(0, 7, 0))
            escapeGate.Parent = city
            local lightBeam = Instance.new("Part")
            lightBeam.Name = "FaroEscape"
            lightBeam.Size = V(3.5, 95, 3.5)
            lightBeam.Anchored = true
            lightBeam.CanCollide = false
            lightBeam.CanQuery = false
            lightBeam.Material = Enum.Material.Neon
            lightBeam.Color = Color3.fromHex("ff497e")
            lightBeam.Transparency = 0.55
            lightBeam.CFrame = C(escapePos + V(0, 47.5, 0))
            lightBeam.Parent = city
            local glow = Instance.new("PointLight")
            glow.Color = Color3.fromHex("72fff0")
            glow.Range = 56
            glow.Brightness = 6
            glow.Parent = escapeGate
        end
        local monster = nodes[9]
        local stun = 0
        local function pop(p, m, what, value)
            m.score += value
            net:FireClient(p, "pop", what, value)
        end
        local function caught(p, m)
            m.down = workspace:GetServerTimeNow() + 20
            m.waiting = false
            m.life = game.HttpService:GenerateGUID(false)
            m.r.Anchored = true
            m.station = nil
            m.combo = 0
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
        local dest = 9
        local previous = 9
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
            local first, dist = Grid.routes(dest, lit)
            local best, nextNode = math.huge, nil
            for _, m in members do
                local pos = flat(m.r)
                if m.down or time() < m.immune or safe(pos) then
                    continue
                end
                for i, d in dist do
                    local gap = (pos - nodes[i]).Magnitude
                    if gap <= 53 and clear(nodes[i], pos) then
                        local score = d * 68 + gap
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
                local limit = 44
                for _, m in members do
                    local pos = flat(m.r)
                    local d = (pos - monster).Magnitude
                    if
                        not m.down
                        and time() >= m.immune
                        and not safe(monster)
                        and d < limit
                        and not safe(pos)
                        and clear(monster, pos)
                    then
                        target = pos
                        limit = d
                    end
                end
            end
            local delta = target - monster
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
        local last = start
        while next(members) do
            task.wait(0.075)
            local now = time()
            local dt = math.min(now - last, 0.25)
            last = now
            local standing = 0
            local pending = 0
            for p, m in members do
                if m.down then
                    if
                        workspace:GetServerTimeNow() >= m.down
                        or m.h.Health <= 0
                        or not p.Character
                        or m.r.Parent ~= p.Character
                    then
                        remove(p, "FIN DE LA RONDA")
                    else
                        pending += 1
                    end
                else
                    standing += 1
                end
            end
            if standing == 0 and pending > 0 then
                start += dt
                for _, station in stations do
                    station.expires += dt
                end
                continue
            end
            local elapsed = now - start
            local event = if elapsed % 22 < 7 then math.floor(elapsed / 22) % 3 + 1 else 0
            if not goldId and now >= nextGold and #drops > 0 then
                goldId = math.random(#drops)
                goldPos = drops[goldId]
                for p in members do
                    net:FireClient(p, "gold", goldId, goldPos)
                end
            end
            for p, m in members do
                if m.down then
                    continue
                end
                local pos = flat(m.r)
                if now - m.last > 3.6 then
                    m.combo = 0
                end
                if goldId and goldPos and (pos - goldPos).Magnitude < 7.5 then
                    local reward = if event == 1 then 500 else 250
                    m.combo = math.min(7, m.combo + 2)
                    m.last = now
                    m.ready = math.max(0, m.ready - 1.5)
                    pop(p, m, if m.combo >= 7 then "¡AURA +670!" else "¡PAN DORADO 67!", reward)
                    if m.combo >= 7 then
                        m.combo = 0
                        m.frenzy = now + 6.7
                        pop(p, m, "¡SIX SEVEN!  6.7 s", 670)
                    end
                    goldId = nil
                    goldPos = nil
                    nextGold = now + math.random(16, 22)
                    for member in members do
                        net:FireClient(member, "gold", nil, nil)
                    end
                end
                for id, v in drops do
                    if (pos - v).Magnitude < 7 and now >= (m.taken[id] or 0) then
                        m.taken[id] = now + 14
                        m.last = now
                        m.combo += 1
                        local reward = m.combo * (if event == 1 then 20 else 10)
                        m.score += reward
                        net:FireClient(p, "bite", id, reward, m.combo)
                        if m.combo == 7 then
                            m.combo = 0
                            m.frenzy = now + 6.7
                            pop(p, m, "¡SIX SEVEN!  6.7 s", 670)
                        end
                        break
                    end
                end
                m.h.WalkSpeed = if now < m.dash
                    then 48
                    elseif now < m.frenzy then 33
                    elseif event == 2 then 28.5
                    elseif m.role == 3 then 24.5
                    else 22
            end
            local left = ROUND_TIME - elapsed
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
            for i, s in stations do
                if i == 5 then
                    break
                end
                local on = s.expires > now and left > 0
                for p, m in members do
                    if
                        left > 0
                        and not m.down
                        and m.h.Health > 0
                        and m.r.Parent == p.Character
                        and (m.r.Position - s.pos).Magnitude <= 9
                        and s.expires - now < 12
                    then
                        if m.station ~= i then
                            m.station = i
                            m.since = now
                        end
                        if m.combo >= 4 or now < m.frenzy or now - m.since >= (if m.role == 1 then 1.5 else 2.2) then
                            pop(p, m, "¡GENERADOR ON!", 250)
                            m.combo = 0
                            s.expires = math.min(start + ROUND_TIME, now + duration + (if m.role == 3 then 6 else 0))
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
            local newPhase = Grid.phase(powered, held, left)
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
            if elapsed >= 3 and now >= stun then
                move(dt, Grid.vigiaSpeed(currentPhase, elapsed, event, currentLevel))
            end
            local alive = 0
            for p, m in members do
                local pos = flat(m.r)
                if m.down then
                    continue
                end
                local distance = (monster - pos).Magnitude
                if
                    m.h.Health <= 0
                    or p.Character ~= m.r.Parent
                    or math.abs(m.r.Position.Y - origin.Y) > 22
                    or (pos - origin).Magnitude > 270
                then
                    remove(p, "FUERA DE SERVICIO", Grid.rank(m.score or 0, lastPhase, false))
                elseif
                    now >= stun
                    and now >= parryImmunity
                    and distance < 12
                    and (now < m.dash or now < m.frenzy)
                    and clear(monster, pos)
                then
                    stun = now + (if currentPhase >= 3 then cfg.stunLate else cfg.stun)
                    parryImmunity = now + cfg.parryImm
                    m.immune = now + 2.2
                    pop(
                        p,
                        m,
                        if currentPhase >= 3 then "¡NO TE REGALES!" else "¡BONK SIGMA!",
                        if currentPhase >= 3 then 600 else 450
                    )
                elseif
                    now >= stun
                    and now >= m.immune
                    and distance < 6
                    and not safe(pos)
                    and not safe(monster)
                    and clear(monster, pos)
                then
                    if m.role == 2 and not m.shield then
                        m.shield = true
                        local far = 0
                        for i, node in nodes do
                            local d = (node - pos).Magnitude
                            if not lit[i] and d > far then
                                far = d
                                monster = node
                                dest = i
                                previous = i
                            end
                        end
                    else
                        if left > 0 then
                            caught(p, m)
                            pending += 1
                        else
                            remove(p, "LA SOMBRA TE ATRAPÓ", Grid.rank(m.score or 0, lastPhase, false))
                        end
                    end
                end
                if members[p] and not m.down then
                    alive += 1
                    if (pos - origin).Magnitude <= 18 then
                        atCore += 1
                    end
                    if currentPhase >= 3 and escapePos and (pos - escapePos).Magnitude <= 11 then
                        escaped = true
                        pop(p, m, "¡ESCAPE 10/10!", 1000)
                    end
                end
            end
            pad.Transparency = if currentPhase == 2 then 0.1 else 1
            if currentPhase == 1 then
                held = 0
                sealProgress = 0
            elseif currentPhase == 2 and alive > 0 then
                local onPad = nil
                for p, m in members do
                    if not m.down and (flat(m.r) - pad.Position).Magnitude <= 6.5 then
                        onPad = { p = p, m = m }
                        break
                    end
                end
                if onPad then
                    sealProgress = math.min(1, sealProgress + dt / cfg.sealTime)
                    if sealProgress >= 1 then
                        sealProgress = 0
                        held += 5
                        pop(onPad.p, onPad.m, "SELLO " .. tostring(held / 5) .. "/3", 300)
                        nextPad()
                    end
                else
                    sealProgress = math.max(0, sealProgress - dt * 0.5)
                end
            end
            local result = if pending > 0
                    and alive <= 1
                    and not escaped
                then nil
                else Grid.result(initial, alive, powered, held, left, escaped)
            if result then
                local win = escaped
                if win then
                    for p, m in members do
                        if m.down then
                            remove(p, "TU EQUIPO ESCAPÓ", Grid.rank(m.score or 0, lastPhase, true))
                        end
                    end
                    for p in members do
                        net:FireClient(p, "seal", escapePos or origin)
                    end
                    task.wait(3.2)
                end
                return result, win, lastPhase, currentLevel
            end
            for p, m in members do
                net:FireClient(
                    p,
                    "tick",
                    monster,
                    timers,
                    math.ceil(left),
                    alive,
                    math.floor(held),
                    m.station and math.ceil((if m.role == 1 then 1.5 else 2.2) - (now - m.since)),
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
                    escapePos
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
        local squad = {}
        if won == true then
            for player in members do
                table.insert(squad, player)
            end
        end
        for player, m in members do
            remove(player, result, Grid.rank(m.score or 0, finalPhase or 1, won == true), won == true)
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
