local V, C, R = Vector3.new, CFrame.new, CFrame.Angles
return function(parent)
    local model = Instance.new("Model")
    model.Name = "El Vigía"
    local bones = {}
    local function piece(size, color, neon)
        local p = Instance.new("Part")
        p.Anchored = true
        p.CanCollide = false
        p.CanTouch = false
        p.CanQuery = false
        p.Size = size
        p.Color = Color3.fromHex(color)
        p.Material = if neon then Enum.Material.Neon else Enum.Material.Metal
        p.Parent = model
        return p
    end
    local function bone(name, size, color)
        bones[name] = { part = piece(size, color) }
    end
    local function detail(name, cf, size, color, glow)
        table.insert(bones[name], { piece(size, color, glow), cf })
    end
    local function pose(name, cf)
        local group = bones[name]
        group.part.CFrame = cf
        for _, item in ipairs(group) do
            item[1].CFrame = cf * item[2]
        end
    end
    bone("chest", V(4, 6, 2.4), "161723")
    bone("head", V(3.9, 4.7, 2.6), "242432")
    detail("head", C(0, 0.1, -1.34), V(3.35, 4, 0.2), "c6c2a8")
    detail("head", C(0, -0.8, -1.5), V(0.23, 1.3, 0.15), "14111b")
    detail("chest", C(0, 0, -1.26), V(0.26, 5, 0.3), "ff6538", true)
    for _, s in { -1, 1 } do
        detail("head", C(s * 0.81, 0.61, -1.5) * R(0, 0, s * 0.33), V(0.81, 1.5, 0.18), "0e0e14")
        detail("head", C(s * 0.81, 0.53, -1.64), V(0.18, 0.38, 0.14), "ffa03c", true)
        detail("head", C(s * 1.6, 2.94, 0) * R(0, 0, -s * 0.32), V(0.29, 2.65, 0.35), "393647")
        for i = 0, 5 do
            detail(
                "chest",
                C(s * 1.23, 2.14 - i * 0.81, -1.36) * R(0, 0, -s * 0.36),
                V(2.15 - i * 0.12, 0.3, 0.28),
                "b1a992"
            )
        end
        bone("thigh" .. s, V(1.3, 5.6, 1.42), "2b2b36")
        bone("shin" .. s, V(0.86, 6.1, 1), "181c26")
        detail("shin" .. s, C(0, -2.8, -0.52), V(1.34, 0.66, 2.36), "181724")
        bone("arm" .. s, V(1.2, 6, 1.34), "383442")
        bone("fore" .. s, V(0.96, 6.8, 1.12), "161621")
        detail("fore" .. s, C(0, -3.6, 0), V(1.8, 1.8, 1.45), "252432")
        for j = -1, 1 do
            detail("fore" .. s, C(0.62 * j, -5, 0) * R(0.24, 0, 0.14 * j), V(0.31, 2.72, 0.35), "b1a992")
        end
    end
    for j = -3, 3 do
        detail("head", C(j * 0.34, -0.88 + math.abs(j) * 0.12, -1.57) * R(0, 0, 0.2 * j), V(0.31, 0.18, 0.2), "161420")
        detail("head", C(j * 0.34, -1.15 + math.abs(j) * 0.12, -1.61), V(0.14, 0.46, 0.12), "846a52")
    end
    for j = 0, 5 do
        detail("chest", C(0, j - 0.5 * 5, 1.31), V(0.7, 0.57, 0.45), "695a51")
    end
    for _, s in { -1, 1 } do
        for k = 0, 2 do
            detail("arm" .. s, C(0.53 * s, 2.25 - k * 0.53, 0.55) * R(0.7, 0, -s * 0.85), V(0.28, 1.85, 0.33), "61505c")
            detail("fore" .. s, C(0, 2.2 - k * 0.6, 0), V(1.09, 0.18, 1.26), "844438")
            detail(
                "fore" .. s,
                C((k - 1) * 0.62, -6.32, -0.51) * R(0.79, 0, (k - 1) * 0.14),
                V(0.16, 0.91, 0.2),
                "f4cb98"
            )
        end
    end
    local heart = Instance.new("PointLight")
    heart.Color = Color3.fromHex("ff612e")
    heart.Range = 11
    heart.Parent = bones.chest.part
    model.Parent = parent
    detail("head", C(0, 1.8, -0.5), V(5, 0.42, 4.2), "141828")
    detail("head", C(0, 2.38, 0), V(4.2, 0.95, 3.2), "202035")
    local visor = piece(V(3, 0.1, 0.2), "ff672f", true)
    for i = -1, 1 do
        detail("fore1", C(i * 0.42, -3.3, 1), V(0.18, 1.65 + i * 0.4, 0.2), "f2be5b")
        detail("fore1", C(i * 0.42 + 0.12, -4 + i * -0.2, 1), V(0.45, 0.22, 0.2), "bf8837")
    end
    local function draw(cf, t, charging)
        heart.Brightness = 1.5 + math.sin(t * 1.6)
        local hip = cf * C(0, 10.85 + 0.22 * math.cos(2 * t), 0)
        local chest = hip * R(if charging then -0.75 else -0.27, math.sin(t) * 0.18, 0) * C(0, 3, 0)
        pose("chest", chest)
        pose("head", chest * C(0, 5.36, -0.62) * R(0.08, 0, 0.24 * math.sin(t * 0.38)))
        visor.Size = V(3, if charging then 0.6 else 0.1, 0.2)
        visor.CFrame = bones.head.part.CFrame * C(0, 0.56, -1.7)
        for _, s in { -1, 1 } do
            local swing = s * math.sin(t)
            local thigh = hip * C(1.1 * s, 0, 0) * R(0.58 * swing + 0.15, 0, 0)
            pose("thigh" .. s, thigh * C(0, -2.8, 0))
            pose(
                "shin" .. s,
                thigh * C(0, -5.55, 0) * R(-0.27 - 0.56 * math.max(0, s * math.cos(t)), 0, 0) * C(0, -3, 0)
            )
            local arm = chest * C(2.6 * s, 2.62, 0) * R(-0.64 * swing, 0, s * 0.34)
            pose("arm" .. s, arm * C(0, -3, 0))
            pose("fore" .. s, arm * C(0, -6, 0) * R(0.76, 0, -s * 0.3) * C(0, -3.4, 0))
        end
    end
    return draw, model, bones.head.part
end
