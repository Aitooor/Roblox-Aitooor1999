-- La posición del servidor avanza por aristas completas. Los atajos solo se
-- permiten si hay sitio para el torso y hay una ruta despejada.
local Path = require(
    game:GetService("ServerScriptService")
        :WaitForChild("Games")
        :WaitForChild("EscapaPuebloTest")
        :WaitForChild("Modules").Rutas
)
local V, C = Vector3.new, CFrame.new
local function filter(root)
    local opt = RaycastParams.new()
    opt.FilterType = Enum.RaycastFilterType.Include
    opt.FilterDescendantsInstances = { root }
    opt.RespectCanCollide = true
    return opt
end
local function clear(params, a, b)
    local delta = b - a
    if delta.Magnitude < 0.01 then
        return true
    end
    return not workspace:Blockcast(C(a + V(0, 6.4, 0)), V(6.65, 7.5, 6.65), delta, params)
end
-- El radio del cuerpo al arrimarse es menor que la envergadura de los brazos.
-- Las paredes siguen bloqueando tanto el rastreo local como la captura.
local reach = 6.65
local function sameRoom(e, a, b)
    if math.abs(a.Y - b.Y) >= 5 then
        return false
    end
    local delta = b - a
    if delta.Magnitude < 0.01 then
        return true
    end
    local house = workspace:FindFirstChild("Laberinto")
    if not house then
        return false
    end
    if e.layout ~= house then
        local walls = {}
        for _, v in house:GetDescendants() do
            if
                v:IsA("BasePart")
                and v.CanCollide
                and (
                    v.Size.Y >= 13
                    or v.Name == "Pared"
                    or v.Name == "Salida"
                    or v.Name == "Entrepiso"
                    or v.Name == "Muro"
                    or v.Name == "Retorno"
                )
            then
                table.insert(walls, v)
            end
        end
        e.layout = house
        e.structure = filter(house)
        e.structure.FilterDescendantsInstances = walls
    end
    return not workspace:Raycast(a + V(0, 4, 0), delta, e.structure)
end
local function approach(e, prey)
    local delta = prey - e.pos
    local dist = delta.Magnitude
    if dist < 5 then
        return e.pos
    end
    local dir = delta.Unit
    local side = V(-dir.Z, 0, dir.X)
    local best, gap = nil, dist
    local function try(route)
        if route.Magnitude < 0.02 or route.Magnitude > dist + 1 then
            return
        end
        local hit = workspace:Blockcast(C(e.pos + V(0, 7.8, 0)), V(4.1, 5.4, 4.1), route, e.params)
        local step = hit and route.Unit * math.max(0, hit.Distance - 0.07) or route
        local v = e.pos + step
        local remain = (v - prey).Magnitude
        if remain < gap - 0.04 and sameRoom(e, e.pos, v) and sameRoom(e, v, prey) then
            best = v
            gap = remain
        end
    end
    -- El volumen alto comprueba el torso. Los pies no se enganchan en los postes de la cama.
    -- Mantener la distancia habitual en terreno libre. Si el cuerpo choca,
    -- deslizarse por el lateral de la cama o del armario antes de girar.
    try(dir * (dist - 4.94))
    if gap < 5.25 then
        return best
    end
    try(V(delta.X, 0, 0))
    try(V(0, 0, delta.Z))
    if gap < 5.25 then
        return best
    end
    for _, turn in { 0.38, -0.38, 0.75, -0.75, 1.13, -1.13, 1.51, -1.51 } do
        try(delta - (dir * math.cos(turn) + side * math.sin(turn)) * 5.05)
        if gap < 5.25 then
            return best
        end
    end
    if not best and dist < reach then
        return e.pos
    end
    return best
end
local tracked = setmetatable({}, { __mode = "k" })
local function spotted(pos, now)
    for e in tracked do
        if e.m.Parent and not e.reserved and now > e.stun then
            local delta = pos - e.pos
            if delta.Magnitude <= reach and sameRoom(e, e.pos, pos) then
                return true
            end
        end
    end
    return false
end
local function plan(e, grid, edges, now, players, root, foot, line, alarm, level)
    tracked[e] = true
    if not e.params then
        e.params = filter(workspace.Laberinto)
        e.node = Path.nearest(grid, e.pos)
        e.last = -1
    end
    local best = math.huge
    local prey, who = nil, nil
    local seen = false
    for p, d in players do
        local r = root(p)
        if not r or d.won or d.hidden or d.out or now < d.safe then
            continue
        end
        local v = foot(r)
        local dist = (e.pos - v).Magnitude
        local same = math.abs(v.Y - e.pos.Y) < 6
        local visible = same and dist < 78 and (line(e.pos, v) or (dist < 20 and sameRoom(e, e.pos, v)))
        local noisy = now - (p:GetAttribute("Ruido") or 0) < 2.4
        local walking = Vector3.new(r.AssemblyLinearVelocity.X, 0, r.AssemblyLinearVelocity.Z).Magnitude > 5
        local hear = dist < (noisy and 108 or walking and (level == 1 and 38 or 52) or 20)
        local cost = dist + (visible and 0 or 39) + (same and 0 or 18) - (e.focus == p and 12 or 0)
        if cost < best and (visible or hear) then
            prey = v
            who = p
            best = cost
            seen = visible
        end
    end
    if seen then
        e.focus = who
        e.lastSeen = prey
        e.remember = now + 2.3
    elseif
        e.focus
        and now < (e.remember or 0)
        and players[e.focus]
        and not players[e.focus].hidden
        and not players[e.focus].out
        and (e.pos - e.lastSeen).Magnitude > 4
    then
        prey = e.lastSeen
        best = 0
    else
        e.focus = nil
    end
    if alarm and now < alarm.expires and not seen and (not prey or best > 32) then
        prey = alarm.at
    end
    if e.callAt and not seen and best > 10 then
        prey = e.callAt
        seen = false
    end
    if prey then
        e.memory = Path.nearest(grid, prey)
        e.untilTime = now + (seen and 5.6 or 3.4)
    elseif e.memory and (now > e.untilTime or e.node == e.memory) then
        e.memory = nil
    end
    local mode = seen and "Caza" or e.memory and "Rastro" or "Ronda"
    if mode ~= e.mode then
        e.mode = mode
        e.m:SetAttribute("Conducta", mode)
    end
    e.speed = seen and (level == 1 and 14.5 or level == 3 and 17 or 16.25)
        or e.memory and (level == 1 and 12 or 14.1)
        or 9.7
    if e.direct then
        local close = Path.nearest(grid, e.pos)
        if close ~= e.node and math.abs(grid[close].Y - e.pos.Y) < 1 and clear(e.params, e.pos, grid[close]) then
            e.node = close
        end
    end
    local home = grid[e.node]
    -- Cuando está contra una pared, elegimos un punto de ataque de este lado.
    -- Nunca hace falta que el centro del monstruo alcance el centro del avatar.
    if seen and math.abs(prey.Y - e.pos.Y) < 1 and math.abs(home.Y - prey.Y) < 1 then
        local delta = prey - e.pos
        if delta.Magnitude < 20 then
            local near = approach(e, prey)
            if near then
                e.dest = near
                e.direct = true
                e.next = nil
                return
            end
        end
        if delta.Magnitude < 5 then
            e.dest = e.pos
            return
        end
        local dir = delta.Unit
        local side = V(-dir.Z, 0, dir.X)
        for _, turn in { 0, 0.48, -0.48, 0.94, -0.94, 1.4, -1.4 } do
            local goal = prey - (dir * math.cos(turn) + side * math.sin(turn)) * 4.94
            if (goal - e.pos).Magnitude < delta.Magnitude and clear(e.params, e.pos, goal) and line(goal, prey) then
                e.dest = goal
                e.direct = true
                e.next = nil
                return
            end
        end
    end
    if e.direct then
        e.direct = false
        e.next = nil
        -- Reincorporarse al camino por delante, evitando girar hacia el nodo anterior.
        local distance = math.huge
        for i, v in grid do
            local gap = (v - e.pos).Magnitude
            if math.abs(v.Y - e.pos.Y) < 1 and gap < 34 and #edges[i] > 0 then
                local cost = gap + (e.memory and (v - grid[e.memory]).Magnitude * 1.12 or 0)
                if cost < distance and clear(e.params, e.pos, v) then
                    distance = cost
                    e.node = i
                    home = v
                end
            end
        end
        if distance < math.huge then
            e.dest = home
        end
    end
    if e.next then
        if (grid[e.next] - e.pos).Magnitude > 0.12 then
            if
                prey
                and e.memory
                and e.next ~= e.memory
                and math.abs(home.Y - grid[e.next].Y) < 1
                and Path.route(edges, e.next, { [e.memory] = true }) == e.node
                and (e.pos - home).Magnitude + 2 < (e.pos - grid[e.next]).Magnitude
                and clear(e.params, e.pos, home)
            then
                e.next = nil
                e.dest = home
            end
            return
        end
        e.last = e.node
        e.node = e.next
        e.next = nil
        home = grid[e.node]
    end
    if (home - e.pos).Magnitude > 0.12 then
        e.dest = home
        return
    end
    local target = e.memory
    if target == e.node and seen then
        -- Rodear el mueble por un flanco sin salir de la habitación.
        local bestGap = (prey - e.pos).Magnitude
        for _, r in { 5, 8, 11 } do
            for i = 1, 12 do
                local angle = i * math.pi / 6
                local v = prey + V(math.cos(angle) * r, 0, math.sin(angle) * r)
                if r < bestGap and clear(e.params, e.pos, v) and line(v, prey) then
                    e.direct = true
                    e.dest = v
                    return
                end
            end
        end
        e.dest = home
        return
    end
    if not target or target == e.node then
        if not e.wander or e.wander == e.node then
            local choices = {}
            for i in grid do
                if i ~= e.node and i ~= e.last and i <= 50 then
                    table.insert(choices, i)
                end
            end
            e.wander = choices[math.random(1, #choices)]
        end
        target = e.wander
    else
        e.wander = nil
    end
    local nextNode = Path.route(edges, e.node, { [target] = true })
    e.next = nextNode
    e.dest = grid[nextNode]
end
return { spotted = spotted, plan = plan, clear = clear, filter = filter, reach = reach, sameRoom = sameRoom }
