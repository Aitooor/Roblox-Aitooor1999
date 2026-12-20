local hunter = require(script.Parent.Acecho)
local P = require(
    game:GetService("ServerScriptService")
        :WaitForChild("Games")
        :WaitForChild("EscapaPuebloTest")
        :WaitForChild("Modules").Progreso
)
local A = require(
    game:GetService("ServerScriptService")
        :WaitForChild("Games")
        :WaitForChild("EscapaPuebloTest")
        :WaitForChild("Modules").Arte
)
local C, R, V = CFrame.new, CFrame.Angles, Vector3.new
local function clock()
    return workspace:GetServerTimeNow()
end
local function slide(part, delta)
    local tw =
        game.TweenService:Create(part, TweenInfo.new(0.34, Enum.EasingStyle.Quad), { CFrame = part.CFrame * delta })
    tw:Play()
end
local function reward(rec)
    local cf = rec.cf * C(0, 4.35, 6.2)
    local b = A.kit(A.model(rec.model, "Hallazgo"), cf)
    for j = 1, 10 do
        local t = math.pi * j / 5
        b(
            "Oro",
            0.65 * math.cos(t),
            1.67 + 0.65 * math.sin(t),
            0,
            0.49,
            0.23,
            0.23,
            "ffd232",
            "Neon",
            R(0, 0, t + math.pi / 2)
        )
    end
    local stem = b("Vástago", 0, 0.08, 0, 0.24, 2.16, 0.28, "ffcb22", "Neon")
    for i = 0, 1 do
        b("Diente", 0.32, -0.86 + i * 0.48, 0, 0.72, 0.22, 0.28, "ffcb22", "Neon")
    end
    A.light(stem, "ffb332", 11, 1.4)
    game.Debris:AddItem(stem.Parent, 3)
end
local function prompt(rec, cf, which, name, action)
    local part = A.kit(rec.model, cf)("Punto", 0, 0, 0, 0.2, 0.2, 0.2, "ffffff")
    part.Transparency = 1
    local q = Instance.new("ProximityPrompt")
    q.Name = which
    q.ObjectText = rec.style
    q.ActionText = name
    q.MaxActivationDistance = 8.3
    q.RequiresLineOfSight = false
    q.HoldDuration = 0.25
    q:SetAttribute("Clave", name)
    q:SetAttribute("Tipo", rec.style)
    if which == "Ocultar" then
        q.KeyboardKeyCode = Enum.KeyCode.F
        q.GamepadKeyCode = Enum.KeyCode.ButtonY
        if rec.search then
            q.UIOffset = Vector2.new(0, -42)
        end
    elseif rec.hide then
        q.UIOffset = Vector2.new(0, 37)
    end
    q.Triggered:Connect(function(p)
        local ch = p.Character
        local r = ch and ch:FindFirstChild("HumanoidRootPart")
        if not r or not q.Enabled or (r.Position - cf.Position).Magnitude > 10 then
            return
        end
        local rel = rec.cf:PointToObjectSpace(r.Position)
        if rel.Z < 0.5 or math.abs(rel.X) > 10 then
            return
        end
        action(p, q, r)
    end)
    q.Parent = part
    return q
end
local function release(p, d, back)
    local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
    if d.hidden then
        if d.hidden.prompt.Parent then
            d.hidden.prompt.Enabled = true
        end
        if r and back then
            p.Character:PivotTo(d.hidden.cf * C(0, 3.6, 9.5) * R(0, math.pi, 0))
        end
        d.hidden = nil
        p:SetAttribute("Dentro", nil)
    end
    if r and d.lock then
        r.Anchored = false
    end
    d.lock = nil
    d.stuck = nil
    p:SetAttribute("Trampa", nil)
end
local function start(data, players, phase, goals, _say, gain)
    local rand = Random.new()
    local pools = { {}, {} }
    for id, rec in data.candidates do
        if id ~= 23 then
            table.insert(pools[id <= 25 and 1 or 2], rec)
        end
    end
    local function choose(pool, style)
        local opts = {}
        for _, v in pool do
            if v.style == style and not goals[v.id] then
                table.insert(opts, v)
            end
        end
        if #opts == 0 then
            for _, v in pool do
                if not goals[v.id] then
                    table.insert(opts, v)
                end
            end
        end
        if #opts > 0 then
            local rec = opts[rand:NextInteger(1, #opts)]
            goals[rec.id] = rec
        end
    end
    choose(pools[1], rand:NextInteger(1, 2) == 1 and "Armario" or "Cómoda")
    choose(pools[2], "Cómoda")
    choose(pools[2], "Armario")
    local spare = {}
    for id, rec in data.candidates do
        if not goals[id] then
            table.insert(spare, rec)
        end
    end
    for _ = 1, math.min(3, #spare) do
        table.remove(spare, rand:NextInteger(1, #spare)).relic = true
    end
    local function available(p)
        local d = players[p]
        return phase() == "Casa" and d and not d.lock and not d.won and not d.out
    end
    for _, rec in data.furniture do
        if rec.search then
            rec.look = prompt(rec, rec.loot, "Buscar", "Revisar", function(p, q)
                if not available(p) or rec.used then
                    return
                end
                rec.used = true
                q.Enabled = false

                if rec.style == "Cómoda" then
                    for _, part in rec.model:GetChildren() do
                        if part.Name == "Cajón" or part.Name == "Mover" then
                            slide(part, part.CFrame:ToObjectSpace(part.CFrame + rec.cf.ZVector * 1.27))
                        end
                    end
                    A.kit(rec.model, rec.cf)("Fondo", 0, 3.06, 4.24, 7.72, 0.19, 1.46, "332030", "Wood")
                else
                    for _, part in rec.model:GetChildren() do
                        if part:IsA("BasePart") then
                            local v = rec.cf:PointToObjectSpace(part.Position)
                            if v.Z >= 4.47 and v.Z < 4.97 and v.Y > 1 and v.Y < 10.7 then
                                slide(
                                    part,
                                    part.CFrame:ToObjectSpace(part.CFrame + rec.cf.XVector * math.sign(v.X) * 1.1)
                                )
                            end
                        end
                    end
                end
                p:SetAttribute("Ruido", clock())
                if goals[rec.id] then
                    goals[rec.id] = nil
                    reward(rec)
                    gain(p)
                else
                    local find = A.model(rec.model, "Hallazgo")
                    local b = A.kit(find, rec.cf * C(0, 4.44, 5.41))
                    if rec.relic then
                        local n = (p:GetAttribute("Reliquias") or 0) + 1
                        p:SetAttribute("Reliquias", n)
                        b("Marco", 0, 0, 0, 2.35, 2.74, 0.16, "dba663", "Wood", R(0, 0, 0.1))
                        b("Retrato", 0, 0, 0.14, 2.02, 2.45, 0.16, "2b2236", "Fabric", R(0, 0, 0.1))
                        A.face(b, "Silueta", 0, 0.02, 0.29, 0.73, 0.14, "b8a194")
                        for _, x in { -0.25, 0.25 } do
                            A.face(b, "Ojo", x, 0.17, 0.4, 0.092, 0.08, "ff3c25", "Neon")
                        end
                        P.award(p, "PuertaRoja", "Retrato")
                        game.ReplicatedStorage.Partida.Aviso:FireClient(p, "Retratos perdidos  %s / 3", n)
                    else
                        for j = -1, 1 do
                            A.face(b, "Monedas", j * 0.96, 0.36 * (1 - math.abs(j)), 0, 0.53, 0.18, "ffbe34", "Neon")
                        end
                        P.award(p, "PuertaRoja", "Cajon")
                    end
                    game.Debris:AddItem(find, 2.3)
                end
            end)
        end
        if rec.hide then
            local bed = rec.style == "Cama"
            rec.prompt = prompt(
                rec,
                rec.cf * C(0, bed and 2 or 6, bed and 7.1 or 5.4),
                "Ocultar",
                "Esconderse",
                function(p, q, r)
                    if not available(p) then
                        return
                    end
                    local now = clock()
                    if
                        not bed
                        and now > players[p].safe
                        and hunter.spotted(V(r.Position.X, rec.cf.Position.Y, r.Position.Z), now)
                    then
                        p:SetAttribute("Ruido", now)
                        p:SetAttribute("Peligro", true)
                        return
                    end
                    q.Enabled = false
                    local d = players[p]
                    d.hidden = rec
                    d.lock = true
                    r.Anchored = true
                    r.CFrame = rec.hide * R(0, math.pi, 0)
                    p:SetAttribute("Peligro", false)
                    p:SetAttribute(
                        "Dentro",
                        rec.cf * C(0, bed and 1.65 or 6.65, bed and 7.24 or 5.18) * R(0, math.pi, 0)
                    )
                end
            )
        end
    end
end
local function step(data, p, d, r, now)
    if d.stuck and now >= d.stuck then
        release(p, d, false)
    end
    if d.lock then
        return
    end
    for i, m in data.coins do
        if (r.Position - m:GetPivot().Position).Magnitude < 4.65 then
            data.coins[i] = nil
            m:Destroy()
            P.award(p, "PuertaRoja", "Moneda")
        end
    end
    local function alert(pos, kind)
        p:SetAttribute("Ruido", now)
        data.alarm = { at = pos, expires = now + 8 }
        game.ReplicatedStorage.Partida.Susto:FireAllClients(kind, pos)
    end
    for _, hole in data.weak do
        local pos = hole:GetPivot().Position
        local v = r.Position - pos
        if
            not hole:GetAttribute("Roto")
            and math.abs(v.X) < 3.49
            and math.abs(v.Z) < 3.49
            and v.Y > 0
            and v.Y < 4.55
        then
            hole:SetAttribute("Roto", true)
            alert(pos, "Quiebre")
            for _, part in hole:GetChildren() do
                part.CanCollide = false
                local rot = part.Position.X > pos.X and 1 or -1
                game.TweenService
                    :Create(
                        part,
                        TweenInfo.new(0.57, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
                        { CFrame = (part.CFrame * CFrame.Angles(rot * 0.84, 0, 0.81)) - V(0, 15, 0), Transparency = 1 }
                    )
                    :Play()
            end
            r.AssemblyLinearVelocity = V(0, -19, 0)
            break
        end
    end
    for _, m in data.traps do
        if now < (d.nextTrap or 0) then
            break
        end
        local cf = m:GetPivot()
        local v = cf:PointToObjectSpace(r.Position)
        local wire = m.Name == "Alarma"
        local hit = wire and math.abs(v.X) < 3.88 and math.abs(v.Z) < 1.09
            or not wire and Vector3.new(v.X, 0, v.Z).Magnitude < 2.04
        if hit and not m:GetAttribute("Cerrada") and v.Y < 4.4 and v.Y > 0 then
            m:SetAttribute("Cerrada", true)
            alert(cf.Position, wire and "CampanaAlarma" or "Cepo")
            d.nextTrap = now + 3.1
            if wire then
                m.Cable.Transparency = 0.85
                task.delay(7, function()
                    if m.Parent then
                        m.Cable.Transparency = 0
                        m:SetAttribute("Cerrada", nil)
                    end
                end)
            else
                for _, part in m:GetChildren() do
                    if part.Name == "Diente" then
                        local initialPose = part.CFrame
                        local rel = part.Position - cf.Position
                        game.TweenService
                            :Create(
                                part,
                                TweenInfo.new(0.11),
                                { CFrame = (initialPose + V(-rel.X * 0.47, 0.71, -rel.Z * 0.47)) * R(0.6, 0, 0) }
                            )
                            :Play()
                        task.delay(1.69, function()
                            if part.Parent then
                                game.TweenService:Create(part, TweenInfo.new(0.29), { CFrame = initialPose }):Play()
                            end
                        end)
                    end
                end
                task.delay(5, function()
                    if m.Parent then
                        m:SetAttribute("Cerrada", nil)
                    end
                end)
                d.lock = true
                d.stuck = now + 1.72
                r.Anchored = true
                p:SetAttribute("Trampa", true)
            end
            break
        end
    end
end
return { start = start, release = release, step = step }
