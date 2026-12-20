local input = game:GetService("UserInputService")
local tween = game:GetService("TweenService")
local debris = game:GetService("Debris")
local I = require(
    game:GetService("ReplicatedStorage")
        :WaitForChild("Games")
        :WaitForChild("EscapaPuebloTest")
        :WaitForChild("Idiomas")
)
local V, C, R = Vector3.new, CFrame.new, CFrame.Angles
local lime = Color3.fromHex("c4ff47")
local pink = Color3.fromHex("ff497e")
local yellow = Color3.fromHex("ffd45a")
local function toast()
    local model = Instance.new("Model")
    model.Name = "Pan con patas"
    local function block(size, pos, tint)
        local p = Instance.new("Part")
        p.Anchored = true
        p.CanTouch = false
        p.CanCollide = false
        p.CanQuery = false
        p.CastShadow = false
        p.Size = size
        p.CFrame = C(pos)
        p.Material = Enum.Material.SmoothPlastic
        p.Color = Color3.fromHex(tint)
        p.Parent = model
        return p
    end
    local body = block(V(2.5, 2, 0.8), V(0, 0, 0), "dc6517")
    model.PrimaryPart = body
    block(V(2.18, 1.8, 0.85), V(0, 0, 0), "ffd35a").Material = Enum.Material.Neon
    block(V(0.72, 0.24, 0.14), V(0, -0.52, -0.47), "381344")
    for _, s in { -1, 1 } do
        block(V(1.7, 0.88, 0.86), V(0.5 * s, 0.82, 0), "ffb22f").Shape = Enum.PartType.Ball
        block(V(0.65, 0.77, 0.24), V(0.55 * s, 0.2, -0.48), "ffffff").Shape = Enum.PartType.Ball
        block(V(0.31, 0.43, 0.16), V(0.48 * s, 0.17, -0.62), "1c1536").Shape = Enum.PartType.Ball
        block(V(0.24, 0.65, 0.25), V(0.68 * s, -1.23, 0), "391a38")
        block(V(0.71, 0.42, 0.9), V(0.68 * s, -1.56, -0.1), "ff2857")
    end
    return model
end
return function(gui, panel, net)
    local controls = Instance.new("Frame")
    controls.BackgroundTransparency = 1
    controls.Size = UDim2.fromScale(1, 1)
    controls.Visible = false
    controls.Parent = gui
    local vignette = Instance.new("Frame")
    vignette.Name = "Vignette"
    vignette.Size = UDim2.fromScale(1, 1)
    vignette.BackgroundTransparency = 1
    vignette.ZIndex = 0
    vignette.Parent = controls
    local vStroke = Instance.new("UIStroke")
    vStroke.Thickness = 0
    vStroke.Transparency = 1
    vStroke.Color = pink
    vStroke.Parent = vignette
    local phaseBanner = panel(controls, "FaseBanner", 0, 152, 420, 62, 24)
    phaseBanner.Font = Enum.Font.GothamBlack
    phaseBanner.BackgroundTransparency = 0.08
    phaseBanner.Visible = false
    phaseBanner.ZIndex = 4
    local phaseSub = Instance.new("TextLabel")
    phaseSub.Name = "Sub"
    phaseSub.Size = UDim2.new(1, -16, 0, 18)
    phaseSub.Position = UDim2.new(0, 8, 1, -20)
    phaseSub.BackgroundTransparency = 1
    phaseSub.Font = Enum.Font.GothamBold
    phaseSub.TextSize = 12
    phaseSub.TextColor3 = Color3.new(1, 1, 1)
    phaseSub.ZIndex = 5
    phaseSub.Parent = phaseBanner
    local stats = panel(controls, "Puntos", 0, 0, 212, 37, 17)
    stats.Position = UDim2.new(0.5, 0, 1, -57)
    stats.TextColor3 = yellow
    local streakBg = Instance.new("Frame")
    streakBg.Name = "StreakBg"
    streakBg.Size = UDim2.fromOffset(212, 8)
    streakBg.Position = UDim2.new(0.5, 0, 1, -33)
    streakBg.AnchorPoint = Vector2.new(0.5, 0)
    streakBg.BackgroundColor3 = Color3.fromHex("101829")
    streakBg.BorderSizePixel = 0
    streakBg.Parent = controls
    local streakBgCorner = Instance.new("UICorner")
    streakBgCorner.CornerRadius = UDim.new(0, 4)
    streakBgCorner.Parent = streakBg
    local streakFill = Instance.new("Frame")
    streakFill.Name = "StreakFill"
    streakFill.Size = UDim2.fromScale(0, 1)
    streakFill.BackgroundColor3 = lime
    streakFill.BorderSizePixel = 0
    streakFill.Parent = streakBg
    local streakFillCorner = Instance.new("UICorner")
    streakFillCorner.CornerRadius = UDim.new(0, 4)
    streakFillCorner.Parent = streakFill
    local surge = panel(controls, "Turbo", 0, 0, 122, 50, 16, true)
    surge.Position = UDim2.new(1, -80, 1, -159)
    surge.BackgroundTransparency = 0
    surge.Font = Enum.Font.GothamBlack
    surge.Activated:Connect(function()
        if surge.Active then
            net:FireServer("dash")
        end
    end)
    input.InputBegan:Connect(function(key, used)
        if used or not gui.Enabled or not controls.Visible then
            return
        end
        if key.KeyCode == Enum.KeyCode.Q or key.KeyCode == Enum.KeyCode.ButtonX then
            net:FireServer("dash")
        end
    end)
    local event = panel(controls, "Evento", 0, 0, 218, 25, 13)
    event.Position = UDim2.new(0.5, 0, 1, -86)
    event.BackgroundColor3 = Color3.fromHex("6227ba")
    local bountyLabel = panel(controls, "Reto", 0, 120, 268, 26, 12)
    bountyLabel.Position = UDim2.new(0.5, 0, 0, 120)
    bountyLabel.BackgroundColor3 = Color3.fromHex("182442")
    bountyLabel.TextColor3 = yellow
    bountyLabel.Visible = false
    local bountyStroke = Instance.new("UIStroke")
    bountyStroke.Color = yellow
    bountyStroke.Thickness = 1.5
    bountyStroke.Transparency = 0.25
    bountyStroke.Parent = bountyLabel
    local streakBadge = panel(controls, "Mult", 0, 0, 62, 28, 14)
    streakBadge.Position = UDim2.new(0.5, 142, 1, -53)
    streakBadge.BackgroundColor3 = pink
    streakBadge.TextColor3 = Color3.new(1, 1, 1)
    streakBadge.Font = Enum.Font.GothamBlack
    streakBadge.Visible = false
    local proto = toast()
    local api = {}
    local models, spawns, taken = {}, {}, {}
    local world, last, boost, original, fx
    local shakeMag, shakeEnd = 0, 0
    local goldModel, goldTarget = nil, nil
    local powerModel, powerTarget = nil, nil
    local frenzyHighlight = nil
    local best = 0
    local phaseTitles = {
        { "PASO 1 • ENCIENDE 4 LUCES", "Acércate a los 4 generadores de los barrios", "76fff1" },
        { "PASO 2 • PISA 3 SELLOS", "Pisa los 3 discos rosas en el centro", "ffbe4f" },
        { "PASO 3 • ¡CORRE AL PORTÓN!", "Sigue las flechas del suelo hasta la salida azul", "ff497e" },
        { "¡ÚLTIMOS SEGUNDOS!", "¡Cruza el Portón antes de que cierre!", "ff1e3a" },
    }
    function api.enableTurbo(on)
        surge.Visible = on
    end
    function api.shake(intensity, duration)
        if gui:GetAttribute("Calma") then
            return
        end
        shakeMag = math.max(shakeMag, intensity or 0.45)
        shakeEnd = math.max(shakeEnd, time() + (duration or 0.25))
    end
    function api.phase(num)
        local info = phaseTitles[num] or phaseTitles[1]
        phaseBanner.Text = I.t(info[1])
        phaseBanner.TextColor3 = Color3.fromHex(info[3])
        phaseBanner.BackgroundColor3 = Color3.fromHex("101829")
        phaseSub.Text = I.t(info[2])
        phaseBanner.Visible = true
        phaseBanner.Position = UDim2.new(0.5, 0, 0, 128)
        phaseBanner.TextTransparency = 0
        phaseSub.TextTransparency = 0
        phaseBanner.BackgroundTransparency = 0.08
        tween
            :Create(phaseBanner, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Position = UDim2.new(0.5, 0, 0, 162),
            })
            :Play()
        api.shake(if num >= 3 then 0.85 else 0.5, if num >= 3 then 0.48 else 0.3)
        boost = time() + 0.55
        local captured = time()
        task.delay(2.8, function()
            if captured + 2.75 <= time() and phaseBanner.Visible then
                tween
                    :Create(phaseBanner, TweenInfo.new(0.4), {
                        TextTransparency = 1,
                        BackgroundTransparency = 1,
                    })
                    :Play()
                tween:Create(phaseSub, TweenInfo.new(0.4), { TextTransparency = 1 }):Play()
                task.delay(0.42, function()
                    if captured + 3.1 <= time() then
                        phaseBanner.Visible = false
                    end
                end)
            end
        end)
    end
    function api.gold(pos)
        goldTarget = pos
        if goldModel then
            goldModel:Destroy()
            goldModel = nil
        end
        if pos and world then
            goldModel = proto:Clone()
            goldModel.Name = "Pan dorado 67"
            for _, p in goldModel:GetDescendants() do
                if p:IsA("BasePart") then
                    p.Material = Enum.Material.Neon
                    p.Color = yellow
                end
            end
            local light = Instance.new("PointLight")
            light.Color = yellow
            light.Range = 20
            light.Brightness = 4
            light.Parent = goldModel.PrimaryPart
            goldModel.Parent = world
        end
    end
    function api.powerup(kind, pos)
        powerTarget = pos
        if powerModel then
            powerModel:Destroy()
            powerModel = nil
        end
        if kind and pos and world then
            local m = Instance.new("Model")
            m.Name = if kind == "turbo" then "TurboAura67" else "ImanPanes"
            local tint = if kind == "turbo" then Color3.fromHex("49f8ff") else Color3.fromHex("c173ff")
            local core = Instance.new("Part")
            core.Anchored = true
            core.CanCollide = false
            core.CanTouch = false
            core.CanQuery = false
            core.CastShadow = false
            core.Material = Enum.Material.Neon
            core.Color = tint
            core.Size = if kind == "turbo" then V(1.6, 2.8, 1.6) else V(2.4, 2.2, 0.9)
            core.Shape = if kind == "turbo" then Enum.PartType.Cylinder else Enum.PartType.Block
            core.CFrame = C(pos)
            core.Parent = m
            m.PrimaryPart = core
            local glow = Instance.new("PointLight")
            glow.Color = tint
            glow.Range = 18
            glow.Brightness = 3.5
            glow.Parent = core
            local tag = Instance.new("BillboardGui")
            tag.Size = UDim2.fromOffset(92, 24)
            tag.StudsOffset = V(0, 2.4, 0)
            tag.AlwaysOnTop = false
            tag.MaxDistance = 85
            tag.Parent = core
            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.fromScale(1, 1)
            lbl.BackgroundTransparency = 1
            lbl.Font = Enum.Font.GothamBlack
            lbl.TextSize = 16
            lbl.TextColor3 = tint
            lbl.TextStrokeTransparency = 0.2
            lbl.Text = if kind == "turbo" then "☕ TURBO" else "🧲 IMÁN"
            lbl.Parent = tag
            m.Parent = world
            powerModel = m
        end
    end
    function api.start(parent, list)
        world = parent
        spawns = list
        taken = {}
        models = {}
        goldTarget = nil
        goldModel = nil
        powerTarget = nil
        powerModel = nil
        bountyLabel.Visible = false
        streakBadge.Visible = false
        shakeMag = 0
        shakeEnd = 0
        phaseBanner.Visible = false
        controls.Visible = true
        original = workspace.CurrentCamera.FieldOfView
        last = 0
        boost = 0
        fx = Instance.new("Sound")
        fx.SoundId = "rbxasset://sounds/volume_slider.ogg"
        fx.Volume = 0.32
        fx.Parent = world
        api.phase(1)
    end
    function api.pop(text, points, id, combo)
        if not world then
            return
        end
        if id then
            taken[id] = time() + 14
            if models[id] then
                models[id]:Destroy()
                models[id] = nil
            end
        end
        local t = panel(controls, "Racha", 0, 0, 320, 46, if id then 25 else 20)
        t.BackgroundTransparency = 1
        t.TextStrokeTransparency = 0.12
        t.Font = Enum.Font.GothamBlack
        t.TextColor3 = if id then yellow else lime
        t.Text = text .. (if points > 0 then "  +" .. points else "")
        t.Rotation = math.random(-6, 6)
        local x = if id then math.random(-72, 72) else 0
        t.Position = UDim2.new(0.5, x, 0.55, 0)
        tween
            :Create(
                t,
                TweenInfo.new(0.85, Enum.EasingStyle.Quad),
                { Position = UDim2.new(0.5, x, 0.30, 0), TextTransparency = 1, TextStrokeTransparency = 1 }
            )
            :Play()
        debris:AddItem(t, 0.9)
        fx.PlaybackSpeed = if combo then 0.86 + combo * 0.16 else 0.62
        fx.TimePosition = 0
        fx:Play()
        if not id then
            boost = time() + 0.45
            api.shake(0.38, 0.22)
            for i = 1, 14 do
                local conf = Instance.new("Frame")
                conf.Size = UDim2.fromOffset(7, 14)
                conf.BorderSizePixel = 0
                conf.Parent = controls
                conf.BackgroundColor3 = ({ lime, pink, yellow })[i % 3 + 1]
                conf.Position = UDim2.fromScale(0.5, 0.53)
                tween
                    :Create(conf, TweenInfo.new(0.65), {
                        Position = UDim2.fromScale(0.5 + 0.32 * math.cos(i * 2.4), 0.53 + 0.27 * math.sin(i * 2.4)),
                        Rotation = i * 48,
                        BackgroundTransparency = 1,
                    })
                    :Play()
                debris:AddItem(conf, 0.7)
            end
        end
    end
    function api.tick(score, combo, cd, frenzy, mode, phase, danger, safe, streak, bounty)
        stats.Text = string.format("%05d   •   PAN  %d/7", score, combo)
        if streak and streak > 1 then
            streakBadge.Visible = true
            streakBadge.Text = if streak == 6.7 then "×6.7" else "×" .. tostring(streak)
            streakBadge.BackgroundColor3 = if streak >= 6.7 then yellow elseif streak >= 5 then pink else lime
            streakBadge.TextColor3 = Color3.fromHex("101829")
        else
            streakBadge.Visible = false
        end
        if bounty and bounty.text then
            bountyLabel.Visible = true
            bountyLabel.Text = string.format(
                "🎯 %s  %d/%d  (%ds)",
                bounty.text,
                bounty.cur or 0,
                bounty.goal or 1,
                bounty.left or 0
            )
        else
            bountyLabel.Visible = false
        end
        local ratio = if frenzy > 0 then math.clamp(frenzy / 6.7, 0, 1) else math.clamp((combo or 0) / 7, 0, 1)
        streakFill.Size = UDim2.fromScale(ratio, 1)
        streakFill.BackgroundColor3 = if frenzy > 0 then yellow elseif ratio >= 0.7 then pink else lime
        local ch = game.Players.LocalPlayer.Character
        if frenzy > 0 and ch then
            if not frenzyHighlight or frenzyHighlight.Parent ~= ch then
                if frenzyHighlight then
                    frenzyHighlight:Destroy()
                end
                frenzyHighlight = Instance.new("Highlight")
                frenzyHighlight.Name = "SixSevenAura"
                frenzyHighlight.FillColor = yellow
                frenzyHighlight.FillTransparency = 0.72
                frenzyHighlight.OutlineColor = lime
                frenzyHighlight.OutlineTransparency = 0.1
                frenzyHighlight.Parent = ch
            end
        elseif frenzyHighlight then
            frenzyHighlight:Destroy()
            frenzyHighlight = nil
        end
        surge.Active = cd <= 0
        surge.BackgroundColor3 = if cd <= 0 then lime else Color3.fromHex("34354f")
        surge.TextColor3 = if cd <= 0 then Color3.fromHex("18233b") else Color3.new(1, 1, 1)
        surge.Text = if cd > 0
            then string.format("%.1f s", cd)
            elseif input.TouchEnabled then "¡TURBO!"
            elseif input.GamepadEnabled then "X   TURBO"
            else "Q   TURBO"
        event.Text = if frenzy > 0
            then string.format("SIX SEVEN  •  %.1f s", frenzy)
            elseif phase == 3 then "¡CORRE AL PORTÓN!"
            elseif phase == 4 then "¡APAGÓN TOTAL!"
            else ({
                "🚋 TRANVÍA FANTASMA",
                "🍞 PAN DOBLE ×2",
                "⚡ APAGÓN ×2 PTS",
                "🌧️ LLUVIA PANES 67",
                "🤸 GRAVEDAD LUNAR",
                "🔥 MODO OHIO ×3 PTS",
            })[mode] or I.t("7 PANES = SUPERPODER")
        event.BackgroundColor3 = if frenzy > 0
                or mode == 3
                or mode == 6
                or (phase and phase >= 3)
            then pink
            else Color3.fromHex("6227ba")
        if frenzy > 0 then
            vStroke.Color = yellow
            vStroke.Thickness = 10
            vStroke.Transparency = if gui:GetAttribute("Calma") then 0.8 else 0.52 + 0.14 * math.sin(time() * 14)
        elseif danger and not safe then
            vStroke.Color = if phase and phase >= 3 then Color3.fromHex("ff1e3a") else pink
            vStroke.Thickness = 14
            vStroke.Transparency = if gui:GetAttribute("Calma") then 0.8 else 0.45 + 0.2 * math.sin(time() * 12)
        elseif safe then
            vStroke.Color = Color3.fromHex("72fff0")
            vStroke.Thickness = 6
            vStroke.Transparency = 0.72
        else
            vStroke.Transparency = 1
        end
    end
    function api.render(root, dt)
        local now = time()
        local cam = workspace.CurrentCamera
        cam.FieldOfView += ((if now < boost then original + 11 else original) - cam.FieldOfView) * math.min(1, dt * 11)
        if now < shakeEnd and shakeMag > 0 then
            local factor = (shakeEnd - now) * shakeMag
            cam.CFrame = cam.CFrame * C((math.random() - 0.5) * factor, (math.random() - 0.5) * factor, 0)
        else
            shakeMag = 0
        end
        if goldModel and goldTarget then
            local p = goldTarget + V(0, 3.4 + 0.65 * math.sin(now * 8), 0)
            goldModel:PivotTo(C(p) * R(0, now * 3.5, 0.22 * math.cos(now * 7)))
        end
        if powerModel and powerTarget then
            local p = powerTarget + V(0, 3.2 + 0.55 * math.sin(now * 7), 0)
            local rot = if powerModel.Name == "TurboAura67"
                then R(0, now * 3.2, math.pi / 2)
                else R(0, now * 3.8, 0.2 * math.sin(now * 5))
            powerModel:PivotTo(C(p) * rot)
        end
        if now - last < 0.045 then
            return
        end
        last = now
        for i, v in spawns do
            local delta = root.Position - v
            if delta.Magnitude < 84 and now >= (taken[i] or 0) then
                local m = models[i]
                if not m then
                    m = proto:Clone()
                    m.Parent = world
                    models[i] = m
                end
                local pos = v + V(0, 2.7 + 0.42 * math.sin(now * 6 + i), 0)
                local horizontal = V(delta.X, 0, delta.Z)
                if horizontal.Magnitude > 0.01 then
                    m:PivotTo(CFrame.lookAt(pos, pos + horizontal) * R(0, 0, 0.2 * math.cos(now * 7 + i)))
                end
            elseif models[i] then
                models[i]:Destroy()
                models[i] = nil
            end
        end
    end
    function api.stop(score)
        controls.Visible = false
        phaseBanner.Visible = false
        bountyLabel.Visible = false
        streakBadge.Visible = false
        vStroke.Transparency = 1
        if frenzyHighlight then
            frenzyHighlight:Destroy()
            frenzyHighlight = nil
        end
        if goldModel then
            goldModel:Destroy()
            goldModel = nil
        end
        goldTarget = nil
        if powerModel then
            powerModel:Destroy()
            powerModel = nil
        end
        powerTarget = nil
        if world then
            workspace.CurrentCamera.FieldOfView = original
        end
        models = {}
        world = nil
        best = math.max(best, score or 0)
        return best
    end
    return api
end
