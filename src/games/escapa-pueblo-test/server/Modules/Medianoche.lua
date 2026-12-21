local A = require(
    game:GetService("ServerScriptService")
        :WaitForChild("Games")
        :WaitForChild("EscapaPuebloTest")
        :WaitForChild("Modules").Arte
)
local P = require(
    game:GetService("ServerScriptService")
        :WaitForChild("Games")
        :WaitForChild("EscapaPuebloTest")
        :WaitForChild("Modules").Progreso
)
local Path = require(
    game:GetService("ServerScriptService")
        :WaitForChild("Games")
        :WaitForChild("EscapaPuebloTest")
        :WaitForChild("Modules").Rutas
)
local V, C = Vector3.new, CFrame.new
local Hide = require(
    game:GetService("ServerScriptService")
        :WaitForChild("Games")
        :WaitForChild("EscapaPuebloTest")
        :WaitForChild("Modules").Refugios
)
local M = {}
local Sala = require(
    game:GetService("ServerScriptService")
        :WaitForChild("Games")
        :WaitForChild("EscapaPuebloTest")
        :WaitForChild("Modules").Sala
)
-- Una campana envía a un solo vigía a la caja. El portador no emite una señal continua.
local function ring(n, monsters, v, now)
    n.state.Susto:FireAllClients("CampanaAlarma", v)
    local chosen, best = nil, math.huge
    for _, e in monsters do
        if e.reserved then
            continue
        end
        local score = (e.pos - v).Magnitude + math.max(0, e.stun - now) * 13
        if e.bell and now < e.untilBell then
            score += 180
        end
        if score < best then
            chosen = e
            best = score
        end
    end
    if chosen then
        chosen.bell = v
        chosen.untilBell = now + math.clamp(best / 14 + 3, 5, 17)
        chosen.response = now + 1.3
        chosen.m:SetAttribute("Campana", v)
    end
end
local rng = Random.new()
local function flat(v)
    return V(v.X, 0, v.Z)
end
local function attr(n, k, v)
    if n.state:GetAttribute(k) ~= v then
        n.state:SetAttribute(k, v)
    end
end
local power = V(0, 0, 16)
local function machine(n, v, kind)
    local m = A.model(n.world, kind)
    m.WorldPivot = C(v)
    local b = A.kit(m, C(v))
    local col = kind == "Generador" and "4afde2" or kind == "Palanca" and "ff3d4e" or "ff9d28"
    A.disc(b, "Base", 0, 0.44, 0, 2.68, 0.41, "2d2536", "DiamondPlate")
    b("Motor", 0, 2.16, 0, 4.08, 3.14, 2.49, "364052", "CorrodedMetal")
    for _, s in { -1, 1 } do
        b("Latón", 1.89 * s, 2.29, 0, 0.29, 3.32, 2.74, col, "Metal")
        for i = 1, 4 do
            b("Ventila", 0, 1.1 + i * 0.43, s * 1.31, 2.71, 0.19, 0.14, "1a172e")
        end
    end
    local bulb = b("Luz", 0, 5.19, 0, 1.62, 2.72, 1.62, col, "Neon")
    A.light(bulb, col, 21, 2.4)
    if kind == "Generador" then
        for i = 1, n.total do
            local x = (i - (n.total + 1) / 2) * 0.88
            local part = b("Contacto", x, 3.21, 1.37, 0.54, 0.47, 0.19, "a74232")
            table.insert(n.contacts, part)
        end
        for _, s in { -1, 1 } do
            local k = A.kit(m, C(v) * C(0, 7.96, s * 0.13) * CFrame.Angles(0, s < 0 and math.pi or 0, 0))
            A.sign(k("Etiqueta", 0, 0, 0, 9.31, 2.18, 0.23, "101d29"), "GENERADOR", col)
        end
    elseif kind == "Palanca" then
        b("Palanca", 0, 4.71, 1.72, 0.32, 3.4, 0.32, "aca08f", "Metal", CFrame.Angles(0.45, 0, 0))
        b("Mango", 0, 6.24, 2.49, 2.43, 0.62, 0.65, col, "Neon")
    else
        for _, y in { 4, 6.44 } do
            A.disc(b, "Contacto", 0, y, 0, 1.21, 0.46, "b48243", "Metal")
        end
        A.disc(b, "Aro", 0, 5.19, 0, 0.97, 2.31, col, "Glass")
    end
    local ray = A.disc(b, "Señal", 0, 16.7, 0, 0.24, 19, col, "Neon")
    ray.Transparency = 0.49
    local ringPad = A.disc(b, "AroGenerador", 0, 0.14, 0, kind == "Generador" and 12 or 8.5, 0.12, col, "Neon")
    ringPad.Transparency = 0.45
    ringPad.CanCollide = false
    ringPad.CanTouch = false
    ringPad.CanQuery = false
    return m
end
local function alarm(n, pos, now)
    n.alarm = pos
    n.alarmTime = now + 5
    n.state.Susto:FireAllClients("CampanaAlarma", pos)
end
local function detach(p)
    p:SetAttribute("Fusible", nil)
    local c = p.Character and p.Character:FindFirstChild("Batería")
    if c then
        c:Destroy()
    end
end
function M.drop(n, p)
    n.nearMiss[p] = nil
    local source = n.held[p]
    if source then
        n.boxes[source] = machine(n, source, "Fusible")
        n.held[p] = nil
        detach(p)
    end
end
function M.close(n, players)
    for p, d in players do
        Hide.update(n, p, d, nil)
    end
    for p in n.held do
        if p.Parent then
            detach(p)
        end
    end
    if n.boosted then
        for h, delta in n.boosted do
            if h.Parent then
                h.WalkSpeed = math.max(8, h.WalkSpeed - delta)
            end
        end
        table.clear(n.boosted)
    end
    if n.trail then
        n.trail:Destroy()
        n.trail = nil
    end
    if n.nearMiss then
        table.clear(n.nearMiss)
    end
    if n.dodgeCooldown then
        table.clear(n.dodgeCooldown)
    end
    if n.savedLighting then
        local L = game:GetService("Lighting")
        for k, val in n.savedLighting do
            pcall(function()
                (L :: any)[k] = val
            end)
        end
        n.savedLighting = nil
    end
end
function M.start(world, state, players, spawn, say)
    local count = 0
    for _ in players do
        count += 1
    end
    local rules = Sala.rules(state:GetAttribute("Nivel") or 2, count)
    local n = {
        world = world,
        state = state,
        rules = rules,
        total = rules.total,
        done = 0,
        contacts = {},
        boxes = {},
        held = {},
        say = say,
        progress = 0,
        alarmTime = 0,
        boosted = {},
        nearMiss = {},
        dodgeCooldown = {},
        trail = nil,
    }
    local L = game:GetService("Lighting")
    n.savedLighting = {
        ClockTime = L.ClockTime,
        Brightness = L.Brightness,
        Ambient = L.Ambient,
        OutdoorAmbient = L.OutdoorAmbient,
        FogColor = L.FogColor,
        FogStart = L.FogStart,
        FogEnd = L.FogEnd,
    }
    L.ClockTime = 0
    L.Brightness = 0.1
    L.Ambient = Color3.fromHex("070810")
    L.OutdoorAmbient = Color3.fromHex("090b16")
    L.FogColor = Color3.fromHex("05060b")
    L.FogStart = 18
    L.FogEnd = 86
    attr(n, "Guardias", rules.guards)
    attr(n, "Total", n.total)
    attr(n, "Carga", 0)
    attr(n, "Apertura", 0)
    attr(n, "Faros", 0)
    Hide.spawn(n)
    n.gen = machine(n, power, "Generador")
    local pool = { { -65, -22, 61 }, { -44, 22, 74 } }
    local side = rng:NextNumber() < 0.5 and -1 or 1
    for i = 1, n.total do
        local list = pool[(i - 1) % 2 + 1]
        local v = V(39 * side, 0, table.remove(list, rng:NextInteger(1, #list)))
        n.boxes[v] = machine(n, v, "Fusible")
        side = -side
    end
    for j, v in { V(-30, 0, -60), V(30, 0, 60), V(40, 0, -30), V(-20, 0, 80), V(0, 0, -80) } do
        if j > rules.guards then
            break
        end
        spawn(v, 2.05 + 0.13 * j, j, 11)
    end
    return n
end
function M.tick(n, now, players, root, monsters, gate)
    local dt = math.clamp(now - (n.last or now), 0, 0.3)
    n.last = now
    for p, d in players do
        Hide.update(n, p, d, root(p))
    end
    for p, d in players do
        local r = root(p)
        if not r or d.out or d.won then
            n.nearMiss[p] = nil
            continue
        end
        local pos = flat(r.Position)
        local near = false
        if now > d.safe then
            for _, e in monsters do
                if not e.reserved and now > e.stun and (pos - e.pos).Magnitude <= 9.5 then
                    near = true
                    break
                end
            end
        end
        if near and not n.nearMiss[p] and now >= (n.dodgeCooldown[p] or 0) then
            n.nearMiss[p] = now
        end
        local started = n.nearMiss[p]
        if started and now - started >= 1.8 then
            n.nearMiss[p] = nil
            n.dodgeCooldown[p] = now + 10
            P.award(p, "Ciudad", "Esquive")
            n.state.Aviso:FireClient(p, "¡POR LOS PELOS!")
        end
    end
    if n.opens then
        if not n.open and now >= n.opens then
            n.open = true
            gate:PivotTo(C(0, 14, -102))
            attr(n, "Apertura", 0)
            for p, d in players do
                if not d.out and not d.won then
                    local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
                    if h and h.Health > 0 and not n.boosted[h] then
                        n.boosted[h] = 3
                        h.WalkSpeed += 3
                        task.delay(5, function()
                            if n.boosted and n.boosted[h] then
                                local delta = n.boosted[h]
                                n.boosted[h] = nil
                                if h.Parent then
                                    h.WalkSpeed = math.max(8, h.WalkSpeed - delta)
                                end
                            end
                        end)
                    end
                    n.state.Aviso:FireClient(p, "¡PORTÓN ABIERTO — CORRE AL NORTE!")
                end
            end
            if not n.trail then
                local trail = Instance.new("Folder")
                trail.Name = "GuiaPorton"
                trail.Parent = n.world
                n.trail = trail
                local fromPos = n.switch or V(0, 0, -80)
                local toPos = V(0, 0, -102)
                local steps = math.max(6, math.floor((toPos - fromPos).Magnitude / 5))
                for i = 1, steps do
                    local pos = fromPos:Lerp(toPos, i / steps)
                    local dot = Instance.new("Part")
                    dot.Name = "PuntoGuia"
                    dot.Shape = Enum.PartType.Ball
                    dot.Size = V(1.1, 1.1, 1.1)
                    dot.CFrame = C(pos.X, 0.75, pos.Z)
                    dot.Anchored = true
                    dot.CanCollide = false
                    dot.CanTouch = false
                    dot.CanQuery = false
                    dot.CastShadow = false
                    dot.Material = Enum.Material.Neon
                    dot.Color = Color3.fromHex("52ffb4")
                    dot.Parent = trail
                    if i % 2 == 1 then
                        A.light(dot, "52ffb4", 7, 1.1)
                    end
                end
            end
        end
        return
    end
    for p in n.held do
        if not players[p] or players[p].out or not root(p) or not p.Character:FindFirstChild("Batería") then
            M.drop(n, p)
        end
    end
    local operator = nil
    for p, d in players do
        local r = root(p)
        if not r or d.out or d.won then
            continue
        end
        local pos = flat(r.Position)
        if n.switch then
            if (pos - n.switch).Magnitude < 6.4 then
                operator = p
            end
        elseif n.held[p] then
            if (pos - power).Magnitude < 6.3 then
                n.done += 1
                n.held[p] = nil
                detach(p)
                P.award(p, "PuertaRoja", "Fusible")
                n.contacts[n.done].Color = Color3.fromHex("52ffb4")
                n.contacts[n.done].Material = Enum.Material.Neon
                attr(n, "Faros", n.done)
                n.alarm = power
                n.alarmTime = now + 2.4
                d.safe = math.max(d.safe, now + 2)
                p:SetAttribute("Escudo", d.safe)
                if n.done == n.total then
                    n.gen["Señal"]:Destroy()
                    n.switch = V(rng:NextNumber() < 0.5 and -35 or 35, 0, -80)
                    n.lever = machine(n, n.switch, "Palanca")
                end
            end
        else
            for v, box in n.boxes do
                if (pos - v).Magnitude < 5 then
                    box:Destroy()
                    n.boxes[v] = nil
                    n.held[p] = v
                    ring(n, monsters, v, now)
                    p:SetAttribute("Fusible", true)
                    if n.rules.shield > 0 then
                        d.safe = math.max(d.safe, now + n.rules.shield)
                        p:SetAttribute("Escudo", d.safe)
                    end
                    local cell =
                        A.kit(p.Character, r.CFrame)("Batería", 0, 0.1, 1.42, 1.29, 2.61, 0.75, "ffb331", "Neon")
                    cell.Massless = true
                    cell.Anchored = false
                    local joint = Instance.new("WeldConstraint")
                    joint.Parent = cell
                    joint.Part0 = r
                    joint.Part1 = cell
                    A.light(cell, "ff8235", 6, 0.75)
                    break
                end
            end
        end
    end
    if n.switch then
        n.progress = math.clamp(n.progress + dt * (operator and 1 or -0.36), 0, n.rules.charge)
        attr(n, "Carga", math.floor(100 * (n.progress / n.rules.charge)))
        if n.progress >= n.rules.charge then
            n.opens = now + n.rules.delay
            attr(n, "Apertura", n.opens)
            n.lever["Señal"]:Destroy()
            alarm(n, n.switch, now)
            n.say("¡Sonó la alarma! Sobreviví hasta que abra el portón.")
        end
    end
end
function M.guide(n, p, pos)
    if n.opens then
        return V(0, 0, -104), "ESCAPE"
    end
    if n.switch then
        return n.switch, "PALANCA"
    end
    if n.held[p] then
        return power, "ENERGÍA"
    end
    local best
    for v in n.boxes do
        if not best or (pos - v).Magnitude < (pos - best).Magnitude then
            best = v
        end
    end
    if best then
        return best, "FUSIBLE"
    end
    return power, "ENERGÍA"
end
function M.plan(n, e, grid, edges, now, players, root, line)
    local target, best, visible, who = nil, math.huge, false, nil
    local scent = false
    if e.bell and (n.opens or now >= e.untilBell or (e.pos - e.bell).Magnitude < 3.35) then
        if not e.tracking and e.memory == e.bell then
            e.memory = nil
        end
        e.bell = nil
        e.m:SetAttribute("Campana", nil)
    end
    -- La maleza corta la persecución. A pocos pasos pueden olfatearte.
    if e.tracking then
        local d = players[e.tracking]
        if not d or d.out or d.won or d.bush or now < d.safe then
            e.tracking = nil
            e.memory = nil
            e.runEnd = nil
        end
    end
    for p, d in players do
        local r = root(p)
        if not r or d.out or d.won or now < d.safe then
            continue
        end
        local v = flat(r.Position)
        if n.done > 0 and (v - power).Magnitude <= 14 then
            continue
        end
        local delta = v - e.pos
        local dist = delta.Magnitude
        if d.bush then
            if dist < n.rules.scent and line(e.pos, v) and dist - 16 < best then
                target = v
                who = p
                visible = false
                best = dist - 16
                scent = true
            end
            continue
        end
        local walk = flat(r.AssemblyLinearVelocity).Magnitude > 5
        local seen = (dist < 15 or dist < n.rules.vision and delta.Unit:Dot(e.dir) > 0.04) and line(e.pos, v)
        local hearing = dist < (walk and n.rules.hearing or 7)
        local score = dist + (seen and 0 or 15)
        if score < best and (seen or hearing) then
            best = score
            target = v
            visible = seen
            who = p
        end
    end
    local investigating = e.bell
        and not scent
        and (not target or (now < e.response and best > 12) or (not visible and best > 32))
    if e.callAt and not scent and best > 10 then
        investigating = true
        visible = false
        who = nil
        e.tracking = nil
        e.memory = e.callAt
        e.expiry = e.callUntil
    elseif investigating then
        who = nil
        visible = false
        e.tracking = nil
        e.memory = e.bell
        e.expiry = e.untilBell
    elseif target then
        e.tracking = who
        e.memory = target
        e.expiry = now + (visible and 3 or 1.65)
    elseif now < n.alarmTime and (n.opens or (e.pos - n.alarm).Magnitude < 39) then
        e.tracking = nil
        e.memory = n.alarm
        e.expiry = n.alarmTime
    elseif e.memory and (now > e.expiry or (e.pos - e.memory).Magnitude < 4) then
        e.tracking = nil
        e.memory = nil
    end
    local mode = (visible or scent) and "Caza" or e.memory and "Rastro" or "Ronda"
    if e.mode ~= mode then
        e.mode = mode
        e.m:SetAttribute("Conducta", mode)
    end
    if not visible or who ~= e.focus then
        e.focus = visible and who or nil
        e.focusAt = now
        e.runEnd = nil
    elseif now - e.focusAt > 1.15 and best < 39 and now >= (e.runAt or 0) then
        e.runEnd = now + 1.06
        e.runAt = now + (n.opens and 6.2 or 7.25)
    end
    local sprint = (visible and now < (e.runEnd or 0)) or scent
    if e.sprint ~= sprint then
        e.sprint = sprint
        e.m:SetAttribute("Carrera", sprint)
    end
    e.speed = scent and 13.5
        or sprint and n.rules.run
        or visible and (n.rules.base + (n.opens and 0.9 or 0))
        or investigating and 14.5
        or e.memory and 11.45
        or 9.1
    local goal = e.memory
    if not goal then
        if not e.wander or (e.wander - e.pos).Magnitude < 5 then
            e.wander = grid[rng:NextInteger(1, #grid)]
            if n.opens then
                e.wander = V(rng:NextInteger(-3, 3) * 10, 0, -70)
            end
        end
        goal = e.wander
    else
        e.wander = nil
    end
    if line(e.pos, goal) then
        e.dest = goal
        return
    end
    local function closestOpen(pos)
        local pick, radius = nil, math.huge
        for i, v in grid do
            local dist = (pos - v).Magnitude
            if dist < radius and dist < 23 and #edges[i] > 0 and line(pos, v) then
                pick = i
                radius = dist
            end
        end
        return pick or Path.nearest(grid, pos)
    end
    local from = closestOpen(e.pos)
    local to = closestOpen(goal)
    local step = Path.route(edges, from, { [to] = true })
    e.dest = line(e.pos, grid[step]) and grid[step] or grid[from]
end
return M
