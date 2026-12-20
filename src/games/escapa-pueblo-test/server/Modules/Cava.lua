local A = require(
    game:GetService("ServerScriptService")
        :WaitForChild("Games")
        :WaitForChild("EscapaPuebloTest")
        :WaitForChild("Modules").Arte
)
local R, V = CFrame.Angles, Vector3.new
local pi = math.pi
local cellar = {}
local rust = "7c493c"
local iron = "36414a"
local function tube(b, x, y, z, w, r, c, rot)
    return b("Tubería", x, y, z, w, r, r, c or iron, "Metal", rot, false, "Cylinder")
end
function cellar.wall(m, cf, id, storeroom)
    local b = A.kit(m, cf)
    if storeroom or id % 3 == 1 then
        b("Boca de túnel", 0, 5.75, 0.54, 11, 11.28, 0.1, "080a14")
        for _, s in { -1, 1 } do
            b("Piedra", s * 5.82, 5.89, 0.84, 1.1, 11.78, 0.93, "303039", "Slate")
            b("Travesaño", 0, 5.91 + s * 4.85, 1.26, 12.6, 0.54, 0.56, rust, "CorrodedMetal")
        end
        b("Dintel", 0, 11.79, 0.87, 13, 1.27, 1, "383b46", "Slate")
        for j = -4, 4 do
            tube(b, j * 1.27, 5.43, 1.06, 10.79, 0.28, "524044", R(0, 0, pi / 2))
        end
        local x = (id % 2 == 0 and -1 or 1) * 1.28
        for _, s in { -1, 1 } do
            local eye = A.face(b, "Vigía", x + s * 0.61, 5.91, 0.68, 0.149, 0.055, "ff6033", "Neon")
            if s == 1 then
                A.light(eye, "ff381b", 7, 0.48)
            end
        end
        if id % 2 == 0 then
            for _, s in { -1, 1 } do
                b("Tablón", 0, 4.01 + s * 0.73, 1.63, 12, 0.91, 0.34, "593b32", "Wood", R(0, 0, 0.26 * s))
            end
        end
    else
        for _, height in { 4.1, 6.1 } do
            tube(b, 0, height, 1.03, 22, 0.77, rust)
            for i = -1, 1 do
                tube(b, i * 8, height, 1.03, 0.58, 0.97, iron)
            end
        end
        for i = 1, 8 do
            local a = i * pi / 4
            b(
                "Válvula",
                1.38 * math.sin(a),
                6.1 + 1.38 * math.cos(a),
                1.86,
                1.21,
                0.26,
                0.28,
                "b93929",
                "Metal",
                R(0, 0, -a)
            )
        end
        A.face(b, "Eje", 0, 6.1, 1.73, 0.48, 0.62, "912b27", "Metal")
        for i = 0, 2 do
            b("Radio", 0, 6.1, 1.86, 2.56, 0.13, 0.18, "ad3434", "Metal", R(0, 0, i * pi / 3))
        end
        for j = 1, 9 do
            local h = 0.8 + (j * 7 + id) % 5
            local p =
                b("Filtración", j * 1.5 - 8, 15.58 - h / 2, 0.43, 0.32 + (j % 3) * 0.31, h, 0.025, "172529", "Slate")
            p.Transparency = 0.38
        end
    end
end
function cellar.ceiling(m, cf, id)
    local b = A.kit(m, cf)
    for _, x in { -6, -4.7 } do
        tube(b, x, 15.16, 0, 22, 0.86, x == -6 and rust or iron, R(0, math.pi / 2, 0))
        tube(b, x, 15.16, 4, 0.65, 1.12, "474b51", R(0, math.pi / 2, 0))
    end
    b("Soporte", 0, 15.08, 0, 22, 0.48, 0.46, "282429", "CorrodedMetal")
    local color = id % 4 == 1 and "ff492f" or "76bcc4"
    local fixture = b("Luz de emergencia", 0, 14.63, 0, 4.38, 0.34, 0.68, color, "Neon")
    local l = A.light(fixture, color, 24, id % 4 == 1 and 1.21 or 1.37)
    if id % 3 == 1 then
        l.Name = "Falla"
    end
    for j = -2, 2 do
        b("Jaula", j * 0.93, 14.6, 0, 0.15, 0.63, 0.89, "27212a", "Metal")
    end
    if id % 3 ~= 1 then
        for j = 1, 2 do
            local h = (id + j * 3) % 5 + 3
            for k = 1, h do
                local rot = R(0, math.pi / 2 * (k % 2), 0)
                for _, s in { -1, 1 } do
                    local off = rot:VectorToWorldSpace(V(0.195 * s, 0, 0))
                    b("Cadena", 6 + j + off.X, 15.71 - 0.78 * k, 2 * j + off.Z, 0.105, 0.81, 0.105, "644f45", "Metal")
                    b("Cadena", 6 + j, 15.71 - 0.78 * k + s * 0.39, 2 * j, 0.48, 0.11, 0.12, "6d5443", "Metal", rot)
                end
            end
        end
    end
    local puddle = A.disc(b, "Humedad", 4, 0.021, -4, 2.55, 0.04, "14242e", "Glass")
    puddle.Transparency = 0.34
    puddle.Reflectance = 0.19
end
return cellar
