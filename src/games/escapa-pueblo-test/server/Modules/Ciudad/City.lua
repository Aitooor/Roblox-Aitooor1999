local Grid = require(script.Parent.Grid)
local V, C = Vector3.new, CFrame.new
local origin = V(3100, 150, 1800)
local function at(x, y, z)
    return origin + V(x, y, z)
end
local function part(parent, name, pos, size, hex, mat, solid)
    local p = Instance.new("Part")
    p.Name = name
    p.Anchored = true
    p.Size = size
    p.Position = pos
    p.Material = mat or Enum.Material.Concrete
    p.Color = Color3.fromHex(hex)
    p.CanCollide = solid == true
    p.CanTouch = false
    p.CanQuery = p.CanCollide
    p.Parent = parent
    return p
end
local neon = Enum.Material.Neon
local function lamp(p, radius, brightness)
    local l = Instance.new("PointLight")
    l.Range = radius
    l.Brightness = brightness
    l.Color = p.Color
    l.Parent = p
    return l
end
local function sign(p, text, face)
    local s = Instance.new("SurfaceGui")
    s.Face = face
    s.CanvasSize = Vector2.new(600, 110)
    s.LightInfluence = 0
    s.Parent = p
    local t = Instance.new("TextLabel")
    t.Size = UDim2.fromScale(1, 1)
    t.BackgroundTransparency = 1
    t.Font = Enum.Font.GothamBlack
    t.TextColor3 = Color3.fromHex("fff4cd")
    t.TextScaled = true
    t.Text = text
    t.Parent = s
end
local venue = require(script.Parent.Venues)
local function build(plan, cfg)
    local interiors = {}
    local city = Instance.new("Model")
    city.Name = "DistritoCero"
    local function add(...)
        return part(city, ...)
    end
    local rng = Random.new(plan.seed)
    local streets = {}
    local blocks = Instance.new("Folder")
    blocks.Name = "Buildings"
    blocks.Parent = city
    add("Wet road", origin - V(0, 0.5, 0), V(382, 1, 382), "222836", Enum.Material.Slate, true).Reflectance = 0.13
    local palette = { "747993", "795263", "587c87", "647a71", "946856", "615777" }
    local shops = { "CAFÉ LUNA", "METRO 67", "FARMACIA", "HOTEL SUR", "RADIO", "CINE", "PANADERÍA", "TALLER" }
    for x = 0, 5 do
        for z = 0, 5 do
            local a, b = (x - 2.5) * 68, (z - 2.5) * 68
            local v = at(a, 0, b)
            streets[Grid.node(x, z)] = v
            for _, axis in { V(1, 0, 0), V(0, 0, 1) } do
                if (axis.X == 1 and x < 5) or (axis.Z == 1 and z < 5) then
                    local from = Grid.node(x, z)
                    if Grid.closed(plan.closures, from, from + (if axis.X == 1 then 1 else 6)) then
                        local mid = v + axis * 34
                        local side = V(axis.Z, 0, axis.X)
                        part(
                            blocks,
                            "Obras",
                            mid + V(0, 5, 0),
                            side * 24 + V(1.3, 10, 1.3),
                            "263046",
                            Enum.Material.Metal,
                            true
                        )
                        for j = -3, 3 do
                            local tip = mid + side * j * 3.4
                            add("BalizaObra", tip + V(0, 10.4, 0), V(1.2, 0.8, 1.2), "ff9735", neon)
                            add(
                                "CintaObra",
                                tip + V(0, 4.5, 0),
                                axis * 1.6 + V(1.3, 1.6, 1.3),
                                if j % 2 == 0 then "fff2c0" else "ef6538",
                                neon
                            )
                        end
                        for _, dir in { -1, 1 } do
                            local board =
                                add("Desvío", mid + axis * dir + V(0, 7.6, 0), side * 18 + V(0.28, 3, 0.28), "262636")
                            board.CFrame = CFrame.lookAt(board.Position, board.Position + axis * dir)
                            board.Size = V(18, 3, 0.28)
                            sign(board, "↔  DESVÍO  ↔", Enum.NormalId.Front)
                        end
                        continue
                    end
                    for i = 1, 4 do
                        add(
                            "Lane",
                            v + axis * (10 + i * 10) + V(0, 0.025, 0),
                            axis * 5 + V(0.34, 0.035, 0.34),
                            "e6c982"
                        )
                    end
                    local side = V(axis.Z, 0, axis.X)
                    if rng:NextNumber() < 0.29 then
                        local car = v + axis * 34 + side * 7
                        add("Taxi", car + V(0, 1.3, 0), axis * 6 + V(5, 2.4, 5), "b98332", Enum.Material.Metal)
                        add("Cab", car + V(0, 3, 0), axis * 1.7 + V(4, 1.6, 4), "223346", Enum.Material.Glass)
                        for _, k in { -1, 1 } do
                            for _, j in { -1, 1 } do
                                add(
                                    "Tire",
                                    car + axis * k * 3.4 + side * j * 2.35 + V(0, 0.95, 0),
                                    V(1.95, 1.95, 1.95),
                                    "101522"
                                ).Shape =
                                    Enum.PartType.Ball
                            end
                            add(
                                "Tail",
                                car + axis * 5.55 + side * k * 1.6 + V(0, 1.7, 0),
                                side * 1 + V(0.2, 0.45, 0.2),
                                "fa4927",
                                neon
                            )
                        end
                    end
                end
            end
            if x == 5 or z == 5 or (x == 2 and z == 2) then
                continue
            end
            local center = v + V(34, 0, 34)
            local tile = plan.venues[Grid.node(x, z)]
            if tile then
                interiors[tile.kind] = venue(city, blocks, part, sign, lamp, center, tile)
                continue
            end
            local floors = rng:NextInteger(5, 12)
            local h = floors * 8 + 11
            add("Pavement", center, V(53, 0.65, 53), "53586a", nil, true)
            part(
                blocks,
                "Tower",
                center + V(0, h / 2, 0),
                V(43, h, 43),
                palette[rng:NextInteger(1, #palette)],
                nil,
                true
            )
            add("Cornice", center + V(0, h, 0), V(45, 2, 45), "30384b")
            for _, face in { Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right } do
                local n = Vector3.FromNormalId(face)
                local side = V(math.abs(n.Z), 0, math.abs(n.X))
                local wall = center + n * 21.6
                add("Glass", wall + V(0, 4, 0), side * 37 + V(0.24, 7, 0.24), "294456", Enum.Material.Glass)
                local board = add("Shop", wall + V(0, 9, 0), side * 26 + V(0.6, 4, 0.6), "192339")
                sign(board, shops[rng:NextInteger(1, #shops)], face)
                add("Trim", wall + V(0, 11.3, 0), side * 31 + V(0.7, 0.22, 0.7), "ecac77", neon)
                for row = 1, floors do
                    for col = -1, 1 do
                        local lit = rng:NextNumber() < 0.16
                        add(
                            "Window",
                            wall + V(0, 7 + 8 * row, 0) + side * 13 * col,
                            side * 8 + V(0.2, 4.7, 0.2),
                            if lit then (col == 1 and "a7ccdb" or "ffe0ac") else "1c273f",
                            if lit then neon else Enum.Material.SmoothPlastic
                        )
                    end
                end
            end
        end
    end
    for _, s in { -1, 1 } do
        for _, n in { V(s, 0, 0), V(0, 0, s) } do
            local span = V(math.abs(n.Z), 0, math.abs(n.X))
            add(
                "Quarantine",
                origin + n * 189 + V(0, 9, 0),
                span * 380 + V(2, 18, 2),
                "394257",
                Enum.Material.Metal,
                true
            )
            add("Border", origin + n * 187 + V(0, 6, 0), span * 377 + V(0.3, 0.25, 0.3), "e56c39", neon)
        end
    end
    -- Compress the horizontal street grid before adding gameplay props. Keep
    -- door heights, generator radii, and the full-size avatars unchanged.
    local scale = 52 / 68
    local horizontal = V(scale, 1, scale)
    local function compact(point)
        return origin + (point - origin) * horizontal
    end
    for _, piece in city:GetDescendants() do
        if piece:IsA("BasePart") then
            piece.Position = compact(piece.Position)
            piece.Size *= horizontal
        end
    end
    for i, point in streets do
        streets[i] = compact(point)
    end
    for _, room in interiors do
        room.center = compact(room.center)
        room.base = C(room.center) * room.base.Rotation
    end
    local stations = {}
    for index, i in plan.nodes do
        local pos = if index == 5 then origin else streets[i]
        local tower = pos + V(0, 0, -5)
        for _, s in { -1, 1 } do
            add("Mast", tower + V(s * 2, 15, 0), V(0.42, 30, 0.42), "808c99", Enum.Material.Metal)
            for j = 0, 3 do
                local bar = add("Truss", tower + V(0, 4 + j * 7, 0), V(0.25, 8, 0.25), "86969e", Enum.Material.Metal)
                bar.CFrame *= CFrame.Angles(0, 0, s * 0.52)
            end
        end
        local bulb = add("Beacon", tower + V(0, 30, 0), V(6, 1.5, 2), "ff7140", neon)
        local base = add("Generator", pos + V(0, 2, 0), V(6, 4, 4), "d68a2a", Enum.Material.Metal, true)
        for j = -2, 2 do
            add("Vent", pos + V(0, 2 + j * 0.45, 0), V(6.1, 0.22, 4.1), "252b33")
        end
        local glow = add("Lamp", pos + V(0, 4.3, 0), V(5, 0.6, 3), "ff9351", neon)
        local light = lamp(glow, 12, 1.4)
        local ring = {}
        for k = 1, 32 do
            local cf = C(pos) * CFrame.Angles(0, k * math.pi / 16, 0) * C(0, 0.08, cfg.stationR)
            local line = add("Radius", cf.Position, V(5, 0.085, 0.29), "fdb046", neon)
            line.CFrame = cf
            ring[k] = line
        end
        stations[index] =
            { node = i, pos = pos, base = base, light = light, glow = glow, bulb = bulb, ring = ring, expires = 0 }
    end
    local shelters = {}
    for index, node in plan.shelters do
        local point = streets[node]
        local pole = point + V(7, 0, 6)
        add("Farola", pole + V(0, 8, 0), V(0.5, 16, 0.5), "687895", Enum.Material.Metal)
        add("Brazo", pole + V(-3, 16, 0), V(6, 0.5, 0.5), "687895", Enum.Material.Metal)
        local bulb = add("Baliza", pole + V(-6, 15.8, 0), V(3, 0.6, 3), "83fff4", neon)
        local light = lamp(bulb, 23, 3)
        local rim = {}
        for n = 1, 24 do
            local cf = C(point) * CFrame.Angles(0, n * math.pi / 12, 0) * C(0, 0.1, cfg.shelterR)
            local bar = add("Refugio", cf.Position, V(3.72, 0.1, 0.33), "83fff4", neon)
            bar.CFrame = cf
            rim[n] = bar
        end
        shelters[index] = { pos = point, node = node, bulb = bulb, light = light, rim = rim }
    end
    -- A ring of induction coils frames the extraction plaza.
    for j = 1, 8 do
        local cf = C(origin) * CFrame.Angles(0, j * math.pi / 4, 0) * C(0, 0, 20)
        local post = add("Bobina", cf.Position + V(0, 3, 0), V(1.6, 6, 1.6), "354056", Enum.Material.Metal)
        for y = 1, 3 do
            add("Anillo", post.Position + V(0, y - 0.4, 0), V(2, 0.18, 2), "75d9e7", neon)
        end
    end
    local clock = add("Reloj", origin + V(0, 51, -5), V(14, 14, 14), "14213d")
    for _, face in { Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right } do
        sign(clock, "◷  67", face)
    end
    add("Aguja", origin + V(0, 40, -5), V(3, 24, 3), "88fbff", neon)
    for _, tile in plan.venues do
        local a = interiors[tile.kind].center
        local b = stations[tile.index].pos
        local mid = V(a.X, a.Y, b.Z)
        for _, v in { a, b } do
            local span = v - mid
            add(
                "Cable",
                (v + mid) / 2 + V(0, 0.17, 0),
                V(math.abs(span.X) + 0.4, 0.1, math.abs(span.Z) + 0.4),
                "ffd14a",
                neon
            )
        end
    end
    local boostPads = {}
    for _, nodeIdx in { 9, 10, 27, 28 } do
        local pos = streets[nodeIdx]
        if pos then
            local base = add("ImpulsoNeon", pos + V(0, 0.14, 0), V(0.32, 9.2, 9.2), "141c30", Enum.Material.SmoothPlastic)
            base.Shape = Enum.PartType.Cylinder
            base.CFrame = C(pos + V(0, 0.14, 0)) * CFrame.Angles(0, 0, math.pi / 2)
            base.CastShadow = false
            local rim = add("ImpulsoAro", pos + V(0, 0.18, 0), V(0.36, 10.2, 10.2), "72fff0", neon)
            rim.Shape = Enum.PartType.Cylinder
            rim.CFrame = base.CFrame
            rim.CastShadow = false
            for _, s in { -1, 1 } do
                local wing = add("ImpulsoFlecha", pos + V(s * 1.4, 0.34, 0), V(0.85, 0.12, 3.8), "c4ff47", neon)
                wing.CFrame = C(pos + V(s * 1.4, 0.34, 0)) * CFrame.Angles(0, s * 0.55, 0)
                wing.CastShadow = false
            end
            table.insert(boostPads, pos)
        end
    end
    city:SetAttribute("Semilla", plan.seed)
    city.Parent = workspace
    return city, streets, stations, blocks, shelters, interiors, boostPads
end
return build
