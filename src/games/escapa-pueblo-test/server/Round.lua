-- Migrated verbatim from ServerScriptService.Ronda into GameFramework.
local Round = {}

function Round.start(apis)
    local fwPhases = apis and apis.MatchPhases or nil
    local fwTimers = apis and apis.Timers or nil
    local fwEconomy = apis and apis.Economy or nil
    local fwProgress = apis and apis.Progress or nil
    local ChaseMath = require(
        game:GetService("ReplicatedStorage")
            :WaitForChild("Framework")
            :WaitForChild("Capability")
            :WaitForChild("StalkerAI")
            :WaitForChild("ChaseMath")
    )
    local StealthMath = require(
        game:GetService("ReplicatedStorage")
            :WaitForChild("Framework")
            :WaitForChild("Capability")
            :WaitForChild("HidingSpots")
            :WaitForChild("StealthMath")
    )

    -- En este pueblo | Control de la partida en el servidor.
    local Players = game:GetService("Players")
    local Physics = game:GetService("PhysicsService")
    local SS = game.ServerStorage
    local RS = game.ReplicatedStorage
    local Run = game:GetService("RunService")
    pcall(function()
        Physics:RegisterCollisionGroup("MenuFantasma")
        Physics:CollisionGroupSetCollidable("MenuFantasma", "Default", false)
        Physics:CollisionGroupSetCollidable("MenuFantasma", "MenuFantasma", false)
    end)
    local A = require(
        game:GetService("ServerScriptService")
            :WaitForChild("Games")
            :WaitForChild("EscapaPuebloTest")
            :WaitForChild("Modules").Arte
    )
    local Vigia = require(RS:WaitForChild("Games"):WaitForChild("EscapaPuebloTest"):WaitForChild("Vigia"))
    local nightMonster = "Cosechador"
    local lastDoor = "PuertaRoja"
    local replayVotes = {}
    local startCiudadReplay = nil
    local Path = require(
        game:GetService("ServerScriptService")
            :WaitForChild("Games")
            :WaitForChild("EscapaPuebloTest")
            :WaitForChild("Modules").Rutas
    )
    local house = require(
        game:GetService("ServerScriptService")
            :WaitForChild("Games")
            :WaitForChild("EscapaPuebloTest")
            :WaitForChild("Modules").Casa
    )
    local V, C = Vector3.new, CFrame.new
    local town = workspace:WaitForChild("Pueblo")
    local gate = town["Portón"]
    local border = require(
        game:GetService("ServerScriptService")
            :WaitForChild("Games")
            :WaitForChild("EscapaPuebloTest")
            :WaitForChild("Modules").Perimetro
    )
    local gateBlock = border.build()
    local fair = town:WaitForChild("Feria")
    local backstage = Instance.new("Folder")
    backstage.Parent = SS
    backstage.Name = "DecoradoPlaza"
    local generation = 0
    local state = Instance.new("Folder")
    state.Name = "Partida"
    local mode = "PuertaRoja"
    state:SetAttribute("Modo", mode)
    local event = Instance.new("RemoteEvent")
    event.Parent = state
    event.Name = "Aviso"
    local noise = Instance.new("RemoteEvent")
    noise.Parent = state
    noise.Name = "Susto"
    local join = Instance.new("RemoteEvent")
    join.Parent = state
    join.Name = "Jugar"
    local world = Instance.new("Folder")
    world.Parent = workspace
    world.Name = "Ronda"
    local rng = Random.new()
    local phase, deadline, round, door = "Plaza", 0, 0, nil
    local players, monsters, goals, doors = {}, {}, {}, {}
    local replayEvent = Instance.new("RemoteEvent")
    replayEvent.Parent = state
    replayEvent.Name = "Continuar"
    replayEvent.OnServerEvent:Connect(function(p, choice)
        if phase ~= "Final" then
            return
        end
        local d = players[p]
        if not d then
            return
        end
        if choice == "replay" then
            replayVotes[p] = true
            p:SetAttribute("QuiereSeguir", true)
        elseif choice == "plaza" then
            replayVotes[p] = false
            p:SetAttribute("QuiereSeguir", false)
        end
    end)
    local Sala = require(
        game:GetService("ServerScriptService")
            :WaitForChild("Games")
            :WaitForChild("EscapaPuebloTest")
            :WaitForChild("Modules").Sala
    )
    local waiting = {}
    local level = 2
    local grid, edges = {}, {}
    local KeyDrops = require(script.Parent.Modules.KeyDrops)
    local carried, drops = {}, {}
    local keyCount = 0
    local lastKeyAt = 0
    local hintHighlight = nil
    local hintGoalId = nil
    local hintExpires = 0
    local now = 0
    local function clearHint()
        if hintHighlight then
            hintHighlight:Destroy()
            hintHighlight = nil
        end
        hintGoalId = nil
        hintExpires = 0
    end
    local function clock()
        return workspace:GetServerTimeNow()
    end
    local function attr(k, v)
        state:SetAttribute(k, v)
    end
    local function say(t, arg)
        for p in players do
            event:FireClient(p, t, arg)
        end
    end
    local function flat(v)
        return V(v.X, 0, v.Z)
    end
    local function root(p)
        local ch = p.Character
        local h = ch and ch:FindFirstChildOfClass("Humanoid")
        return h and h.Health > 0 and ch:FindFirstChild("HumanoidRootPart")
    end
    local Midnight = require(
        game:GetService("ServerScriptService")
            :WaitForChild("Games")
            :WaitForChild("EscapaPuebloTest")
            :WaitForChild("Modules").Medianoche
    )
    local P = require(
        game:GetService("ServerScriptService")
            :WaitForChild("Games")
            :WaitForChild("EscapaPuebloTest")
            :WaitForChild("Modules").Progreso
    )
    local chase
    local Stalk = require(
        game:GetService("ServerScriptService")
            :WaitForChild("Games")
            :WaitForChild("EscapaPuebloTest")
            :WaitForChild("Modules").Acecho
    )
    local red = town.Casas["Casa 3"].Entrada
    local nextCellar = true
    local Secrets = require(
        game:GetService("ServerScriptService")
            :WaitForChild("Games")
            :WaitForChild("EscapaPuebloTest")
            :WaitForChild("Modules").Secretos
    )
    local inside = nil
    local exitHide = Instance.new("RemoteEvent")
    exitHide.Parent = state
    exitHide.Name = "Salir"
    local rescue = Instance.new("RemoteEvent")
    rescue.Parent = state
    rescue.Name = "Regresar"
    local function foot(r)
        if phase ~= "Casa" then
            return flat(r.Position)
        end
        local pos = r.Position
        if math.abs(pos.X - 360) > 55 and math.abs(pos.Z) < 21 then
            local low = state:GetAttribute("Sotano") and -20 or 0
            return V(pos.X, low + 10 - pos.Z * 10 / 21, pos.Z)
        end
        -- Los muebles altos pertenecen al piso que los sostiene.
        local low = state:GetAttribute("Sotano") and -20 or 0
        local floor = math.clamp(math.floor((pos.Y + 0.1) / 20) * 20, low, low + 20)
        return V(pos.X, floor, pos.Z)
    end
    local function line(a, b, street)
        local diff = b - a
        if street or phase ~= "Casa" then
            a = flat(a)
            diff = flat(diff)
        end
        if diff.Magnitude < 0.1 then
            return true
        end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Include
        params.FilterDescendantsInstances = { not street and phase == "Casa" and workspace.Laberinto or town }
        params.RespectCanCollide = true
        return not workspace:Raycast(a + V(0, 3.75, 0), diff, params)
    end
    local benches = {}
    local benchCooldown = {}
    for _, seat in town.Festival:GetChildren() do
        if seat:IsA("Seat") and seat.Name == "Banco" then
            table.insert(benches, seat)
            seat.Disabled = true
            seat.CanTouch = false
            seat.Sentarse.MaxActivationDistance = 7
            seat.Sentarse.RequiresLineOfSight = false
            seat.Sentarse.Triggered:Connect(function(p)
                local d = players[p]
                local r = root(p)
                local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
                if phase ~= "Plaza" or not d or d.out or not r or not h then
                    return
                end
                if (benchCooldown[p] or 0) > clock() then
                    return
                end
                if seat.Occupant == h then
                    local joint = seat:FindFirstChild("SeatWeld")
                    if joint then
                        joint:Destroy()
                    end
                    h.Sit = false
                    local outPos = seat.Position + seat.CFrame.LookVector * 2.2 + V(0, 2.4, 0)
                    r.AssemblyLinearVelocity = V(0, 0, 0)
                    r.CFrame = C.new(outPos, outPos + seat.CFrame.LookVector)
                    benchCooldown[p] = clock() + 0.4
                    return
                end
                if seat.Occupant or (r.Position - seat.Position).Magnitude > 8 then
                    return
                end
                if not h.Sit then
                    seat:Sit(h)
                    benchCooldown[p] = clock() + 0.35
                end
            end)
        end
    end
    local function stage(name, seconds)
        for _, seat in benches do
            if name ~= "Plaza" then
                local joint = seat:FindFirstChild("SeatWeld")
                if joint then
                    joint:Destroy()
                end
            end
            seat.Disabled = true
            seat.CanTouch = false
            seat.Sentarse.Enabled = name == "Plaza"
        end
        -- Retirar el modelo completo antes de anunciar la fase y ubicar al grupo.
        local parent = (name == "Plaza" or name == "Grupo") and town or backstage
        if fair.Parent ~= parent then
            fair.Parent = parent
        end
        phase = name
        deadline = seconds and clock() + seconds or 0
        if fwPhases then
            fwPhases.setPhase(name, seconds, deadline > 0 and deadline - seconds or clock())
        end
        if fwTimers and seconds and seconds > 0 then
            fwTimers.start(seconds)
        end
        attr("Fin", deadline)
        attr("Fase", name)
    end
    local function loseKeys(p)
        local n = carried[p]
        if not n or phase ~= "Casa" or not inside then
            return
        end
        local d = players[p]
        local drop = KeyDrops.place(world, grid, d and d.lastFoot or grid[23], n, inside.skip)
        drops[drop] = true
        carried[p] = nil
        keyCount -= n
        attr("Llaves", keyCount)
    end
    local function clear()
        clearHint()
        lastKeyAt = 0
        carried = {}
        drops = {}
        generation += 1
        if chase then
            Midnight.close(chase, players)
            chase = nil
        end
        inside = nil
        world:ClearAllChildren()
        monsters = {}
        goals = {}
    end
    local function place(p, d, avoid)
        d.street = nil
        d.returnPoint = nil
        d.bush = nil
        p:SetAttribute("Arbusto", nil)
        Secrets.release(p, d, false)
        d.out = false
        p:SetAttribute("Fuera", false)
        local r = root(p)
        if not r then
            return
        end
        local h = p.Character:FindFirstChildOfClass("Humanoid")
        local height = h.HipHeight + r.Size.Y / 2
        if h.RigType == Enum.HumanoidRigType.R6 then
            height += 2
        end
        local offset = V(rng:NextNumber(-2.6, 2.6), math.clamp(height + 0.58, 2.5, 9), rng:NextNumber(-1.5, 1.5))
        local pos, dir = V(0, 0.3, 32), V(-1, 0, -0.18).Unit
        if d.won then
            pos = V(0, 0, -112)
            dir = V(0, 0, -1)
        elseif waiting[p] then
            pos = V(0, 0.3, 32)
        elseif phase == "Casa" then
            pos = grid[23]
            dir = V(0, 0, -1)
        elseif phase == "Noche" then
            local use = door
            if avoid then
                local max = -1
                for _, candidate in doors do
                    local distance = math.huge
                    for _, monster in monsters do
                        distance = math.min(distance, (flat(candidate.Position) - monster.pos).Magnitude)
                    end
                    if distance > max then
                        use = candidate
                        max = distance
                    end
                end
            end
            pos = flat(use.Position)
            dir = V(-math.sign(pos.X), 0, 0)
            pos += dir * 11
        end
        r.Anchored = false
        r.AssemblyLinearVelocity = V(0, 0, 0)
        r.AssemblyAngularVelocity = V(0, 0, 0)
        p.Character:PivotTo(CFrame.lookAt(pos + offset, pos + offset + dir))
        d.safe = clock() + (phase == "Casa" and 9 or phase == "Noche" and 5 or 3.2)
        d.cool = 0
        d.lastFoot = nil
        d.lastHandle = nil
        p:SetAttribute("Entrada", pos + offset)
        p:SetAttribute("Ruido", nil)
        p:SetAttribute("Peligro", false)
        p:SetAttribute("Escudo", d.safe)
        p:SetAttribute("Guia", nil)
        p:SetAttribute("GuiaTipo", nil)
    end
    exitHide.OnServerEvent:Connect(function(p)
        local d = players[p]
        if d and d.hidden then
            Secrets.release(p, d, true)
            d.safe = clock() + 1.4
        end
    end)
    local function setMenuLock(ch, locked)
        if not ch then
            return
        end
        local r = ch:FindFirstChild("HumanoidRootPart")
        if r and r:IsA("BasePart") then
            r.Anchored = locked
            if locked then
                r.AssemblyLinearVelocity = V(0, 0, 0)
                r.AssemblyAngularVelocity = V(0, 0, 0)
            end
        end
        local group = locked and "MenuFantasma" or "Default"
        for _, part in ch:GetDescendants() do
            if part:IsA("BasePart") then
                part.CollisionGroup = group
            end
        end
    end
    rescue.OnServerEvent:Connect(function(p, act)
        local d = players[p]
        if not d or not d.out then
            return
        end
        if act == "Menu" then
            Secrets.release(p, d, false)
            players[p] = nil
            p:SetAttribute("Activo", false)
            p:SetAttribute("Fuera", false)
            local r = root(p)
            if r then
                r.CFrame = C(0, 4, 38)
            end
            setMenuLock(p.Character, true)
        end
    end)
    local function allPlace()
        for p, d in players do
            if phase ~= "Noche" or not d.out then
                place(p, d)
            end
        end
    end
    local function setup(p)
        if p:FindFirstChild("leaderstats") then
            return
        end
        p.RespawnLocation = town.Inicio
        p:SetAttribute("Monedas", 0)
        local f = Instance.new("Folder")
        f.Parent = p
        f.Name = "leaderstats"
        for _, n in { "Escapes", "Secretos", "Ganadas" } do
            local val = Instance.new("IntValue")
            val.Parent = f
            val.Name = n
        end
        local function ready(ch)
            local h = ch:WaitForChild("Humanoid", 15)
            local r = ch:WaitForChild("HumanoidRootPart", 15)
            if not h or not r or p.Character ~= ch then
                return
            end
            Run.Heartbeat:Wait()
            if p.Character ~= ch then
                return
            end
            h.Died:Connect(function()
                if p.Character == ch then
                    loseKeys(p)
                end
            end)
            if ch:GetAttribute("SkinR15Swap") then
                ch:SetAttribute("Listo", true)
                return
            end
            local d = players[p] or waiting[p]
            if d and not d.out then
                place(p, d)
            elseif not d then
                r.AssemblyLinearVelocity = V(0, 0, 0)
                r.AssemblyAngularVelocity = V(0, 0, 0)
                ch:PivotTo(C(0, 4, 32))
                setMenuLock(ch, true)
            end
            ch:SetAttribute("Listo", true)
        end
        p.CharacterRemoving:Connect(function()
            if p:GetAttribute("CambiandoSkin") == true then
                return
            end
            loseKeys(p)
        end)
        p.CharacterAdded:Connect(ready)
        if p.Character then
            task.spawn(ready, p.Character)
        end
    end
    Players.PlayerAdded:Connect(setup)
    for _, p in Players:GetPlayers() do
        setup(p)
    end
    Players.PlayerRemoving:Connect(function(p)
        loseKeys(p)
        waiting[p] = nil
        if players[p] then
            Secrets.release(p, players[p], false)
        end
        players[p] = nil
    end)
    join.OnServerEvent:Connect(function(p)
        if p:GetAttribute("EnCiudad") then
            return
        end
        if
            players[p]
            or waiting[p]
            or not p:GetAttribute("Perfil")
            or not root(p)
            or not p.Character:GetAttribute("Listo")
        then
            return
        end
        if p.Presence ~= Enum.PlayerPresence.Connected then
            return
        end
        local d = { won = false, safe = 0, cool = 0 }
        if phase == "Plaza" or phase == "Grupo" then
            players[p] = d
        else
            waiting[p] = d
            p:SetAttribute("EnEspera", true)
        end
        setMenuLock(p.Character, false)
        place(p, d)
        p:SetAttribute("Activo", true)
    end)
    local function beginVote(p, part)
        if phase ~= "Plaza" or part ~= red or not players[p] then
            return
        end
        local r = root(p)
        if not r or r.Position.Y > 7 or (r.Position - part.Position).Magnitude > 11 then
            return
        end
        door = part
        attr("Casa", door.Parent.Name)
        red.Acceder.Enabled = false
        stage("Grupo", 9)
        Sala.poll(players, root, red.Position, state)
    end
    local vote = Instance.new("RemoteEvent")
    vote.Parent = state
    vote.Name = "Votar"
    vote.OnServerEvent:Connect(function(p, id)
        local d = players[p]
        local r = root(p)
        if phase ~= "Grupo" or not d or not r or not d.queued or not Sala.inside(r.Position, red.Position) then
            return
        end
        if id ~= 1 and id ~= 2 and id ~= 3 then
            return
        end
        if clock() < (d.nextVote or 0) then
            return
        end
        d.nextVote = clock() + 0.2
        d.vote = id
        p:SetAttribute("Voto", id)
    end)
    local function closeQueue(commit)
        for p, d in players do
            if commit and not d.queued then
                waiting[p] = d
                players[p] = nil
                p:SetAttribute("EnEspera", true)
                p:SetAttribute("Guia", nil)
                p:SetAttribute("GuiaTipo", nil)
                p:SetAttribute("Escudo", 0)
            end
            d.queued = nil
            d.vote = nil
            p:SetAttribute("EnPuerta", nil)
            p:SetAttribute("Voto", nil)
        end
    end
    for _, m in town.Casas:GetChildren() do
        local part = m.Entrada
        table.insert(doors, part)
        if part ~= red then
            continue
        end
        local prompt = Instance.new("ProximityPrompt")
        prompt.Parent = part
        prompt.Name = "Acceder"
        prompt.ActionText = "Entrar en grupo"
        prompt.ObjectText = m.Name
        prompt.HoldDuration = 0.25
        prompt.RequiresLineOfSight = false
        prompt.MaxActivationDistance = 9
        prompt.Triggered:Connect(function(p)
            beginVote(p, part)
        end)
    end
    local function spawnEnemy(v, s, n, speed)
        if nightMonster == "Vigia" then
            local draw, m = Vigia(world)
            m.Name = "El Vigía " .. n
            local anchor = Instance.new("Part")
            anchor.Name = "Ruta"
            anchor.Size = V(0.1, 0.1, 0.1)
            anchor.Anchored = true
            anchor.CanCollide = false
            anchor.CanTouch = false
            anchor.CanQuery = false
            anchor.Transparency = 1
            anchor.CFrame = C(v)
            anchor.Parent = m
            m:SetAttribute("Escala", s)
            m:SetAttribute("Enemigo", true)
            local phaseSeed = math.random() * 6
            draw(C(v), phaseSeed)
            table.insert(monsters, {
                m = m,
                pos = v,
                speed = speed,
                scale = s,
                dir = V(0, 0, 1),
                stun = clock() + 2,
                idx = n,
                draw = draw,
                phase = phaseSeed,
            })
            return
        end
        local m = A.figura(nil, C(v), s, false, n)
        m.Name = "El Cosechador " .. n
        A.light(m.Saco, "ff653b", 11, 1.45)
        local anchor = A.kit(m, C(v))("Ruta", 0, 0, 0, 0.1, 0.1, 0.1, "ffffff")
        anchor.Transparency = 1
        m:SetAttribute("Escala", s)
        m:SetAttribute("Enemigo", true)
        m.Parent = world
        table.insert(
            monsters,
            { m = m, pos = v, speed = speed, scale = s, dir = V(0, 0, 1), stun = clock() + 2, idx = n }
        )
    end
    local function startHouse()
        nightMonster = "Cosechador"
        attr("Monstruo", nightMonster)
        lastDoor = "PuertaRoja"
        attr("UltimaPuerta", lastDoor)
        clear()
        round += 1
        if fwPhases then
            fwPhases.advanceRound()
        end
        attr("Ronda", round)
        keyCount = 0
        attr("Llaves", 0)
        attr("Faros", 0)
        local cellar = nextCellar
        nextCellar = not cellar
        attr("Sotano", cellar)
        grid, edges, inside = house(rng:NextInteger(1, 999999), cellar)
        for p in players do
            p:SetAttribute("Reliquias", 0)
        end
        Secrets.start(
            inside,
            players,
            function()
                return phase
            end,
            goals,
            say,
            function(p)
                carried[p] = (carried[p] or 0) + 1
                keyCount += 1
                attr("Llaves", keyCount)
                p.leaderstats.Secretos.Value += 1
                P.award(p, mode, "Llave")
                lastKeyAt = clock()
                clearHint()
                if keyCount < 3 then
                    say(string.format("🔑 %s encontró la llave %s/3", p.DisplayName, tostring(keyCount)))
                else
                    say("🔑 ¡3/3 LLAVES! ¡CORRÉ A LA SALIDA!")
                end
            end
        )
        local starts = {}
        for _, id in { 27, 29, 32, 33, 34, 37, 38, 39 } do
            if #edges[id] > 1 and not inside.skip[id] then
                table.insert(starts, id)
            end
        end
        local start = #starts > 0 and starts[rng:NextInteger(1, #starts)] or 28
        spawnEnemy(grid[start], 2.09, 1, 12.35 + math.min(round - 1, 4) * 0.38)
        monsters[1].stun = clock() + 6
        stage("Casa", level == 1 and 340 or level == 2 and 290 or 260)
        lastKeyAt = clock()
        allPlace()
    end
    local function night()
        clear()
        grid, edges = Path.street(function(a, b)
            return line(a, b, true)
        end)
        chase = Midnight.start(world, state, players, spawnEnemy, say)
        stage("Noche", (level == 1 and 190 or level == 2 and 158 or 134) + chase.total * 20)
        allPlace()
        say("Escondete en los arbustos para evitar a los monstruos.")
    end
    local function reset()
        if phase == "Casa" or phase == "Noche" then
            for p, d in players do
                if not d.won then
                    P.resetStreak(p)
                end
            end
        end
        nightMonster = "Cosechador"
        attr("Monstruo", nightMonster)
        table.clear(replayVotes)
        closeQueue(false)
        for p, d in waiting do
            players[p] = d
            p:SetAttribute("EnEspera", nil)
        end
        table.clear(waiting)
        level = 2
        attr("Nivel", level)
        attr("Grupo", 0)
        clear()
        attr("Llaves", 0)
        attr("Faros", 0)
        stage("Plaza")
        gateBlock.CanCollide = true
        gate:PivotTo(C(0, 0, -102))
        red.Acceder.Enabled = true
        for p, d in players do
            d.won = false
            p:SetAttribute("Gano", false)
            p:SetAttribute("Peligro", false)
            p:SetAttribute("QuiereSeguir", nil)
        end
        allPlace()
    end
    local prize = require(
        game:GetService("ReplicatedStorage"):WaitForChild("Games"):WaitForChild("EscapaPuebloTest").Catalogo
    ).modos[mode].premios.Escape
    local coinsForEscape, xpForEscape, spinsForEscape = prize.monedas, prize.xp, prize.giros
    attr("PremioMonedas", coinsForEscape)
    attr("PremioXP", xpForEscape)
    attr("PremioGiros", spinsForEscape)
    local function win(p, d)
        if d.won then
            return
        end
        d.won = true
        p:SetAttribute("Gano", true)
        p:SetAttribute("Peligro", false)
        P.award(p, mode, "Escape")
        place(p, d)
        say("¡%s escapó del pueblo!", p.DisplayName)
    end
    local function collect(_p, pos)
        if phase == "Casa" then
            if
                keyCount == 3
                and math.abs(pos.Y) < 3
                and (pos - flat(workspace.Laberinto.Salida.Position)).Magnitude < 7.4
            then
                night()
                return true
            end
        end
        return false
    end
    local function guide(p, pos)
        if not p:GetAttribute("Pase") or phase == "Plaza" then
            if p:GetAttribute("Guia") then
                p:SetAttribute("Guia", nil)
            end
            if p:GetAttribute("GuiaTipo") then
                p:SetAttribute("GuiaTipo", nil)
            end
            return
        end
        local dest, kind
        if phase == "Casa" then
            local id = Path.nearest(grid, pos)
            local targets = table.clone(goals)
            for bundle in drops do
                targets[Path.nearest(grid, bundle.pos)] = { loot = C(bundle.pos + V(0, 3, 0)) }
            end
            local step = Path.route(edges, id, keyCount < 3 and targets or { [3] = true })
            if id == 3 and keyCount == 3 then
                dest = flat(workspace.Laberinto.Salida.Position)
            elseif targets[id] then
                dest = targets[id].loot.Position - V(0, 3, 0)
            else
                dest = grid[step]
            end
            kind = keyCount < 3 and "LLAVE" or "SALIDA"
        elseif phase == "Noche" then
            dest, kind = Midnight.guide(chase, p, pos)
        end
        p:SetAttribute("Guia", dest)
        p:SetAttribute("GuiaTipo", kind)
    end
    local sounds =
        require(game:GetService("ReplicatedStorage"):WaitForChild("Games"):WaitForChild("EscapaPuebloTest").Ruidos)
    local emote = Instance.new("RemoteEvent")
    emote.Parent = state
    emote.Name = "Emote"
    emote.OnServerEvent:Connect(function(p, act, id)
        local d = players[p]
        local r = root(p)
        if not d or not r or d.out or d.hidden or d.won or d.lock or not p:GetAttribute("Perfil") then
            return
        end
        if type(id) ~= "number" or id % 1 ~= 0 then
            return
        end
        local item = sounds.items[id]
        local time = clock()
        if not item or time < (d.emoteRequest or 0) then
            return
        end
        d.emoteRequest = time + 0.22
        if act == "Comprar" then
            if phase ~= "Plaza" or sounds.owned(p, item) then
                return
            end
            if P.pay(p, item.cost, state) then
                p:SetAttribute(item.flag, true)
            end
            return
        end
        if act ~= "Usar" or not sounds.owned(p, item) or time < (p:GetAttribute("ProximoEmote") or 0) then
            return
        end
        if phase ~= "Plaza" and phase ~= "Casa" and phase ~= "Noche" then
            return
        end
        local at = foot(r)
        p:SetAttribute("ProximoEmote", time + (phase == "Plaza" and 3.5 or sounds.cooldown))
        emote:FireAllClients(p, id, at)
        if phase == "Plaza" then
            return
        end
        local best, chosen = math.huge, nil
        for _, e in monsters do
            local dist = (at - e.pos).Magnitude
            if not e.reserved and dist < best then
                best = dist
                chosen = e
            end
        end
        if chosen then
            chosen.callAt = at
            chosen.callUntil = ChaseMath.lureExpiry(time, best, 13)
            chosen.m:SetAttribute("Reclamo", at)
        end
    end)
    local function brains(e)
        if phase ~= "Casa" and phase ~= "Noche" then
            return
        end
        if e.callAt and ChaseMath.shouldClearLure(now, e.callUntil, (e.callAt - e.pos).Magnitude, 3.6) then
            e.callAt = nil
            e.m:SetAttribute("Reclamo", nil)
        end
        if phase == "Casa" then
            Stalk.plan(e, grid, edges, now, players, root, foot, line, inside.alarm, level)
            return
        end
        Midnight.plan(chase, e, grid, edges, now, players, root, line)
    end
    local function handle(p, d)
        if p:GetAttribute("EnCeredy") then
            return
        end
        local r = root(p)
        if not r or d.won or d.out or d.hidden then
            return
        end
        if
            r.Position.Y < -33
            or (phase == "Plaza" and (r.Position.Y > 35 or r.Position.Y < -3))
            or (phase == "Casa" and r.Position.X < 230)
        then
            place(p, d, true)
            return
        end
        if phase == "Casa" then
            Secrets.step(inside, p, d, r, now)
        end
        local pos = foot(r)
        if phase == "Plaza" then
            if (flat(red.Position) - pos).Magnitude < 4.4 then
                beginVote(p, red)
            end
        elseif phase == "Noche" then
            for _, part in doors do
                if
                    StealthMath.canTriggerSafeSpot(now, d.cool, (flat(part.Parent.Silla.Position) - pos).Magnitude, 3.6)
                then
                    d.cool = now + 23
                    d.safe = now + 6
                    p:SetAttribute("Escudo", d.safe)
                    event:FireClient(p, "La silla te protege durante 6 segundos.")
                    break
                end
            end
        end
        if phase == "Casa" and not d.lock then
            for bundle in drops do
                if (pos - bundle.pos).Magnitude < 5 then
                    drops[bundle] = nil
                    bundle.model:Destroy()
                    carried[p] = (carried[p] or 0) + bundle.count
                    keyCount += bundle.count
                    attr("Llaves", keyCount)
                    if keyCount == 3 then
                        say("🔑 ¡3/3 LLAVES! ¡CORRÉ A LA SALIDA!")
                    end
                end
            end
        end
        if collect(p, pos) or d.won then
            return
        end
        guide(p, pos)
        local danger = false
        local prev = d.lastFoot or pos
        d.lastFoot = pos
        for _, e in monsters do
            local dist = (pos - e.pos).Magnitude
            if
                not e.reserved
                and now > d.safe
                and now > e.stun
                and math.abs(pos.Y - e.pos.Y) < 5
                and dist < StealthMath.detectionRange(d.bush == true, chase and chase.rules.scent or 0, 27)
                and (line(e.pos, pos) or (phase == "Casa" and dist < 20 and Stalk.sameRoom(e, e.pos, pos)))
            then
                danger = true
                local delta = pos - prev
                local closest = pos
                if delta.Magnitude > 0.01 and delta.Magnitude < 8 then
                    closest = prev + delta * math.clamp((e.pos - prev):Dot(delta) / delta:Dot(delta), 0, 1)
                end
                local contact = delta.Magnitude > 0.01
                        and delta.Magnitude < 8
                        and ChaseMath.distanceToSegment(e.pos, prev, pos)
                    or (closest - e.pos).Magnitude
                local caught
                if phase == "Casa" then
                    -- Poder alcanzarlo sobre una cama o junto a un mueble sin atravesar una pared.
                    local visible = line(e.pos, closest)
                    local nearFurniture = not visible
                        or r.Position.Y - pos.Y > 5
                        or (e.dest and (e.dest - e.pos).Magnitude < 0.32)
                    local radius = ChaseMath.catchRadius(e.scale, nearFurniture, Stalk.reach)
                    caught = contact < radius and Stalk.sameRoom(e, e.pos, closest) and Stalk.sameRoom(e, e.pos, pos)
                else
                    local radius = d.bush and 4.65 or level == 1 and 4.2 or level == 2 and 4.9 or 2.16 + 1.51 * e.scale
                    caught = contact < radius and line(e.pos, closest)
                end
                if caught then
                    e.stun = now + 0.92
                    if phase == "Casa" then
                        loseKeys(p)
                    end
                    if phase == "Noche" then
                        Midnight.drop(chase, p)
                    end
                    Secrets.release(p, d, false)
                    d.out = true
                    p:SetAttribute("Fuera", true)
                    p:SetAttribute("Guia", nil)
                    p:SetAttribute("GuiaTipo", nil)
                    d.lock = true
                    r.Anchored = true
                    r.CFrame = C(0, 51, 38)
                    danger = false
                    break
                end
            end
        end
        p:SetAttribute("Peligro", danger)
    end
    stage("Plaza")
    attr("Nivel", 2)
    attr("Ronda", 0)
    attr("Llaves", 0)
    attr("Faros", 0)
    local function reserve(p, key)
        local d = players[p]
        local r = root(p)
        if key == "Continuacion" then
            if not d or not d.out or not r or d.won or (phase ~= "Casa" and phase ~= "Noche") then
                return
            end
            local token = generation
            return function(ok)
                if
                    not ok
                    or players[p] ~= d
                    or generation ~= token
                    or not d.out
                    or d.won
                    or not root(p)
                    or clock() >= deadline
                then
                    return false
                end
                place(p, d, true)
                return true
            end
        end
        if not d or d.won or d.out or d.hidden or not r or (phase ~= "Casa" and phase ~= "Noche") then
            return
        end
        local current = phase
        local shotGeneration = generation
        if key == "Luna" then
            return function(ok)
                if not ok or players[p] ~= d or phase ~= current or generation ~= shotGeneration or d.won or d.out then
                    return false
                end
                d.safe = StealthMath.extendShield(clock(), d.safe, 15)
                p:SetAttribute("Escudo", d.safe)
                event:FireClient(p, "Escudo activo")
                return true
            end
        end
        if key ~= "Luz" then
            return
        end
        local nearest, dist = nil, 55
        for _, e in monsters do
            local diff = e.pos - foot(r)
            if not e.reserved and diff.Magnitude < dist and line(foot(r), e.pos) then
                nearest = e
                dist = diff.Magnitude
            end
        end
        if not nearest then
            event:FireClient(p, "Sin monstruos a la vista. Conservás el disparo.")
            return
        end
        nearest.reserved = true
        return function(ok)
            nearest.reserved = false
            local index = table.find(monsters, nearest)
            if not ok or not index or not p.Parent or generation ~= shotGeneration then
                return false
            end
            local a = r.Position + V(0, 1, 0)
            local b = nearest.pos + V(0, nearest.scale * 3, 0)
            local ray = A.kit(world, CFrame.lookAt((a + b) / 2, b))
            local beam = ray("Disparo", 0, 0, 0, 0.49, 0.49, (a - b).Magnitude, "7effff", "Neon")
            A.light(beam, "56dfff", 20, 3)
            game.Debris:AddItem(beam, 0.25)
            table.remove(monsters, index)
            nearest.m:Destroy()
            local token = generation
            task.delay(current == "Casa" and 22 or 16, function()
                if generation ~= token or phase ~= current then
                    return
                end
                local best, score = nil, -1
                for i, v in grid do
                    if current == "Casa" and (i > 50 or #edges[i] < 2) then
                        continue
                    end
                    local gap = math.huge
                    for q, d2 in players do
                        local other = root(q)
                        if other and not d2.out and not d2.won then
                            gap = math.min(gap, (foot(other) - v).Magnitude)
                        end
                    end
                    for _, other in monsters do
                        gap = math.min(gap, (other.pos - v).Magnitude + 12)
                    end
                    local weight = math.min(gap, 62) + rng:NextNumber(0, 9)
                    if weight > score then
                        best = v
                        score = weight
                    end
                end
                if best then
                    spawnEnemy(best, nearest.scale, nearest.idx, nearest.speed)
                end
            end)
            say("El monstruo volverá en %s s", current == "Casa" and 22 or 16)
            return true
        end
    end
    P.bindFramework(fwEconomy, fwProgress)
    P.start(state)
    require(
        game:GetService("ServerScriptService")
            :WaitForChild("Games")
            :WaitForChild("EscapaPuebloTest")
            :WaitForChild("Modules").Tienda
    )(state, { [mode] = reserve })
    require(
        game:GetService("ServerScriptService")
            :WaitForChild("Games")
            :WaitForChild("EscapaPuebloTest")
            :WaitForChild("Modules").CeredyMatch
    ).start(state, fwEconomy, fwProgress)
    state.Parent = RS
    task.spawn(function()
        require(script.Parent.Modules.Ciudad)(town, function(p)
            local d = players[p]
            if phase ~= "Plaza" or not d or d.out or d.lock or d.hidden or d.queued then
                return nil
            end
            players[p] = nil
            return d
        end, function(p, d, toPueblo)
            if phase == "Plaza" or phase == "Grupo" or phase == "Final" then
                players[p] = d
            else
                waiting[p] = d
                p:SetAttribute("EnEspera", true)
            end
            if not toPueblo or (phase ~= "Plaza" and phase ~= "Grupo" and phase ~= "Final") then
                place(p, d)
            end
        end, function(squad, pickedLevel)
            if phase == "Final" then
                reset()
            end
            if phase ~= "Plaza" and phase ~= "Grupo" then
                return
            end
            local inSquad = {}
            for _, p in squad do
                inSquad[p] = true
                if waiting[p] then
                    players[p] = waiting[p]
                    waiting[p] = nil
                end
                local d = players[p]
                if d then
                    d.out = false
                    d.lock = false
                    d.hidden = false
                end
                p:SetAttribute("Fuera", false)
                p:SetAttribute("EnEspera", false)
            end
            closeQueue(false)
            for p, d in players do
                if not inSquad[p] then
                    waiting[p] = d
                    players[p] = nil
                    p:SetAttribute("EnEspera", true)
                    p:SetAttribute("Guia", nil)
                    p:SetAttribute("Escudo", 0)
                end
            end
            if not next(players) then
                return
            end
            door = red
            attr("Casa", "Ciudad")
            nightMonster = "Vigia"
            attr("Monstruo", nightMonster)
            lastDoor = "Ciudad"
            attr("UltimaPuerta", lastDoor)
            red.Acceder.Enabled = false
            level = if pickedLevel == 1 or pickedLevel == 3 then pickedLevel else 2
            attr("Nivel", level)
            night()
            say("¡Saliste de la Ciudad! El Vigía te sigue… ¡escapá del pueblo!")
        end, function(fn)
            startCiudadReplay = fn
        end)
    end)
    local allOutSince = nil
    local elapsed, tickAt, think = 0, 0, 0
    Run.Heartbeat:Connect(function(dt)
        elapsed += dt
        if elapsed < 0.045 then
            return
        end
        dt = math.min(0.15, elapsed)
        elapsed = 0
        now = clock()
        if now >= tickAt then
            tickAt = now + 0.077
            if phase ~= "Casa" and phase ~= "Noche" then
                allOutSince = nil
            end
            if not next(players) and phase ~= "Plaza" then
                reset()
                return
            end
            if phase == "Grupo" then
                local count, pick = Sala.poll(players, root, red.Position, state)
                if count == 0 then
                    closeQueue(false)
                    red.Acceder.Enabled = true
                    stage("Plaza")
                    return
                elseif now >= deadline then
                    level = pick
                    closeQueue(true)
                    startHouse()
                    return
                end
            elseif phase == "Final" then
                local squad = Sala.replayGroup(players, replayVotes, now >= deadline)
                if squad then
                    local chosenDoor, chosenLevel = lastDoor, level
                    reset()
                    if #squad > 0 then
                        if chosenDoor == "Ciudad" and startCiudadReplay then
                            startCiudadReplay(squad)
                        elseif chosenDoor == "PuertaRoja" then
                            local inSquad = {}
                            for _, p in squad do
                                inSquad[p] = true
                            end
                            for p, d in players do
                                if not inSquad[p] then
                                    waiting[p] = d
                                    players[p] = nil
                                    p:SetAttribute("EnEspera", true)
                                    p:SetAttribute("Guia", nil)
                                    p:SetAttribute("Escudo", 0)
                                end
                            end
                            if next(players) then
                                door = red
                                attr("Casa", door.Parent.Name)
                                red.Acceder.Enabled = false
                                level = chosenLevel
                                attr("Nivel", level)
                                startHouse()
                            end
                        end
                    end
                    return
                end
            elseif phase == "Casa" or phase == "Noche" then
                local remaining, playing = false, false
                for _, d in players do
                    if not d.won then
                        remaining = true
                        if not d.out then
                            playing = true
                            break
                        end
                    end
                end
                if remaining and not playing then
                    allOutSince = allOutSince or now
                    if now - allOutSince >= 30 then
                        allOutSince = nil
                        reset()
                        return
                    end
                else
                    allOutSince = nil
                end
                if not remaining or now >= deadline then
                    for p, d in players do
                        if d.lock then
                            place(p, d)
                        end
                    end
                    if remaining then
                        say("Amaneció. ¡Otra oportunidad en la plaza!")
                    end
                    clear()
                    stage("Final", 12)
                    return
                end
            end
            -- Revisar también a los que esperan una ronda. Su puerta sigue cerrada.
            for p, d in waiting do
                local r = root(p)
                if r then
                    border.check(r, d, false)
                end
            end
            if phase ~= "Casa" and phase ~= "Final" then
                local open = phase == "Noche" and chase and chase.open
                for p, d in players do
                    local r = root(p)
                    if r and not d.out and not d.lock and border.check(r, d, open) then
                        win(p, d)
                    end
                end
            end
            if phase == "Casa" then
                if hintHighlight then
                    local rec = hintGoalId and goals[hintGoalId]
                    if now >= hintExpires or not rec or rec.used or not hintHighlight.Parent then
                        clearHint()
                    end
                elseif keyCount < 3 and lastKeyAt > 0 and now - lastKeyAt >= 38 then
                    for id, rec in goals do
                        if rec and not rec.used and rec.model and rec.model.Parent then
                            local hl = Instance.new("Highlight")
                            hl.Name = "PistaLlave"
                            hl.FillColor = Color3.fromHex("ffd24a")
                            hl.OutlineColor = Color3.fromHex("ffe87a")
                            hl.FillTransparency = 0.78
                            hl.OutlineTransparency = 0.2
                            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                            hl.Adornee = rec.model
                            hl.Parent = rec.model
                            hintHighlight = hl
                            hintGoalId = id
                            hintExpires = now + 4
                            lastKeyAt = now
                            break
                        end
                    end
                end
            end
            if phase == "Noche" then
                Midnight.tick(chase, now, players, root, monsters, gate)
                if chase.open and gateBlock.CanCollide then
                    gateBlock.CanCollide = false
                end
            end
            if phase ~= "Final" then
                for p, d in players do
                    handle(p, d)
                end
            end
        end
        local update = now >= think
        if update then
            think = now + (phase == "Casa" and 0.089 or 0.128)
        end
        for _, e in monsters do
            if update then
                brains(e)
            end
            if not e.reserved and now > e.stun and e.dest then
                local delta = e.dest - e.pos
                if delta.Magnitude > 0.06 then
                    if flat(delta).Magnitude > 0.05 then
                        e.dir = flat(delta).Unit
                    end
                    e.pos += delta.Unit * math.min(dt * e.speed, delta.Magnitude)
                end
            end
            local v = e.pos + V(0, 0.13 + 0.045 * math.sin(now * 4), 0)
            e.m.Ruta.CFrame = CFrame.lookAt(v, v - e.dir)
            if e.draw then
                e.phase = (e.phase or 0) + dt * (if not e.reserved and now > e.stun then 4.2 else 0.7)
                e.draw(CFrame.lookAt(v, v + e.dir), e.phase)
            end
        end
    end)
end

return Round
