local A = {}
local V, C, R = Vector3.new, CFrame.new, CFrame.Angles
local pi = math.pi
local function col(c)
    return typeof(c) == "Color3" and c or Color3.fromHex(c)
end
local function model(parent, name)
    local m = Instance.new("Model")
    m.Name = name
    m.Parent = parent
    return m
end
-- Las fachadas y figuras miran hacia +Z local.
local function kit(parent, origin, scale)
    local s = scale or 1
    return function(n, x, y, z, w, h, d, color, mat, rot, solid, shape)
        local p = Instance.new("Part")
        p.Name = n
        p.Anchored = true
        p.CanCollide = solid == true
        p.CanTouch = false
        p.CanQuery = p.CanCollide
        p.Size = V(w, h, d) * s
        p.Color = col(color)
        p.Material = Enum.Material[mat or "SmoothPlastic"]
        if shape then
            p.Shape = Enum.PartType[shape]
        end
        p.TopSurface = Enum.SurfaceType.Smooth
        p.BottomSurface = Enum.SurfaceType.Smooth
        p.CFrame = origin * C(x * s, y * s, z * s) * (rot or C())
        p.Parent = parent
        return p
    end
end
local function light(p, c, range, b)
    local l = Instance.new("PointLight")
    l.Range = range
    l.Color = col(c)
    l.Brightness = b
    l.Parent = p
    return l
end
local function sign(p, txt, color, _size)
    local g = Instance.new("SurfaceGui")
    g.Face = Enum.NormalId.Back
    g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
    g.PixelsPerStud = 32
    g.LightInfluence = 0.12
    g.Parent = p
    local t = Instance.new("TextLabel")
    t.Text = txt
    t.TextColor3 = col(color or "fff1bc")
    t.Size = UDim2.fromScale(0.95, 0.92)
    t.Position = UDim2.fromScale(0.025, 0.04)
    t.TextScaled = true
    t.Font = Enum.Font.GothamBlack
    t.BackgroundTransparency = 1
    t.Parent = g
    return t
end
local function disc(b, n, x, y, z, r, h, c, mat, solid)
    return b(n, x, y, z, h, r * 2, r * 2, c, mat, R(0, 0, pi / 2), solid, "Cylinder")
end
local function face(b, n, x, y, z, r, h, c, mat)
    return b(n, x, y, z, h, r * 2, r * 2, c, mat, R(0, pi / 2, 0), false, "Cylinder")
end
local ink = "20182a"
local gold = "ffbc36"
function A.figura(parent, origin, s, red, variant)
    local m = model(parent, red and "El Señor Rojo" or "Espantapájaros")
    local b = kit(m, origin, s)
    local coat = red and "ce1025" or (variant == 2 and "43305a" or variant == 3 and "245453" or "763d2c")
    local hat = red and "bf1021" or "382033"
    local skin = red and "c2ccdb" or "db893d"
    local cloth = red and "SmoothPlastic" or "Fabric"
    for _, i in { -1, 1 } do
        b(
            "Pantalón",
            0.51 * i,
            red and 1.08 or 1.52,
            0,
            0.98,
            red and 1.88 or 1.1,
            0.98,
            red and "eb1824" or "312338",
            cloth
        )
        if not red then
            b("Canilla", 0.51 * i, 0.63, 0, 0.91, 0.94, 0.94, "37223b", cloth)
        end
        b("Bota", 0.51 * i, 0.17, 0.12, 1, 0.34, 1.24, ink)
        if red then
            b("Manga", 1.52 * i, 2.92, 0, 0.97, 2.02, 1, coat, cloth, R(0, 0, i * 0.06))
        else
            b("Manga", 1.52 * i, 3.43, 0, 1.01, 1.12, 1.07, coat, cloth)
            b("Antebrazo", 1.54 * i, 2.48, 0, 0.96, 1.1, 0.99, coat, cloth)
        end
        b("Puño", 1.57 * i, 2.05, 0, 0.99, 0.16, 1.02, red and "801627" or ink)
        b("Mano", 1.57 * i, 1.83, 0, 0.87, 0.38, 0.87, skin, cloth)
        if not red then
            for j = -1, 1 do
                b("Paja", 1.57 * i + 0.21 * j, 1.4, 0, 0.1, 0.71, 0.12, "f4bb64", "Wood", R(0, 0, 0.17 * j))
            end
        end
    end
    b("Traje", 0, 3, 0, 2, 2, 1, coat, cloth)
    b("Cinturón", 0, 2.08, 0, 2.03, 0.12, 1.03, red and "831329" or ink)
    b("Camisa", 0, 3.52, 0.51, 0.7, 0.96, 0.045, red and "fff6e0" or "bd2432", cloth)
    for _, i in { -1, 1 } do
        b("Solapa", 0.37 * i, 3.32, 0.56, 0.31, 1.32, 0.08, red and "94162b" or "522536", cloth, R(0, 0, -0.41 * i))
        b("Ribete", 0.48 * i, 3.31, 0.61, 0.053, 1.41, 0.06, ink, nil, R(0, 0, -0.41 * i))
    end
    if red then
        b("Corbata", 0, 3.46, 0.61, 0.17, 0.91, 0.08, "9e1125")
        b("Nudo", 0, 3.85, 0.63, 0.22, 0.22, 0.08, "7e0f1c", nil, R(0, 0, 0.785))
        b("Pañuelo", 0.78, 3.49, 0.58, 0.37, 0.13, 0.08, "fff1cb")
        for j = 1, 2 do
            face(b, "Botón", 0, 2.14 + j * 0.21, 0.53, 0.06, 0.08, gold, "Metal")
        end
    else
        b("Parche", -0.64, 2.69, 0.53, 0.47, 0.45, 0.04, "a3a24f", "Fabric", R(0, 0, -0.21))
        for j = 1, 4 do
            b("Cuadros", 0, 3 + j * 0.21, 0.55, 0.71, 0.05, 0.03, ink)
        end
    end
    disc(b, "Cuello", 0, 4.04, 0, 0.42, 0.22, skin, cloth)
    if red then
        disc(b, "Cabeza", 0, 4.75, 0, 0.84, 1.32, skin)
    else
        b("Saco", 0, 4.76, 0, 1.72, 1.45, 1.36, skin, "Fabric")
    end
    for _, i in { -1, 1 } do
        local x = 0.37 * i
        face(b, "Ojo", x, 4.93, 0.79, red and 0.327 or 0.20, 0.113, ink)
        if red then
            face(b, "Cristal", x, 4.93, 0.862, 0.276, 0.054, "ffcf50", "Neon")
            b("Reflejo", x, 4.93, 0.894, 0.046, 0.47, 0.02, "fffadc", "Neon", R(0, 0, 0.4))
            b("Patilla", 0.72 * i, 4.95, 0.4, 0.045, 0.052, 0.82, ink)
        else
            face(b, "Ascua", x, 4.93, 0.858, 0.06, 0.02, "ff651c", "Neon")
            for k = -2, 2 do
                b("Costura", x + 0.095 * k, 5.11 - 0.022 * k * k, 0.8, 0.03, 0.19, 0.04, ink, nil, R(0, 0, -k * 0.49))
            end
        end
    end
    if red then
        b("Puente", 0, 4.95, 0.84, 0.17, 0.055, 0.05, ink)
        face(b, "Boca", 0, 4.37, 0.85, 0.085, 0.045, ink)
    else
        for j = -6, 6 do
            local y = 4.28 + 0.006 * j * j
            b("Sonrisa", j * 0.115, y, 0.703, 0.156, 0.055, 0.04, ink, nil, R(0, 0, 0.093 * j))
            b("Hilo", j * 0.115, y, 0.732, 0.031, 0.17, 0.034, "371d28", nil, R(0, 0, 0.35 * (-1) ^ j))
        end
    end
    disc(b, "Ala", 0, 5.42, 0, red and 1.29 or 1.54, 0.12, hat, cloth)
    disc(b, "Sombrero", 0, 5.79, 0, 0.92, 0.72, hat, cloth)
    disc(b, "Cinta", 0, 5.58, 0, 0.934, 0.18, ink)
    if not red then
        b("Remiendo", 0.29, 5.87, 0.9, 0.34, 0.33, 0.025, "94a755", "Fabric", R(0, 0, 0.18))
    end
    m.WorldPivot = origin
    return m
end
A.kit = kit
A.model = model
A.disc = disc
A.sign = sign
A.light = light
A.face = face
return A
