local A = require(
    game:GetService("ServerScriptService")
        :WaitForChild("Games")
        :WaitForChild("EscapaPuebloTest")
        :WaitForChild("Modules").Arte
)
local V, C, R = Vector3.new, CFrame.new, CFrame.Angles
local pi = math.pi
local M = {}
local wood, ink, gold = "4e302c", "211922", "ba8655"
local function line(b, a, z, thick, color)
    local mid = (a + z) * 0.5
    local part = b(
        "Seda",
        mid.X,
        mid.Y,
        mid.Z,
        thick,
        thick,
        (a - z).Magnitude,
        color,
        "SmoothPlastic",
        CFrame.lookAt(mid, z).Rotation
    )
    part.Transparency = 0.23
    part.CastShadow = false
end
function M.wall(m, cf, id, rng)
    local b = A.kit(m, cf)
    if id % 3 == 0 then
        for i = 1, 6 do
            local h = rng:NextNumber(0.5, 4)
            local q = b("Mancha", i * 0.37 - 6, 15.52 - h * 0.5, 0.447, 0.48, h, 0.03, "191722", "Slate")
            q.Transparency = 0.38
        end
    end
    if id % 2 ~= 0 then
        return
    end
    local side = rng:NextNumber() < 0.5 and -1 or 1
    local origin = V(10.25 * side, 16.35, 0.93)
    local last = nil
    for j = 0, 5 do
        local t = j * pi / 10
        local tip = origin + V(-math.cos(t) * side * 5.9, -math.sin(t) * 5.8, math.sin(2 * t) * 1.15)
        line(b, origin, tip, 0.055, "bbb7be")
        if last then
            for _, f in { 0.23, 0.49, 0.77, 0.98 } do
                local a = origin:Lerp(last, f)
                local z = origin:Lerp(tip, f)
                local mid = (a + z) * 0.5 + V(0, -0.19, 0.04)
                line(b, a, mid, 0.036, "bcb5be")
                line(b, mid, z, 0.036, "bcb5be")
            end
        end
        last = tip
    end
end
function M.wing(m, cf, kind)
    local b = A.kit(m, cf)
    if kind == 1 then
        b("Fogón", 0, 7.01, 1.49, 8.48, 14, 1.37, "564047", "Brick", nil, true)
        b("Hogar", 0, 2.38, 2.24, 5.48, 4.69, 0.35, ink, "Slate")
        b("Repisa", 0, 5.38, 2.23, 9.64, 0.61, 2.56, wood, "Wood")
        for _, s in { -1, 1 } do
            b("Piedra", s * 3.49, 2.38, 2.56, 1.55, 5.12, 1.68, "634341", "Brick")
            b("Leño", 0, 0.73, 3.21, 4.32, 0.6, 0.59, "392125", "Wood", R(0, 0.41 * s, 0.16 * s))
            A.disc(b, "Vela", s * 3, 6.37, 2.62, 0.26, 1.38, "c49a6c")
            b("Llama", s * 3, 7.32, 2.62, 0.25, 0.69, 0.26, "ffab41", "Neon", nil, false, "Ball")
        end
        local ember = b("Brasas", 0, 0.31, 3.33, 4.74, 0.26, 1.58, "d95b29", "Neon")
        A.light(ember, "ff4b20", 12, 1.42)
        A.face(b, "Espejo", 0, 10, 2.37, 2.66, 0.27, gold, "Metal")
        A.face(b, "Azogue", 0, 10, 2.55, 2.38, 0.21, "2a374a", "Glass")
    elseif kind == 2 then
        b("Cocina", 0, 2.29, 2.02, 13, 4.57, 3.52, wood, "WoodPlanks", nil, true)
        b("Mármol", 0, 4.72, 2.04, 13.48, 0.32, 3.83, "887979", "Marble")
        for i = -2, 2 do
            b("Alacena", i * 2.53, 2.36, 3.86, 2.34, 3.82, 0.19, "77513e", "Wood")
            A.face(b, "Tirador", i * 2.53 + 0.63, 3, 4.06, 0.14, 0.21, gold)
            A.disc(b, "Plato", -4.6, 5.32 + i * 0.17, 2.18, 1.06, 0.16, "a3a3a5")
        end
        A.disc(b, "Olla", 2, 5.64, 2.1, 1.33, 1.51, "393944", "Metal")
        A.disc(b, "Tapa", 2, 6.41, 2.1, 1.51, 0.14, "62606a", "Metal")
        b("Barra", 0, 10.83, 1.49, 12, 0.22, 0.24, "352732", "Metal")
        for k = -1, 1 do
            b("Mango", k * 3.46, 9.87, 1.49, 0.28, 2.04, 0.34, wood)
            A.face(b, "Sartén", k * 3.46, 8.07, 1.51, 1.26, 0.37, "39323a", "Metal")
        end
    else
        b("Sofá", 0, 1.17, 2.78, 11, 2.34, 4, "432539", "Fabric", nil, true)
        b("Respaldo", 0, 3.29, 1.41, 10.65, 4.07, 1.52, "56293f", "Fabric")
        for _, s in { -1, 1 } do
            b("Almohadón", s * 2.17, 2.56, 3.18, 4.26, 0.62, 3.28, "744253", "Fabric")
            b("Brazo", s * 4.98, 2.51, 3.07, 1.17, 2.26, 3.88, "603444", "Fabric")
        end
        for i = -3, 3 do
            A.face(b, "Botón", i * 1.25, 4.17, 2.21, 0.14, 0.1, gold)
        end
    end
end
function M.floors(m, grid, _edges, rooms, data, low, rng)
    data.weak = {}
    data.skip = {}
    data.holes = {}
    local upper = low < 0 and 0 or 25
    local choices = {}
    for j = 1, 25 do
        if
            not data.salon[j]
            and not rooms[j]
            and not rooms[j + 25]
            and j ~= 3
            and j ~= 23
            and j ~= 13
            and j ~= 6
            and j ~= 10
            and j ~= 16
            and j ~= 20
        then
            table.insert(choices, j)
        end
    end
    for _ = 1, math.min(3, #choices) do
        local n = table.remove(choices, rng:NextInteger(1, #choices))
        data.skip[n] = true
        data.skip[n + 25] = true
        data.holes[n] = n + upper
    end
    local root = A.kit(m, C(360, 0, 0))
    root(
        "Suelo",
        0,
        low - 0.54,
        0,
        111,
        1.08,
        111,
        low < 0 and "403b45" or "64402f",
        low < 0 and "Slate" or "WoodPlanks",
        nil,
        true
    )
    root("Techo", 0, low + 37.48, 0, 111, 1, 111, "30212a", "WoodPlanks", nil, true)
    for n = 1, 25 do
        local pos = grid[n + upper]
        local b = A.kit(m, C(pos))
        local function slab(x, z, w, d)
            b("Suelo", x, -0.54, z, w, 1.08, d, "714130", "WoodPlanks", nil, true)
            b("Techo", x, -2.52, z, w, 1, d, "362633", "WoodPlanks", nil, true)
        end
        if not data.holes[n] then
            slab(0, 0, 22, 22)
            continue
        end
        local off = rng:NextInteger(0, 1) == 1 and 2 or -2
        slab(0, -7.5, 22, 7)
        slab(0, 7.5, 22, 7)
        slab(-7.5 + off / 2, 0, 7 + off, 8)
        slab(7.5 + off / 2, 0, 7 - off, 8)
        local hole = A.model(m, "Tablas flojas")
        hole.WorldPivot = C(pos + V(off, 0, 0))
        local q = A.kit(hole, hole.WorldPivot)
        for i = 1, 6 do
            local x = -4 + (i - 0.5) * 8 / 6
            q("Tabla", x, -0.17, 0, 1.24, 0.36, 8.09, i % 2 == 0 and "56372d" or "85624a", "Wood", nil, true)
            for _, s in { -1, 1 } do
                A.disc(q, "Clavo", x, 0.031, s * 3.41, 0.08, 0.045, "2b2730", "Metal")
            end
            q("Grieta", x, 0.034, math.sin(i) * 0.46, 1.38, 0.03, 0.098, "241524", nil, R(0, 0.48 * (-1) ^ i, 0))
        end
        table.insert(data.weak, hole)
    end
end
function M.traps(m, grid, edges, rooms, data, rng)
    local used = {}
    for floor = 0, 1 do
        local candidates = {}
        for j = 1, 25 do
            local id = j + 25 * floor
            if data.salon[id] or j == 23 or j == 3 or rooms[id] or data.skip[id] then
                continue
            end
            for _, k in edges[id] do
                if data.salon[k] or k > 50 or (k - 1) % 25 + 1 == 23 or (k - 1) % 25 + 1 == 3 then
                    continue
                end
                table.insert(candidates, { id, k })
            end
        end
        local count = 0
        while #candidates > 0 and count < 6 do
            local pair = table.remove(candidates, rng:NextInteger(1, #candidates))
            local id, k = pair[1], pair[2]
            local token = math.min(id, k) * 100 + math.max(id, k)
            if used[token] or used[id] then
                continue
            end
            count += 1
            used[token] = true
            used[id] = true

            local wire = count % 2 == 0
            local cf = CFrame.lookAt(grid[id], grid[k])
                * C(
                    (rng:NextInteger(0, 1) == 0 and 1 or -1) * rng:NextNumber(0.8, wire and 1.95 or 3.6),
                    0,
                    -rng:NextNumber(6.7, 8.98)
                )
            local obj = A.model(m, wire and "Alarma" or "Cepo")
            obj.WorldPivot = cf
            local q = A.kit(obj, cf)
            if wire then
                for _, s in { -1, 1 } do
                    q("Estaca", s * 3.72, 0.82, 0, 0.17, 1.63, 0.21, wood, "Wood")
                    q("Aro", s * 3.72, 1.23, 0, 0.26, 0.18, 0.26, gold, "Metal")
                end
                q("Cable", 0, 1.14, 0, 7.47, 0.066, 0.067, "bab2ac", "Metal")
                A.disc(q, "Campana", 2.82, 0.85, 0, 0.37, 0.53, "c4913e", "Metal")
                A.disc(q, "Boca", 2.82, 0.57, 0, 0.5, 0.12, gold, "Metal")
                A.disc(q, "Badajo", 2.82, 0.41, 0, 0.13, 0.22, "c45338", "Metal")
            else
                A.disc(q, "Resorte", 0, 0.135, 0, 1.86, 0.22, "3b3641", "DiamondPlate")
                A.disc(q, "Placa", 0, 0.29, 0, 0.95, 0.15, "8e4932", "CorrodedMetal")
                for j = 1, 14 do
                    local angle = j * pi / 7
                    local x, z = 1.59 * math.sin(angle), 1.59 * math.cos(angle)
                    q("Diente", x, 0.48, z, 0.54, 0.69, 0.54, "aaa296", "Metal", R(0, angle, 0)).Shape =
                        Enum.PartType.Wedge
                end
                for _, s in { -1, 1 } do
                    q("Bisagra", 1.9 * s, 0.38, 0, 0.5, 0.53, 1.02, gold, "Metal")
                end
            end
            table.insert(data.traps, obj)
        end
    end
end
return M
