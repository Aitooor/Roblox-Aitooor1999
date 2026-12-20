local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local A = require(
    game:GetService("ServerScriptService")
        :WaitForChild("Games")
        :WaitForChild("EscapaPuebloTest")
        :WaitForChild("Modules").Arte
        :Clone()
)
local C, R = CFrame.new, CFrame.Angles
local pi = math.pi
local ink, gold, bone = "180f27", "ffc45c", "fff0cd"
local colors = {
    { "8e1032", "f53640", "ffb537" },
    { "472670", "ab5cf6", "8dfaff" },
    { "175469", "58cee5", "abfff0" },
    { "5c3225", "fc7516", "ffcc44" },
    { "101a41", "4663bf", "65ffeb" },
}
local partida = ReplicatedStorage:FindFirstChild("Partida")
local function rankInfo(escapes)
    if escapes >= 7 then
        return "LEYENDA", Color3.fromRGB(255, 118, 224)
    elseif escapes >= 3 then
        return "AURA 67", Color3.fromRGB(255, 205, 82)
    elseif escapes >= 1 then
        return "EXPLORADOR", Color3.fromRGB(110, 232, 255)
    end
    return "NOVATO", Color3.fromRGB(235, 240, 255)
end
local function updateTitle(p)
    local ch = p.Character
    local head = ch and ch:FindFirstChild("Head")
    if not head then
        return
    end
    local gui = head:FindFirstChild("TituloAura")
    if not gui then
        gui = Instance.new("BillboardGui")
        gui.Name = "TituloAura"
        gui.Size = UDim2.fromOffset(170, 44)
        gui.StudsOffset = Vector3.new(0, 2.7, 0)
        gui.MaxDistance = 55
        gui.AlwaysOnTop = false
        gui.LightInfluence = 0
        gui.Adornee = head

        local rankLabel = Instance.new("TextLabel")
        rankLabel.Name = "Rango"
        rankLabel.BackgroundTransparency = 1
        rankLabel.Size = UDim2.fromScale(1, 0.56)
        rankLabel.Position = UDim2.fromScale(0, 0)
        rankLabel.Font = Enum.Font.GothamBlack
        rankLabel.TextScaled = true
        rankLabel.TextStrokeTransparency = 0.25
        rankLabel.TextStrokeColor3 = Color3.fromRGB(18, 12, 30)
        rankLabel.Parent = gui

        local streakLabel = Instance.new("TextLabel")
        streakLabel.Name = "Racha"
        streakLabel.BackgroundTransparency = 1
        streakLabel.Size = UDim2.fromScale(1, 0.44)
        streakLabel.Position = UDim2.fromScale(0, 0.56)
        streakLabel.Font = Enum.Font.GothamBold
        streakLabel.TextScaled = true
        streakLabel.TextColor3 = Color3.fromRGB(255, 168, 76)
        streakLabel.TextStrokeTransparency = 0.3
        streakLabel.TextStrokeColor3 = Color3.fromRGB(18, 12, 30)
        streakLabel.Parent = gui

        gui.Parent = head
    end
    local stats = p:FindFirstChild("leaderstats")
    local escapesVal = stats and stats:FindFirstChild("Escapes")
    local escapes = escapesVal and escapesVal.Value or 0
    local streak = p:GetAttribute("RachaEscapes") or 0
    local title, color = rankInfo(escapes)

    local rankLabel = gui:FindFirstChild("Rango")
    if rankLabel then
        rankLabel.Text = title
        rankLabel.TextColor3 = color
        if streak > 0 then
            rankLabel.Size = UDim2.fromScale(1, 0.56)
            rankLabel.Position = UDim2.fromScale(0, 0)
        else
            rankLabel.Size = UDim2.fromScale(1, 0.62)
            rankLabel.Position = UDim2.fromScale(0, 0.19)
        end
    end
    local streakLabel = gui:FindFirstChild("Racha")
    if streakLabel then
        streakLabel.Visible = streak > 0
        if streak > 0 then
            streakLabel.Text = "🔥 x" .. streak
        end
    end
    gui.Enabled = partida ~= nil and partida:GetAttribute("Fase") == "Plaza"
end
local function watchPlayer(p)
    p.CharacterAdded:Connect(function(ch)
        if ch:WaitForChild("Head", 5) then
            updateTitle(p)
        end
    end)
    p:GetAttributeChangedSignal("RachaEscapes"):Connect(function()
        updateTitle(p)
    end)
    task.spawn(function()
        local stats = p:WaitForChild("leaderstats", 15)
        local escapes = stats and stats:WaitForChild("Escapes", 15)
        if escapes then
            escapes.Changed:Connect(function()
                updateTitle(p)
            end)
            updateTitle(p)
        end
    end)
    if p.Character then
        task.spawn(function()
            local ch = p.Character
            if ch and (ch:FindFirstChild("Head") or ch:WaitForChild("Head", 5)) then
                updateTitle(p)
            end
        end)
    end
end
for _, p in Players:GetPlayers() do
    watchPlayer(p)
end
Players.PlayerAdded:Connect(watchPlayer)
task.spawn(function()
    local state = partida or ReplicatedStorage:WaitForChild("Partida", 30)
    if not state then
        return
    end
    partida = state
    local function refreshAll()
        for _, p in Players:GetPlayers() do
            updateTitle(p)
        end
    end
    state:GetAttributeChangedSignal("Fase"):Connect(refreshAll)
    refreshAll()
end)
return function(ch, id, preview)
    local old = ch:FindFirstChild("Disfraz")
    if old then
        old:Destroy()
    end
    local head = ch:FindFirstChild("Head")
    local body = ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso")
    if not head or not body then
        return
    end
    for _, item in ch:GetChildren() do
        if item:IsA("Accessory") and item:FindFirstChild("Handle") then
            local part = item.Handle
            local prev = part:GetAttribute("Antes")
            if id == 0 and prev then
                part.Transparency = prev
                part:SetAttribute("Antes", nil)
            elseif id ~= 0 and (part.Position - head.Position).Magnitude < 2.6 and not prev then
                part:SetAttribute("Antes", part.Transparency)
                part.Transparency = 1
            end
        end
    end
    if id == 0 or not head or not body then
        return
    end
    local model = A.model(ch, "Disfraz")
    local coat, trim, jewel = table.unpack(colors[id])
    local function tailor(base, scale)
        local raw = A.kit(model, base.CFrame * C(0, 0, 0) * R(0, pi, 0), scale)
        return function(...)
            local part = raw(...)
            if not preview then
                part.Anchored = false
                part.Massless = true
                local joint = Instance.new("WeldConstraint")
                joint.Parent = part
                joint.Part0 = base
                joint.Part1 = part
            end
            return part
        end
    end
    local headScale = math.clamp(math.max(head.Size.X * 0.56, head.Size.Y * 0.96), 0.95, 1.32)
    local b = tailor(head, headScale)
    local q = tailor(body, math.clamp(math.max(body.Size.X * 0.53, body.Size.Z * 0.9), 0.94, 1.35))
    local function gem(base, x, y, z, size, color)
        return base("Gema", x, y, z, size, size, 0.12, color, "Neon", R(0, 0, pi / 4))
    end
    local function orb(base, x, y, z, w, h, d, c, mat)
        return base("Óvalo", x, y, z, w, h, d, c, mat, nil, false, "Ball")
    end
    local function cap(y, r, h, c, x)
        return A.disc(b, "Sombrero", x or 0, y, 0, r, h, c, "Fabric")
    end
    -- Pechera, cuello, hombreras, abrigo y puños articulados.
    q("Casaca", 0, -0.21, 0, 2.13, 1.83, 1.31, coat, "Fabric")
    q("Faja", 0, -0.91, 0, 2.17, 0.32, 1.37, ink, "Fabric")
    q("Broche", 0, -0.92, 0.73, 0.51, 0.33, 0.13, gold, "Metal")
    q("Paño", 0, 0.42, -0.48, 2.28, 0.71, 0.57, trim, "Fabric", R(-0.39, 0, 0))
    for _, s in { -1, 1 } do
        q("Solapa", s * 0.41, 0.1, 0.72, 0.56, 1.39, 0.13, trim, "Fabric", R(0, 0, -s * 0.52))
        q("Bordado", s * 0.59, 0.07, 0.81, 0.072, 1.42, 0.08, jewel, "Metal", R(0, 0, -s * 0.52))
        q("Hombrera", s * 1.19, 0.51, 0.03, 0.74, 0.45, 1.28, coat, "Fabric", R(0, 0, -s * 0.19))
        q("Charretera", s * 1.24, 0.56, 0.63, 0.61, 0.15, 0.16, jewel, "Metal", R(0, 0, -s * 0.19))
        local side = s > 0 and "Left" or "Right"
        local arm = ch:FindFirstChild(side .. "LowerArm") or ch:FindFirstChild(side .. " Arm")
        if arm then
            local sleeve = tailor(arm, math.clamp(arm.Size.X, 0.69, 1.13))
            sleeve("Brazal", 0, -0.13, 0, 1.05, 0.54, 1.11, coat, "Fabric")
            sleeve("Ribete", 0, -0.37, 0, 1.1, 0.13, 1.15, jewel, "Metal")
        end
    end
    for k = -2, 2 do
        local h = 2.47 + math.abs(k) * 0.14
        local x = k * 0.51
        q("Faldón", x, -0.83, -0.89, 0.57, h, 0.19, k % 2 == 0 and coat or trim, "Fabric", R(0.18, 0, 0.09 * k))
        q("Banda", x + 0.057 * k, -0.81 - h * 0.44, -1.13, 0.54, 0.13, 0.14, jewel, "Metal", R(0.18, 0, 0.09 * k))
    end
    gem(q, 0, 0.37, 0.89, 0.39, jewel)
    if id == 1 then
        -- Antifaz de cuervo con pico de oro y galera.
        orb(b, 0, 0.04, 0, 2.19, 1.89, 2.12, ink, "Fabric")
        cap(0.72, 1.54, 0.17, ink)
        cap(1.27, 0.95, 1.02, coat)
        cap(1.81, 1.03, 0.14, trim)
        cap(0.98, 0.99, 0.28, trim)
        gem(b, 0, 0.99, 1.02, 0.29, gold)
        for _, s in { -1, 1 } do
            A.face(b, "Monóculo", s * 0.47, 0.19, 0.95, 0.415, 0.14, gold, "Metal")
            A.face(b, "Cristal", s * 0.47, 0.19, 1.07, 0.336, 0.12, "53152c")
            orb(b, s * 0.47, 0.19, 1.17, 0.12, 0.34, 0.09, "ff492f", "Neon")
            b("Ceja", s * 0.52, 0.57, 1.17, 0.91, 0.115, 0.17, gold, "Metal", R(0, 0, s * 0.22))
            q("Cuello", s * 0.95, 0.94, -0.49, 0.49, 1.47, 0.32, coat, "Fabric", R(0, 0, -s * 0.36))
        end
        for j = 1, 4 do
            b(
                "Pico",
                0,
                -0.038 - 0.094 * j,
                1.03 + 0.14 * j,
                0.65 - j * 0.117,
                0.44 - j * 0.057,
                0.27,
                "ef9f43",
                "Metal",
                R(0.34, 0, 0)
            )
            b(
                "Pluma",
                -0.71 - j * 0.09,
                1.31 + j * 0.15,
                0.47,
                0.19,
                0.79,
                0.16,
                j % 2 == 0 and trim or "eeaf59",
                "Fabric",
                R(0, 0, 0.61)
            )
        end
    elseif id == 2 then
        -- Sombrero torcido con media luna, trenzas y frascos.
        orb(b, 0, 0.06, 0, 2.21, 1.82, 2.09, "251938", "Fabric")
        cap(0.69, 1.63, 0.15, coat)
        cap(0.77, 1.68, 0.06, trim)
        for k = 0, 5 do
            cap(0.88 + k * 0.224, 1.03 - k * 0.15, 0.29, coat, -0.022 * k * k)
        end
        cap(0.99, 1.04, 0.23, trim)
        A.face(b, "Luna", 0, 1.27, 1.04, 0.34, 0.075, gold, "Neon")
        A.face(b, "Sombra", 0.13, 1.36, 1.086, 0.29, 0.07, coat)
        for _, s in { -1, 1 } do
            orb(b, 0.41 * s, 0.11, 0.974, 0.26, 0.41, 0.14, jewel, "Neon")
            for k = 1, 4 do
                orb(
                    b,
                    s * (0.91 + 0.07 * (k % 2)),
                    0.55 - k * 0.31,
                    0.54,
                    0.49,
                    0.51,
                    0.54,
                    k % 2 == 0 and "9459cf" or "613490",
                    "Fabric"
                )
            end
            gem(b, s * 0.96, -0.85, 0.59, 0.24, gold)
            orb(q, 0.77 * s, -0.76, 0.81, 0.31, 0.36, 0.29, jewel, "Neon")
            q("Tapón", 0.77 * s, -0.55, 0.81, 0.19, 0.13, 0.19, gold, "Wood")
        end
        b("Sonrisa", 0, -0.36, 0.996, 0.35, 0.049, 0.064, trim)
    elseif id == 3 then
        -- Corona de hielo, máscara de calavera y bufanda.
        orb(b, 0, 0.14, -0.09, 2.39, 2.23, 2.21, coat, "Fabric")
        orb(b, 0, 0.04, 0.55, 1.95, 1.72, 1.29, bone)
        for _, s in { -1, 1 } do
            orb(b, 0.408 * s, 0.16, 1.11, 0.64, 0.61, 0.22, ink)
            gem(b, s * 0.408, 0.155, 1.25, 0.195, jewel)
            for k = 1, 3 do
                q(
                    "Cristal",
                    s * (1.07 + k * 0.159),
                    0.66 + 0.12 * k,
                    -0.41,
                    0.27,
                    1.41,
                    0.35,
                    k == 2 and jewel or trim,
                    "Glass",
                    R(0, 0, -s * (0.14 + 0.17 * k))
                )
            end
        end
        for k = -2, 2 do
            b("Corona", k * 0.41, 1.12 - 0.085 * math.abs(k), 0.61, 0.28, 0.74, 0.29, trim, "Metal")
            gem(b, k * 0.41, 1.53 - 0.085 * math.abs(k), 0.67, 0.24, jewel)
            b("Dientes", k * 0.201, -0.51, 1.08, 0.153, 0.34, 0.19, bone)
        end
        cap(0.89, 1.09, 0.25, gold)
        gem(b, 0, 1.09, 1.14, 0.3, ink)
        A.disc(q, "Gola", 0, 0.73, 0, 1.17, 0.28, trim, "Fabric")
    elseif id == 5 then
        -- Ciervo de Medianoche. Cornamenta de hielo y máscara con filigrana dorada.
        orb(b, 0, 0.09, 0, 2.21, 2.02, 2.05, coat, "Fabric")
        orb(b, 0, -0.27, 0.91, 1.38, 0.96, 0.79, "d9eaff")
        orb(b, 0, -0.13, 1.29, 0.48, 0.32, 0.23, "ff4a74", "Neon")
        gem(b, 0, 0.63, 0.99, 0.38, gold)
        for _, s in { -1, 1 } do
            b("Oreja", 1.06 * s, 0.57, 0, 0.47, 0.98, 0.39, trim, "Fabric", R(0, 0, -s * 0.96))
            b("Interior", 1.06 * s, 0.57, 0.2, 0.29, 0.64, 0.09, "dbcbff", nil, R(0, 0, -s * 0.96))
            b("Órbita", 0.52 * s, 0.19, 0.97, 0.68, 0.47, 0.16, gold, "Metal", R(0, 0, s * 0.27))
            b("Máscara", 0.52 * s, 0.19, 1.09, 0.55, 0.38, 0.12, ink, nil, R(0, 0, s * 0.27))
            b("Luz", 0.52 * s, 0.2, 1.17, 0.35, 0.13, 0.08, jewel, "Neon", R(0, 0, s * 0.27))
            b("Asta", 0.92 * s, 1.31, -0.09, 0.22, 1.92, 0.26, "ceeaff", "Metal", R(0, 0, -s * 0.61))
            for j = 1, 3 do
                local x = s * (0.61 + 0.31 * j)
                local y = 1.31 + 0.28 * j
                b("Hielo", x, y, 0, 0.16, 0.79, 0.21, "d7f5ff", "Metal", R(0, 0, 0.16 * s))
                gem(b, x, y + 0.4, 0.1, 0.17, jewel)
            end
            for k = 1, 3 do
                orb(q, s * (0.81 + 0.29 * k), 0.72 - 0.07 * k, 0.02, 0.64, 0.59, 1.35, "d5ecff", "Fabric")
            end
            orb(q, s * 0.81, -0.74, 0.78, 0.27, 0.27, 0.27, gold, "Metal")
        end
        A.disc(q, "Bufanda", 0, 0.73, 0, 1.21, 0.33, "de294c", "Fabric")
    else
        -- Calabaza acanalada con sonrisa tallada y espigas.
        for j = 1, 10 do
            local a = j * pi / 5
            orb(
                b,
                0.69 * math.cos(a),
                0.08,
                0.69 * math.sin(a),
                1.01,
                2.09,
                1.01,
                j % 2 == 0 and "df5314" or trim,
                "Fabric"
            )
        end
        b("Tallo", 0.1, 1.24, 0, 0.34, 0.74, 0.37, "517136", "Wood", R(0, 0, -0.32))
        orb(b, -0.37, 1.16, 0.1, 0.91, 0.25, 0.56, "84ad48", "Grass")
        for _, s in { -1, 1 } do
            b("Ojo", s * 0.465, 0.24, 1.13, 0.62, 0.34, 0.17, ink, nil, R(0, 0, s * 0.33))
            b("Ascua", s * 0.465, 0.22, 1.237, 0.43, 0.19, 0.075, jewel, "Neon", R(0, 0, s * 0.33))
            for k = 1, 4 do
                q(
                    "Paja",
                    s * (1.02 + 0.141 * k),
                    0.74 + 0.058 * k,
                    -0.24,
                    0.125,
                    0.97,
                    0.18,
                    k % 2 == 0 and "edbf63" or "c78938",
                    "Wood",
                    R(0, 0, -s * 0.19 * k)
                )
            end
        end
        for j = -3, 3 do
            b(
                "Boca",
                j * 0.213,
                -0.51 + j * j * 0.029,
                1.13 - j * j * 0.018,
                0.236,
                j % 2 == 0 and 0.19 or 0.29,
                0.125,
                ink
            )
            if j % 2 == 0 then
                b("Diente", j * 0.213, -0.51 + j * j * 0.029, 1.22 - j * j * 0.018, 0.115, 0.144, 0.076, jewel, "Neon")
            end
        end
        A.disc(q, "Bufanda", 0, 0.7, 0, 1.12, 0.36, "557433", "Fabric")
    end
    model.WorldPivot = body.CFrame
    return model
end
