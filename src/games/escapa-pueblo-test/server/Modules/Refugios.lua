local A = require(
    game:GetService("ServerScriptService")
        :WaitForChild("Games")
        :WaitForChild("EscapaPuebloTest")
        :WaitForChild("Modules").Arte
)
local P = require(
    game:GetService("ServerScriptService")
        :WaitForChild("Games")
        :WaitForChild("EscapaPuebloTest")
        :WaitForChild("Modules").Progreso
)
local V, C, R = Vector3.new, CFrame.new, CFrame.Angles
local M = {}
-- Jardineras junto a las fachadas y matas en la nieve, fuera de los cruces.
local hedges = {
    { 15, -89 },
    { 17, -57 },
    { 21, -40 },
    { 24.5, -14 },
    { 15, 34 },
    { 52.5, -57 },
    { 52.5, -10 },
    { 52.5, 36 },
    {
        52.5,
        57,
    },
    {
        17,
        90,
    },
}
local gold = {
    { 36, -87 },
    { 41, -75 },
    { 36, -56 },
    { 42, -34 },
    { 36, -11 },
    { 41, 0 },
    { 35, 11 },
    { 42, 33 },
    { 36, 49 },
    { 42, 85 },
    { 8, 28 },
    { 9, -30 },
    { 8, -65 },
    { 6, -93 },
}
local function bush(parent, v)
    local m = A.model(parent, "Arbusto")
    local rng = Random.new(4100 + v.X * 36 + v.Z * 7)
    local sidewalk = math.abs(v.X) > 49
    local plaza = v.Z == -14 and not sidewalk
    local b = A.kit(m, C(v))
    -- El borde bajo acompaña los canteros de la plaza sin frenar al jugador.
    if sidewalk then
        local border = math.sign(v.X) * 0.55
        b("Cantero", border, 0.58, 0, 6.88, 0.61, 10.7, "bd7962", "Brick")
        b("Borde", border, 0.92, 0, 7.02, 0.16, 10.85, "d5ebff", "Snow")
        b("Tierra", border, 1, 0, 6.48, 0.15, 10.16, "633b33", "Ground")
    elseif plaza then
        A.disc(b, "Cantero", 0, 0.58, 0, 4.5, 0.79, "bd7962", "Brick")
        A.disc(b, "Tierra", 0, 1, 0, 4.16, 0.18, "633b33", "Ground")
    else
        b("Ventisquero", 0, 0.04, 0, 10.65, 1.13, 11.85, "d0e2f2", "Snow", nil, false, "Ball")
    end
    local base = (sidewalk or plaza) and 0.83 or 0.12
    local function tuft(x, z, w, h, d, col, cap)
        local y = base + h * 0.4
        b("Follaje", x, y, z, w, h, d, col, "Grass", nil, false, "Ball")
        if cap then
            b(
                "Nieve",
                x + w * rng:NextNumber(-0.045, 0.045),
                y + h * 0.28,
                z,
                w * 0.87,
                h * 0.54,
                d * 0.87,
                "d5ebff",
                "Snow",
                nil,
                false,
                "Ball"
            )
        end
    end
    local angle = sidewalk and 0 or rng:NextNumber(0, math.pi)
    local width = sidewalk and 7.92 or 9.35
    tuft(0, 0, width, rng:NextNumber(5.45, 6.15) - base, 9.48, "23625a", true)
    for i = 1, 6 do
        local a = angle + i * math.pi / 3 + rng:NextNumber(-0.17, 0.17)
        local x = math.sin(a) * (sidewalk and 1.94 or 2.8)
        local z = math.cos(a) * (plaza and 2.79 or 3.46)
        local size = rng:NextNumber(4.12, 4.93)
        local h = rng:NextNumber(3.5, 5.16) - base * 0.65
        tuft(x, z, size, h, size, ({ "23625a", "307558", "286c55" })[rng:NextInteger(1, 3)], i % 3 ~= 0)
    end
    m.WorldPivot = C(v)
end
local function coin(parent, v)
    local m = A.model(parent, "Moneda de invierno")
    local cf = C(v + V(0, 2.28, 0))
    local b = A.kit(m, cf)
    A.face(b, "Oro", 0, 0, 0, 0.94, 0.31, "ffac26", "Metal")
    for _, s in { -1, 1 } do
        A.face(b, "Borde", 0, 0, 0.17 * s, 0.78, 0.08, "ffda45", "Neon")
        b("Estrella", 0, 0, 0.24 * s, 0.78, 0.78, 0.09, "e88e11", "Metal", R(0, 0, 0.785))
        b("Brillo", 0, 0, 0.30 * s, 0.35, 0.35, 0.06, "ffe893", "Neon", R(0, 0, 0.785))
    end
    m.WorldPivot = cf
    m:SetAttribute("Gira", true)
    return m
end
function M.spawn(n)
    n.bushes = {}
    n.coins = {}
    for _, side in { -1, 1 } do
        for _, pair in hedges do
            local v = V(side * pair[1], 0, pair[2])
            bush(n.world, v)
            table.insert(n.bushes, v)
        end
        for _, pair in gold do
            local v = V(side * pair[1], 0, pair[2])
            n.coins[v] = coin(n.world, v)
        end
    end
end
function M.update(n, p, d, r)
    local pos
    if r and not d.out and not d.won and r.Position.Y < 6.6 and r.Position.Y > 0 then
        pos = V(r.Position.X, 0, r.Position.Z)
    end
    local cover
    if pos then
        for _, v in n.bushes do
            if (pos - v).Magnitude <= 4.5 then
                cover = v
                break
            end
        end
        if p:GetAttribute("Perfil") then
            for v, m in n.coins do
                if (pos - v).Magnitude < 3.65 then
                    n.coins[v] = nil
                    m:Destroy()
                    P.award(p, "PuertaRoja", "Moneda")
                end
            end
        end
    end
    if d.bush ~= cover then
        d.bush = cover
        p:SetAttribute("Arbusto", cover)
        local battery = p.Character and p.Character:FindFirstChild("Batería")
        if battery then
            battery.Transparency = cover and 1 or 0
            local light = battery:FindFirstChildOfClass("PointLight")
            if light then
                light.Enabled = not cover
            end
        end
    end
end
return M
