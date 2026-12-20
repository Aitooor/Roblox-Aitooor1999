local A = require(script.Parent.Arte)
local V, C, R = Vector3.new, CFrame.new, CFrame.Angles
local O = V(0, 2, 950)
local Arena = { ORIGIN = O }
local ink, brass, rose = "181329", "c48b48", "ff315e"
local pi = math.pi

local function widow(stage)
    local m = A.model(stage, "Ceredy")
    local b = A.kit(m, C(O + V(0, 0, -16)))
    local function oval(n, x, y, z, w, h, d, c, mat, tilt)
        local part = b(n, x, y, z, w, h, d, c, mat or "Marble", R(0, 0, tilt or 0))
        local mesh = Instance.new("SpecialMesh")
        mesh.MeshType = Enum.MeshType.Sphere
        mesh.Parent = part
        return part
    end

    local gray = "888a97"
    for i = 0, 15 do
        local ang = i * pi / 8
        b(
            "Hem",
            math.cos(ang) * 2.3,
            4,
            math.sin(ang) * 2,
            1.25,
            8.6,
            1.2,
            i % 2 == 0 and "34292d" or "46373a",
            "Fabric",
            R(0, -ang, 0) * R(0, 0, 0.19)
        )
    end
    b("Dress", 0, 10, 0, 9, 4.4, 4.4, "3c3234", "Fabric", R(0, 0, pi / 2), false, "Cylinder")
    b("Neck", 0, 15, 0, 4, 1.4, 1.4, gray, "Slate", R(0, 0, pi / 2), false, "Cylinder")
    oval("Hair", 0, 16, -2, 9, 12, 4, "0f101d", "Fabric")
    for i = -7, 7 do
        b("Strand", i * 0.6, 11, -2.6, 0.65, 11 + i % 3, 1, "111222", "Fabric", R(0, 0, i * 0.036))
    end
    oval("Face", 0, 19, 0, 8.9, 9, 8, gray, "Slate")
    for _, s in { -1, 1 } do
        for i = 0, 3 do
            b("Lock", s * (4 + i * 0.35), 14 - i * 0.7, -i, 1, 11 + i * 0.6, 1.1, "101122", "Fabric", R(0, 0, s * 0.16))
        end
        oval("White", s * 1.88, 19.7, 3.52, 3.22, 3.55, 1.18, "fffad8", "Neon")
        oval("Pupil", s * 1.69, 19.45, 4.16, 0.49, 0.65, 0.19, "090912")
        b("Brow", s * 1.95, 21.68, 3.04, 3.25, 0.27, 0.58, "45444e", "Slate", R(0, 0, -s * 0.21))
        oval("Nostril", s * 0.28, 18.49, 4, 0.23, 0.32, 0.1, "1c1927")
        oval("Shoulder", s * 2.8, 13.65, 0, 2, 2.05, 2, "302936", "Fabric")
        b("Arm", s * 4, 8.2, 0.8, 12, 1, 1, gray, "Slate", R(0.14, 0, s * 1.77), false, "Cylinder")
        oval("Hand", s * 5.18, 2.28, 1.65, 1.5, 2, 1.55, gray)
        for i = -2, 2 do
            b("Finger", s * 5.18 + 0.29 * i, 1.05, 1.95, 0.24, 1.8, 0.31, gray, "Slate", R(-0.18, 0, i * 0.08))
        end
    end
    for i = -11, 11 do
        local t = i / 11
        local height = 1.58 - 1.12 * t * t
        local cf = CFrame.new(O + V(t * 3.77, 16.85 + 1.12 * t * t, -16 + 3.66 - 1.8 * t * t))
            * R(0, 0.88 * t, 0)
            * R(0, 0, 0.42 * t)
        local tooth = A.kit(m, cf)
        tooth("Smile", 0, 0, 0, 0.48, height, 0.39, "140f18")
        for _, s in { -1, 1 } do
            for _, side in { -1, 1 } do
                local p = tooth(
                    "Fang",
                    side * 0.08 + s * 0.035,
                    s * height * 0.25,
                    0.23,
                    0.09,
                    height * 0.49,
                    0.157,
                    "e2d8c5",
                    "Marble",
                    R(0, side * pi / 2, s == 1 and pi or 0)
                )
                p.Shape = Enum.PartType.Wedge
            end
        end
    end
    m.WorldPivot = C(O + V(0, 0, -16))
end
local function village(arena, b)
    local house = "e7d8bd"
    b("Meadow", 0, -2.3, 0, 260, 2, 240, "4f8057", "Grass")
    for _, s in { -1, 1 } do
        for i = -4, 4 do
            local h = 24 + math.abs(i % 3) * 4
            b("Pines", s * 61, h * 0.3, i * 14, 17, h, 18, "285249", "Grass", R(0, 0, 0.18 * i))
            b("Pines", i * 14, h * 0.3, s * 64, 18, h, 17, "2c5554", "Grass", R(0, 0, -0.18 * i))
        end
        b("Rear", s * 31, 10, -40, 23, 20, 8, "b8ad8f", "Concrete")
        b("Back", s * 24, 12, 42, 49, 24, 5, "af8871", "Brick")
        for i = 0, 3 do
            b("Sash", s * (6 + i * 10), 12, 39, 4, 5, 1, "74929a", "Glass")
        end
        for i = 0, 19 do
            b("Pediment", s * (i + 0.5), 24 + (20 - i) * 0.19, -33, 1, (20 - i) * 0.38, 4, house, "Concrete")
        end
    end
    b("Ayuntamiento", 0, 12, -37, 41, 24, 10, house, "Concrete")
    b("Cornice", 0, 24, -37, 43, 1, 12, "984938", "Brick")
    for _, s in { -1, 1 } do
        b("Gable", 10.5 * s, 28, -31, 23, 1.1, 3, "a24538", "Brick", R(0, 0, -s * 0.38))
        for i = 1, 3 do
            local x = i * 6 * s
            b("Window", x, 13, -31.85, 3.6, 5, 0.34, "538392", "Glass")
            b("Trim", x, 13, -31.52, 0.15, 5, 0.25, house)
            b("Column", x, 5, -30, 1.35, 10, 1.4, "fff1da", "Marble")
        end
        for j = 0, 3 do
            local x, z = s * 36, -27 + j * 17
            local h = 14 + (j % 3) * 3
            b("Home", x, h * 0.5, z, 15, h, 17, ({ "a4bfbc", "dca481", "c1a1a3", "a5aec8" })[j + 1], "Concrete")
            b("Roof", x, h, z, 17, 1.4, 17, "834840", "Brick")
            for _, k in { -1, 1 } do
                b("Pane", x - s * 7.6, 9, z + k * 4, 0.42, 4, 4, "fee1ac", "Glass")
            end
        end
        for i = 0, 9 do
            local x, z = s * (16 + i % 2 * 3), -20 + i * 3.5
            local person = A.kit(arena, C(O + V(x, 0.1, z)) * R(0, -s * 1.33, 0))
            local coat = ({ "497cb0", "823856", "608560", "ad6c29" })[1 + i % 4]
            local skin = ({ "efd1a4", "cd8d65", "956043" })[1 + i % 3]
            person("Shirt", 0, 2.9, 0, 2, 2, 1, coat, "Fabric")
            person("Head", 0, 4.6, 0, 1.48, 1.4, 1.4, skin)
            person("Hair", 0, 5.29, 0, 1.6, 0.46, 1.56, "37202a")
            for _, k in { -1, 1 } do
                person("Sleeve", k * 1.4, 2.9, 0, 0.75, 2, 1, coat)
                person("Leg", k * 0.5, 1, 0, 0.94, 2, 1, "27283b")
                person("Eye", k * 0.32, 4.64, 0.73, 0.13, 0.23, 0.08, ink)
            end
        end
    end
    b("Door", 0, 4, -31, 7, 8, 2, "553a33", "WoodPlanks")
    A.sign(b("Hall", 0, 19, -31, 29, 3, 0.7, house), "AYUNTAMIENTO", "382428")
    A.face(b, "Clock", 0, 25, -30, 3, 0.5, "f4dfb3", "Marble")
    b("Hand", 0, 26, -29.6, 0.23, 2, 0.18, ink)
    b("Hand", 0.7, 25, -29.6, 1.55, 0.23, 0.18, ink)
end
function Arena.build()
    local arena = A.model(workspace, "ArenaCeredy")
    arena.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
    local b = A.kit(arena, C(O))
    b("Floor", 0, -1, 0, 90, 2, 88, "988c83", "Pavement", nil, true)
    village(arena, b)
    b("Gallery", 0, 1.45, 20, 46, 3, 11, "442635", "Wood", nil, true)
    b("Velvet", 0, 3, 20, 44, 0.12, 10, "782447", "Fabric")
    for _, s in { -1, 1 } do
        b("Rail", s * 23, 7, 20, 1, 16, 12, ink, nil, nil, true).Transparency = 1
        b("Rail", 0, 7, 20 + s * 5.5, 47, 16, 1, ink, nil, nil, true).Transparency = 1
        for i = 0, 9 do
            b("Lantern", s * 14, 0.2, -14 + i * 2.8, 0.42, 0.4, 1, "ffe392", "Neon")
        end
    end
    for i, c in { brass, "47264b", "cb9269", "351433" } do
        A.disc(b, "Ring", 0, 0.06 * i, 1, 13 - i * 0.55, 0.075, c, i % 2 == 1 and "Metal" or "Fabric")
    end
    for i = 1, 6 do
        local x = (i - 3.5) * 7
        A.disc(b, "Seat" .. i, x, 3.11, 20, 2.6, 0.1, brass, "Metal")
        A.disc(b, "Pad" .. i, x, 3.19, 20, 2.38, 0.1, "291930", "Fabric")
    end
    A.light(b("Key", 0, 25, 1, 2, 0.4, 2, "ffeccc", "Neon"), "ffe3da", 37, 0.75).Parent.Transparency = 1
    A.light(b("Rim", 0, 17, -22, 1, 1, 1, rose, "Neon"), "e54eff", 26, 0.45).Parent.Transparency = 1
    A.light(b("Front", 0, 14, 23, 1, 0.3, 1, "ffd0ac", "Neon"), "ffced1", 27, 1.6).Parent.Transparency = 1
    widow(arena)
    local town = workspace:FindFirstChild("Pueblo")
    if town then
        local oldGuide = town:FindFirstChild("CeredyGuia")
        if oldGuide then
            oldGuide:Destroy()
        end

        -- Glowing violet guide chevrons leading from the Plaza sidewalk to Casa 2
        local oldArrows = town:FindFirstChild("FlechasCeredy")
        if oldArrows then
            oldArrows:Destroy()
        end
        local arrows = A.model(town, "FlechasCeredy")
        for i = 0, 3 do
            local x = -28 - i * 8
            local ak = A.kit(arrows, C(V(x, 0.14, -23)))
            local left = ak("FlechaI", 0, 0, -0.75, 2.2, 0.12, 0.55, "b066ff", "Neon")
            left.CFrame = C(V(x, 0.14, -23.75)) * R(0, math.rad(32), 0)
            left.CanCollide = false
            local right = ak("FlechaD", 0, 0, 0.75, 2.2, 0.12, 0.55, "b066ff", "Neon")
            right.CFrame = C(V(x, 0.14, -22.25)) * R(0, math.rad(-32), 0)
            right.CanCollide = false
        end
    end

    return arena
end

return Arena
