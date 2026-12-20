local A = require(
    game:GetService("ServerScriptService")
        :WaitForChild("Games")
        :WaitForChild("EscapaPuebloTest")
        :WaitForChild("Modules").Arte
        :Clone()
)
local dress = require(
    game:GetService("ServerScriptService")
        :WaitForChild("Games")
        :WaitForChild("EscapaPuebloTest")
        :WaitForChild("Modules").Muebles
        :Clone()
)
local V, C, R = Vector3.new, CFrame.new, CFrame.Angles
local pi = math.pi
return function(seed, basement)
    local rng = Random.new(seed or 441)
    local grid, edges = {}, {}
    local lo = basement and -20 or 0
    local function node(v)
        table.insert(grid, v)
        table.insert(edges, {})
        return #grid
    end
    local function join(i, j)
        if not table.find(edges[i], j) then
            table.insert(edges[i], j)
            table.insert(edges[j], i)
        end
    end
    for floor = 0, 1 do
        local seen = {}
        local suites = {}
        for _, n in { 1, 5, 21, 25 } do
            local corner = n + 25 * floor
            seen[corner] = true
            local row = corner + (n <= 5 and 5 or -5)
            local col = corner + (n % 5 == 1 and 1 or -1)
            suites[corner] = rng:NextInteger(0, 1) == 1 and row or col
        end
        for j = 1, 25 do
            node(
                V(
                    360 + ((j - 1) % 5 - 2) * 22,
                    floor == 0 and 0 or (basement and -20 or 20),
                    (math.floor((j - 1) / 5) - 2) * 22
                )
            )
        end
        local function carve(id)
            seen[id] = true
            local opts = {}
            if id % 5 ~= 1 then
                table.insert(opts, id - 1)
            end
            if id % 5 ~= 0 then
                table.insert(opts, id + 1)
            end
            if id > floor * 25 + 5 then
                table.insert(opts, id - 5)
            end
            if id <= floor * 25 + 20 then
                table.insert(opts, id + 5)
            end
            while #opts > 0 do
                local j = table.remove(opts, rng:NextInteger(1, #opts))
                if not seen[j] then
                    join(id, j)
                    carve(j)
                end
            end
        end
        carve(23 + floor * 25)
        for i = 1 + floor * 25, 25 + floor * 25 do
            if not suites[i] and not suites[i + 1] and i % 5 ~= 0 and rng:NextNumber() < 0.2 then
                join(i, i + 1)
            end
            if not suites[i] and not suites[i + 5] and i <= floor * 25 + 20 and rng:NextNumber() < 0.2 then
                join(i, i + 5)
            end
        end
        for corner, other in suites do
            join(corner, other)
        end
    end
    -- Recibidor continuo de 66 x 44. Las esquinas siguen siendo cuartos privados.
    local salon = { [17] = true, [18] = true, [19] = true, [22] = true, [23] = true, [24] = true }
    for _, pair in
        {
            { 22, 23 },
            { 23, 24 },
            { 17, 18 },
            { 18, 19 },
            { 17, 22 },
            { 18, 23 },
            { 19, 24 },
            { 16, 17 },
            { 19, 20 },
            {
                12,
                17,
            },
            {
                13,
                18,
            },
            {
                14,
                19,
            },
        }
    do
        join(pair[1], pair[2])
    end
    local m = A.model(nil, "Laberinto")
    local b = A.kit(m, C(360, 0, 0))
    local contents = { salon = salon, furniture = {}, traps = {}, coins = {}, candidates = {} }
    local function stairs(side)
        local x = side * 64
        local lower = (basement and 25 or 0) + (side == 1 and 20 or 16)
        local upper = (basement and 0 or 25) + (side == 1 and 10 or 6)
        local prev = lower
        for _, pair in { { 28.55, 0 }, { 21, 0 }, { 0, 10 }, { -21, 20 }, { -28.55, 20 } } do
            local n = node(V(360 + x, lo + pair[2], pair[1]))
            join(prev, n)
            prev = n
        end
        join(prev, upper)
        b("Descanso", x + side * 0.25, lo - 0.5, 27, 17.5, 1, 12, "704236", "WoodPlanks", nil, true)
        b("Descanso", x, lo + 19.5, -27, 18, 1, 12, "704236", "WoodPlanks", nil, true)
        b("Muro exterior", 73 * side, lo + 18, 0, 1, 42, 67, "503046", "Brick", nil, true)
        b("Techo", x, lo + 38.2, 0, 18, 1, 67, "362134", "WoodPlanks", nil, true)
        local function lantern(z, y)
            local q = A.kit(m, C(360 + side * 72.41, lo + y, z) * R(0, -side * pi / 2, 0))
            q("Placa", 0, 0, 0, 1.38, 3.07, 0.27, "271b22", "Metal")
            q("Soporte", 0, 1.19, 0.54, 0.29, 0.26, 1.23, "b68043", "Metal")
            local f = q("Vidrio ámbar", 0, 0, 1, 0.86, 1.73, 0.86, "ffce8d", "Neon")
            for _, s in { -1, 1 } do
                q("Tapa", 0, s * 0.96, 1, 1.23, 0.24, 1.23, "583429", "Metal")
                q("Jaula", s * 0.43, 0, 1.45, 0.089, 1.88, 0.1, "33212b", "Metal")
            end
            A.light(f, "ffb671", 26, 2.15)
        end
        lantern(26, 8)
        lantern(0, 18)
        lantern(-26, 28)
        for _, s in { -1, 1 } do
            b("Muro", x, lo + 18, 33 * s, 18, 42, 1, "532f48", "Brick", nil, true)
            local y = lo + (s == 1 and 0 or 20)
            b("Retorno", 55 * side, y + 7.4, 15.75 * s, 1.12, 14.8, 9.5, "503046", "Brick", nil, true)
            b("Quicio", 55 * side, y + 7.4, 20.52 * s, 1.33, 14.8, 0.28, "4e2c29", "Wood", nil, true)
            b("Paso", 55 * side, y + 17.4, 22 * s, 1, 5.2, 22, "543149", "Brick", nil, true)

            for _, dx in { -5.65, 5.65 } do
                b("Pilar del descanso", x + dx, lo + 18.52, 32.36 * s, 0.74, 37.44, 0.61, "42262a", "Wood")
            end
        end
        b("Entrepiso", 55.37 * side, lo + 18.46, 0, 1.38, 3.05, 66, "4d3140", "WoodPlanks", nil, true)
        b("Cornisa", 55.25 * side, lo + 37.44, 0, 1.38, 1.24, 66, "392137", "Wood", nil, true)
        -- Apoyo continuo, pendiente de 25.46 grados. Los perfiles son sólo decorativos.
        local slope = math.atan(20 / 42)
        local ramp = b(
            "Subida",
            x,
            lo + 10 - 0.2 / math.cos(slope),
            0,
            17.98,
            0.4,
            math.sqrt(42 ^ 2 + 20 ^ 2) + 0.19,
            "654036",
            "Wood",
            R(slope, 0, 0),
            true
        )
        ramp.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.65, 0, 10, 1)
        ramp.Transparency = 1
        for k = 1, 40 do
            local y = k * 0.5
            local z = 21 - (k - 0.5) * 1.05
            b("Peldaño", x, lo + (y - 1.115) / 2, z, 17.95, y + 0.885, 1.05, "86513b", "WoodPlanks", nil, false)
            b("Perfil", x, lo + y - 0.2, z + 0.54, 17.78, 0.14, 0.055, k % 5 == 0 and "dfab62" or "ad7342", "Metal")
        end
        for _, s in { -1, 1 } do
            local rail = x + 7.08 * s
            b("Pasamanos", rail, lo + 13, 0, 0.29, 0.32, 46.48, "c9894c", "Metal", R(slope, 0, 0))
            for k = -2, 2 do
                local z = k * 9.96
                b("Balaustre", rail, lo + 1.39 + 10 - z * 20 / 42, z, 0.29, 3.31, 0.29, "482828", "Wood")
                b("Anilla", rail, lo + 2.59 + 10 - z * 20 / 42, z, 0.36, 0.15, 0.36, "c19055", "Metal")
            end
        end
        -- Revestimiento continuo del hueco, con dos aberturas a los descansos.
        -- Close the exposed intermediate lip without narrowing either landing.
        local guard = b("Stair guard", 56.05 * side, lo + 18.8, 0, 0.64, 37.8, 41, "67443f", "Brick", nil, true)
        guard.Transparency = 1
        local lowerWall =
            b("Landing guard", 56.05 * side, lo + 9.96, -26.6, 0.64, 19.92, 12.2, "67443f", "Brick", nil, true)
        lowerWall.Transparency = 1
        local function lining(y, z, h, d)
            b("Ladrillo visto", 56.12 * side, lo + y, z, 0.36, h, d, "67443f", "Brick")
        end
        lining(18.72, 0, 37.56, 40.96)
        lining(10, -26.7, 20, 12.44)
        lining(36.15, -26.7, 2.7, 12.44)
        lining(26.15, 26.7, 22.7, 12.44)
        for _, dir in { -1, 1 } do
            b(
                "Marco del descanso",
                56.21 * side,
                lo + (dir == 1 and 7.38 or 27.38),
                20.5 * dir,
                0.61,
                14.8,
                0.34,
                "492c28",
                "Wood"
            )
            b(
                "Dintel del descanso",
                56.2 * side,
                lo + (dir == 1 and 14.92 or 34.92),
                26.62 * dir,
                0.76,
                0.66,
                12.25,
                "492c28",
                "Wood"
            )
        end
        for _, wall in { 56.44, 72.39 } do
            b("Zócalo de escalera", side * wall, lo + 10.4, 0, 0.3, 1.03, 46.5, "532f24", "Wood", R(slope, 0, 0))
            b("Remate", side * wall, lo + 11, 0, 0.35, 0.11, 46.5, "ad7745", "Metal", R(slope, 0, 0))
        end
    end
    stairs(-1)
    stairs(1)
    local decay = require(
        game:GetService("ServerScriptService")
            :WaitForChild("Games")
            :WaitForChild("EscapaPuebloTest")
            :WaitForChild("Modules").Ruina
            :Clone()
    )
    local rooms = {}
    for i = 1, 50 do
        local n = (i - 1) % 25 + 1
        if #edges[i] == 1 and n ~= 3 and n ~= 23 then
            rooms[i] = grid[i].Y < 0 and "Depósito"
                or ((n == 1 or n == 25 or n % 3 == 0) and "Dormitorio" or "Estudio")
        end
    end
    contents.rooms = rooms
    decay.floors(m, grid, edges, rooms, contents, lo, rng)
    decay.traps(m, grid, edges, rooms, contents, rng)
    local wing = 0
    local cellar = require(
        game:GetService("ServerScriptService")
            :WaitForChild("Games")
            :WaitForChild("EscapaPuebloTest")
            :WaitForChild("Modules").Cava
            :Clone()
    )
    local frameIndex = rng:NextInteger(0, 4)
    local function register(cf, style, id)
        if style == "Galería" then
            frameIndex += 1
        end
        local rec = dress(m, cf, style, rng, id, frameIndex % 5)
        rec.model:SetAttribute("Ambiente", rooms[id] or "Pasillo")
        table.insert(contents.furniture, rec)
        if rec.search then
            contents.candidates[id] = rec
        end
    end
    local palettes = { "713346", "225464", "66416a", "633844" }
    for id = 1, 50 do
        local v = grid[id]
        local localId = (id - 1) % 25 + 1
        local p = A.kit(m, C(v))
        local sideWalls = {}
        for d, dir in { V(0, 0, -1), V(1, 0, 0), V(0, 0, 1), V(-1, 0, 0) } do
            local outside = (d == 1 and localId <= 5)
                or (d == 2 and localId % 5 == 0)
                or (d == 3 and localId > 20)
                or (d == 4 and localId % 5 == 1)
            local other = id + ({ -5, 1, 5, -1 })[d]
            local pass = false
            for _, k in edges[id] do
                if (grid[k] - v).Unit:Dot(dir) > (k > 50 and 0.95 or 0.99) then
                    pass = true
                end
            end
            local cf = C(v + dir * 11) * R(0, (1 - d) * pi / 2, 0)
            local q = A.kit(m, cf)
            if not pass then
                if outside or other > id then
                    local col = v.Y < 0 and "333944" or palettes[(math.floor(id / 5) + id % 3) % 4 + 1]
                    q("Pared", 0, 8.5, 0, 22, 17, 0.83, col, v.Y < 0 and "Brick" or "Fabric", nil, true)
                    q(
                        "Boiserie",
                        0,
                        1.92,
                        0,
                        22,
                        3.84,
                        1,
                        v.Y < 0 and "242a31" or "4c2730",
                        v.Y < 0 and "Slate" or "WoodPlanks"
                    )
                    for _, h in { 0.32, 3.73, 15.96 } do
                        q(
                            "Moldura",
                            0,
                            h,
                            0,
                            22,
                            h == 3.73 and 0.22 or 0.56,
                            1.16,
                            h == 3.73 and "ca9059" or "2a1a26",
                            "Wood"
                        )
                    end
                end
                if id ~= 3 or d ~= 1 then
                    table.insert(sideWalls, cf)
                end
            elseif outside or (other > id and not (salon[id] and salon[other])) then
                local room = rooms[id] or rooms[other]
                if room and not outside then
                    local trim = v.Y < 0 and "51666a" or "744333"
                    for _, side in { -1, 1 } do
                        q(
                            "Marco",
                            side * 8.5,
                            7,
                            0,
                            5.18,
                            14,
                            1.06,
                            v.Y < 0 and "384151" or "492439",
                            v.Y < 0 and "Brick" or "WoodPlanks",
                            nil,
                            true
                        )
                        q("Tallado", side * 6.01, 7, 0, 0.46, 14, 1.4, trim, "Wood")
                        for _, face in { -1, 1 } do
                            q("Latón", side * 6.02, 7, face * 0.74, 0.11, 13.9, 0.06, "d59655", "Metal")
                        end
                    end
                    q("Roseta", 0, 15.39, 0, 1.54, 1.54, 1.12, "b87c4c", "Metal", R(0, 0, 0.785))
                end
                q("Viga", 0, 15.39, 0, 22, 3.16, 0.86, "392137", "Wood")
                for _, s in { -1, 1 } do
                    q("Jamba", 10 * s, 7.1, 0, 1.94, 14.2, 1.36, "3a202f", "Wood", nil, true)
                    q("Capitel", 10 * s, 13.65, 0, 2.61, 0.86, 1.68, "b87c4c", "Wood")
                end
            end
        end
        if sideWalls[1] then
            decay.wall(m, sideWalls[1], id, rng)
        end
        local room = rooms[id]
        if room then
            local forward = (grid[edges[id][1]] - v).Unit
            local rear = CFrame.lookAt(v - forward * 11, v - forward * 12)
            -- Orientación +Z hacia el centro, frente a la puerta.
            local left = V(forward.Z, 0, -forward.X)
            if rng:NextInteger(0, 1) == 1 then
                left = -left
            end
            local wallA = CFrame.lookAt(v - left * 11, v - left * 12)
            local wallB = CFrame.lookAt(v + left * 11, v + left * 12)
            if room == "Dormitorio" then
                register(rear, "Cama", id)
                register(wallA, "Armario", id)
                register(wallB, "Ventana", id)
                for _, side in { -1, 1 } do
                    local q = A.kit(m, rear * C(5.9 * side, 0, 2.3))
                    q("Mesa", 0, 1.4, 0, 2.7, 2.8, 2.45, "613930", "Wood", nil, true)
                    q("Cajón", 0, 1.93, 1.22, 2.26, 1.06, 0.15, "905638", "Wood")
                    A.face(q, "Tirador", 0, 1.92, 1.4, 0.13, 0.17, "ffb848")
                    A.disc(q, "Pie", 0, 3.64, 0, 0.13, 1.74, "deb66d", "Metal")
                    local lamp = A.disc(q, "Velador", 0, 4.63, 0, 1.02, 1.31, "ffc271", "Neon")
                    A.light(lamp, "ff9649", 11, 0.86)
                end
            elseif room == "Estudio" then
                register(rear, "Cómoda", id)
                register(wallA, "Biblioteca", id)
                register(wallB, "Reloj", id)
            else
                register(rear, "Barriles", id)
                register(wallA, (localId == 5 or localId == 21) and "Cómoda" or "Armario", id)
                cellar.wall(m, wallB, id, true)
            end
        else
            for j, cf in sideWalls do
                if v.Y < 0 then
                    cellar.wall(m, cf, id + j, false)
                elseif j == 1 and (localId == 23 or id % 4 == 0 or localId == 13) then
                    wing += 1
                    decay.wing(m, cf, localId == 23 and 1 or 1 + wing % 3)
                elseif j == 1 and id % 3 == 0 then
                    register(cf, "Galería", id)
                elseif j == 1 and (math.abs(cf.X - 360) > 54 or math.abs(cf.Z) > 54) then
                    register(cf, "Ventana", id)
                else
                    local q = A.kit(m, cf)
                    for _, side in { -1, 1 } do
                        q("Listón", 7.3 * side, 9.54, 0.54, 0.24, 11.58, 0.28, "a77b5c", "Wood")
                        q("Soporte", 7.3 * side, 8, 0.97, 0.91, 2.32, 0.62, "261729", "Metal")
                        q("Aplique", 7.3 * side, 8.4, 1.49, 0.62, 1.47, 0.55, "ffbc6a", "Neon")
                    end
                    if id % 2 == 1 then
                        register(cf, "Galería", id)
                    end
                end
            end
        end
        if localId == 23 and v.Y >= 0 then
            A.disc(p, "Cadena", 0, 15.06, 0, 0.096, 3.97, "4d3334", "Metal")
            A.disc(p, "Araña", 0, 13.13, 0, 0.71, 0.45, "85533a", "Metal")
            for j = 1, 6 do
                local a = j * math.pi / 3
                local rot = R(0, -a, 0)
                local x, z = 3.6 * math.cos(a), 3.6 * math.sin(a)
                p("Brazo", x * 0.5, 13.16, z * 0.5, 3.65, 0.13, 0.18, "866447", "Metal", rot)
                A.disc(p, "Cazoleta", x, 13.24, z, 0.48, 0.2, "a16e4e", "Metal")
                A.disc(p, "Cera", x, 13.72, z, 0.22, 0.91, "e6bf91", "Fabric")
                if j ~= 4 and j ~= 2 then
                    p("Mecha", x, 14.38, z, 0.26, 0.61, 0.26, "ffb05e", "Neon", nil, false, "Ball")
                end
            end
            local lamp = A.disc(p, "Fanal", 0, 12.66, 0, 0.49, 0.72, "ffc58a", "Neon")
            A.light(lamp, "ffb467", 20, 1.55)
        elseif contents.skip[id] and v.Y == lo then
            local bulb = p("Luz lateral", 7.1, 14.9, 6.2, 0.83, 0.62, 0.83, "d58e59", "Neon")
            A.light(bulb, "ff9857", 14, 0.63)
        elseif v.Y < 0 then
            cellar.ceiling(m, C(v), id)
        else
            local hue = id % 3 == 2 and "efa5b3" or "ffc18a"
            A.disc(p, "Cable", 0, 15.44, 0, 0.069, 3.24, "2c1a25")
            A.disc(p, "Pantalla", 0, 13.93, 0, 1.73, 0.49, "834232", "Metal")
            local bulb = A.disc(p, "Bombilla", 0, 13.59, 0, 1.22, 0.28, "ffd297", "Neon")
            if id % 3 == 0 and localId ~= 23 then
                bulb.Material = Enum.Material.Metal
                bulb.Color = Color3.fromHex("443338")
            else
                A.light(bulb, hue, 20, localId == 23 and 1.15 or 0.65)
            end
        end
        if id == 18 or id == 23 then
            -- Una única superficie cruza las dos celdas del recibidor.
            if id == 18 then
                local z = 11
                p("Pasillo de terciopelo", 0, 0.054, z, 10.12, 0.108, 32.98, "711730", "Fabric")
                for _, s in { -1, 1 } do
                    for _, x in { 4.15, 4.66 } do
                        p("Ribete", s * x, 0.135, z, 0.12, 0.042, 32.98, "d7a451", "Fabric")
                    end
                    for k = -2, 2 do
                        p("Rombo", s * 3.44, 0.137, z + 6.45 * k, 0.62, 0.045, 0.62, "cd9448", "Fabric", R(0, 0.785, 0))
                    end
                end
            end
        elseif not contents.skip[id] and v.Y >= 0 and (room or id % 2 ~= 0 or localId == 23) then
            p("Alfombra", 0, 0.049, 0, 11, 0.098, 11, "771936", "Fabric")
            for _, s in { -1, 1 } do
                p("Orla", s * 5.05, 0.122, 0, 0.28, 0.04, 10.38, "d5a15e", "Fabric")
                p("Orla", 0, 0.122, s * 5.05, 9.79, 0.04, 0.28, "d5a15e", "Fabric")
                for _, j in { -1, 1 } do
                    p("Flor", s * 3.87, 0.123, j * 3.87, 0.94, 0.04, 0.94, "ba7847", "Fabric", R(0, 0.785, 0))
                end
            end
            local k = A.kit(m, C(v) * R(0, math.pi / 4, 0))
            for _, s in { -1, 1 } do
                k("Bordado", s * 2.72, 0.122, 0, 0.23, 0.04, 5.67, "e1ab59", "Fabric")
                k("Bordado", 0, 0.122, s * 2.72, 5.19, 0.04, 0.23, "e1ab59", "Fabric")
            end
            k("Medallón", 0, 0.122, 0, 3.31, 0.04, 3.31, "531732", "Fabric")
            k("Rombo", 0, 0.163, 0, 1.4, 0.036, 1.4, "c4884a", "Fabric")
        end
        if not contents.skip[id] and localId ~= 3 and localId ~= 23 and rng:NextNumber() < 0.68 then
            local coin = A.model(m, "Moneda")
            local origin = C(v + V(0, 2.62, 0))
            local q = A.kit(coin, origin)
            A.face(q, "Oro", 0, 0, 0, 0.94, 0.31, "ffb624", "Metal")
            for _, s in { -1, 1 } do
                A.face(q, "Borde", 0, 0, 0.17 * s, 0.79, 0.08, "ffcf37", "Neon")
                q("Estrella", 0, 0, 0.24 * s, 0.77, 0.77, 0.09, "ffc043", "Metal", R(0, 0, 0.785))
            end
            coin.WorldPivot = origin
            table.insert(contents.coins, coin)
        end
    end
    b("Dintel", 0, 5.78, -54.32, 9.87, 11.56, 0.39, "6e4934", "Wood")
    local exit = b("Salida", 0, 5.53, -53.98, 9.14, 11, 0.44, "136773", "Wood", nil, true)
    A.sign(b("Cartel", 0, 8.4, -53.64, 7.24, 2.03, 0.19, "152138"), "AL PUEBLO")
    A.face(b, "Pomo", 3.31, 4, -53.58, 0.4, 0.31, "ffce36", "Metal")
    A.light(exit, "4cffd1", 12, 0.79)
    for _, piece in m:GetDescendants() do
        if piece:IsA("PointLight") then
            if piece.Parent.Name == "Luz de emergencia" then
                piece.Brightness *= 0.42
                piece.Range = 18
            elseif piece.Parent.Name ~= "Bombilla" then
                piece.Brightness *= 0.66
            end
        elseif piece.Name == "Aplique" and piece:IsA("BasePart") then
            piece.Material = Enum.Material.Glass
            piece.Color = Color3.fromHex("987051")
        end
    end
    if workspace:FindFirstChild("Laberinto") then
        workspace.Laberinto:Destroy()
    end
    m.Parent = workspace
    return grid, edges, contents
end
