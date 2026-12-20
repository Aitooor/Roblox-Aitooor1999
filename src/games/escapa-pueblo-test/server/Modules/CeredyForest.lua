local A = require(script.Parent.Arte)
local caps = game.ReplicatedStorage.Framework.Capability
local chase = require(caps.StalkerAI.ChaseMath)
local stealth = require(caps.HidingSpots.StealthMath)
local V, C, R = Vector3.new, CFrame.new, CFrame.Angles
local O = V(0, 2, 1140)
local Forest = {}
local function flat(p)
    return V(p.X, 0, p.Z)
end
local function clear(a, b, params)
    return not workspace:Raycast(O + a + V(0, 2, 0), b - a, params)
end
function Forest.spawnAt(slot)
    return O + V((slot - 3.5) * 9, 3.3, 42)
end
function Forest.build()
    local room = A.model(workspace, "BosqueCeredy")
    local b = A.kit(room, C(O))
    b("Floor", 0, -1, 0, 120, 2, 120, "25423d", "Grass", nil, true)
    local cover = A.model(room, "Cover")
    local tree = A.kit(cover, C(O))
    local shrubs = {}
    local routes = {}
    for _, s in { -1, 1 } do
        b("Cliff", s * 59, 12, 0, 4, 26, 120, "263340", "Slate", nil, true)
        b("Cliff", 0, 12, s * 59, 120, 26, 4, "263340", "Slate", nil, true)
    end
    local rng = Random.new(439)
    for i = 1, 100 do
        local a = i * 2.4
        b("Moss", 51 * math.cos(a), 0.1, 51 * math.sin(a), 2, 0.22, 1, "51754d", "Grass", R(0, a, 0))
    end
    for i = -2, 2 do
        for j = -2, 2 do
            local x, z = i * 22 + rng:NextNumber(-4, 4), j * 22 + rng:NextNumber(-4, 4)
            if j == 2 and math.abs(i) <= 1 then
                z = 54
            end
            local h = rng:NextNumber(15, 23)
            tree("Trunk", x, h / 2, z, 3.6, h, 3.6, "453134", "Wood", R(0, i, 0), true)
            for k = 1, 3 do
                local r = 18 - 3 * k
                b(
                    "Pine",
                    x,
                    h - 9 + k * 4,
                    z,
                    5,
                    r,
                    r,
                    k == 1 and "123435" or k == 2 and "1c5047" or "236352",
                    "Grass",
                    R(0, 0, math.pi / 2),
                    false,
                    "Cylinder"
                )
            end
            local dx = i == 2 and -7 or 7
            local spot = V(x + dx, 0, z)
            table.insert(shrubs, spot)
            for k = -1, 1 do
                b(
                    "Bush",
                    spot.X + k * 1.7,
                    2.1,
                    z,
                    5,
                    5,
                    5,
                    k == 0 and "356f54" or "21523f",
                    "Grass",
                    nil,
                    false,
                    "Ball"
                )
            end
            if (i + j) % 2 == 0 then
                A.light(b("Firefly", x - 3, 4, z, 0.4, 0.4, 0.4, "fff495", "Neon"), "9dffce", 18, 1.35)
            end
            table.insert(routes, V(x, 0, z + 5))
        end
    end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Include
    params.FilterDescendantsInstances = { cover }
    return { room = room, routes = routes, shrubs = shrubs, params = params, rng = Random.new() }
end
function Forest.stop(f)
    if f.hunter then
        f.hunter:Destroy()
        f.hunter = nil
    end
end
function Forest.start(f, model)
    Forest.stop(f)
    f.hunter = model:Clone()
    f.hunter.Name = "Buscadora"
    f.hunter:ScaleTo(0.58)
    f.pos = V(0, 0, -30)
    f.goal = nil
    f.hunter:PivotTo(C(O + f.pos))
    f.hunter.Parent = f.room
end
function Forest.step(f, players, roots, dt, remaining)
    local prev = f.pos
    local near, dist = nil, math.huge
    local info = {}
    for _, p in players do
        local r = roots(p)
        if not r then
            continue
        end
        local at = flat(r.Position - O)
        local hidden = false
        if flat(r.AssemblyLinearVelocity).Magnitude < 3 then
            for _, v in f.shrubs do
                if (v - at).Magnitude < 3.35 then
                    hidden = true
                    break
                end
            end
        end
        local range = stealth.detectionRange(hidden, remaining < 10 and 9 or 6, remaining < 10 and 52 or 39)
        local distance = (at - prev).Magnitude
        local seen = distance < range and clear(prev, at, f.params)
        if seen and distance < dist then
            near = at
            dist = distance
        end
        info[p] = { hidden = hidden, seen = seen, at = at }
    end
    if remaining > 32 then
        return info
    end
    if near then
        f.goal = near
    end
    if not f.goal or (f.goal - prev).Magnitude < 2 or not clear(prev, f.goal, f.params) then
        local options = {}
        for _, v in f.routes do
            if (v - prev).Magnitude > 12 and clear(prev, v, f.params) then
                table.insert(options, v)
            end
        end
        f.goal = #options > 0 and options[f.rng:NextInteger(1, #options)] or prev
    end
    local delta = (near or f.goal) - prev
    if delta.Magnitude > 0.01 then
        local speed = near and (remaining < 10 and 19 or 16.5) or 12
        f.pos = prev + delta.Unit * math.min(dt * speed, delta.Magnitude)
        f.hunter:PivotTo(CFrame.lookAt(O + f.pos, O + f.pos - delta.Unit))
    end
    for _, d in info do
        d.caught = chase.distanceToSegment(d.at, prev, f.pos) < chase.catchRadius(0.58, false)
            and clear(f.pos, d.at, f.params)
    end
    return info
end
return Forest
