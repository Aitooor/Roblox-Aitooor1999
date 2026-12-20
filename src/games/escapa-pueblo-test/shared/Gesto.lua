-- Una sola línea de tiempo para el dab, las palabras y el audio de la plaza y la victoria.
local Players = game:GetService("Players")
local Run = game:GetService("RunService")
local V, R, C = Vector3.new, CFrame.Angles, CFrame.new
local M = {}
local audioId = 75940998032458 -- Huss-Victoria.wav, de Aura67 Games
local beats = { 0.055, 0.275, 0.465, 1.025, 1.235, 1.435 }
local lead = 0.32
local dancers = {}
local clip, short, swoosh
local function ease(x)
    x = math.clamp(x, 0, 1)
    return x * x * (3 - 2 * x)
end
local function impulse(t, b)
    local x = math.abs(t - b)
    return 1 - ease(x / (t < b and 0.068 or 0.148))
end
local function stop(pl)
    local d = dancers[pl]
    if not d then
        return
    end
    if d.bubble then
        d.bubble:Destroy()
    end
    if d.light then
        d.light:Destroy()
    end
    if d.sound then
        d.sound:Destroy()
    end
    for j, base in d.base do
        if j.Parent then
            j.Transform = base
        end
    end
    dancers[pl] = nil
end
local function begin(pl, win, volume)
    stop(pl)
    local ch = pl.Character
    local r = ch and ch:FindFirstChild("HumanoidRootPart")
    if not r then
        return
    end
    local d = { ch = ch, win = win, volume = volume, root = r, t0 = os.clock(), last = 0, base = {}, basis = {} }
    for _, j in ch:GetDescendants() do
        if not (j:IsA("Motor6D") or j:IsA("AnimationConstraint")) then
            continue
        end
        local n = j.Name
        if
            n:find("Shoulder")
            or n:find("Elbow")
            or n:find("Wrist")
            or n:find("Knee")
            or n:find("Hip")
            or n == "Neck"
            or n == "Root"
            or n == "RootJoint"
            or n == "Waist"
        then
            local bind = j:IsA("Motor6D") and j.C0 or (j.Attachment0 and j.Attachment0.CFrame or C())
            d.basis[j] = bind.Rotation
            d.base[j] = j.Transform
        end
    end
    if volume > 0 and audioId > 0 then
        local source = win and clip or short
        local a = source:Clone()
        a.Name = "Huss_" .. pl.UserId
        a.Volume = volume
        local wire = a:FindFirstChildOfClass("Wire")
        if wire then
            wire.SourceInstance = a
            wire.TargetInstance = source.Wire.TargetInstance
        end
        a.Parent = game.SoundService
        d.sound = a
    end
    dancers[pl] = d
    return d
end
local function point(direction)
    return CFrame.fromRotationBetweenVectors(-Vector3.yAxis, direction.Unit)
end
local function pose(d, t, pulse)
    -- Anticipación, dos golpes diagonales en espejo y vuelta a la pose base.
    local x = t + 0.24
    local side = (not d.win or t < 0.81) and -1 or 1
    local q = side < 0 and t or t - 0.97
    local dab = ease((q + 0.18) / 0.235) * (1 - ease((q - 0.52) / 0.29))
    local load = math.sin(math.pi * math.clamp((q + 0.31) / 0.34, 0, 1))
    local weight = ease((x + 0.08) / 0.14) * (1 - ease((q - 0.58) / 0.34))
    local dip = 0.14 * load + 0.085 * dab + 0.12 * pulse
    local out = point(V(side, 0.14 + 0.12 * pulse, -0.14))
    local cross = point(V(-0.21 * side, 0.42, -1))
    local bend = cross:Inverse() * point(V(side * 0.95, 0.56, 0.14))
    for j, basis in d.basis do
        if not j.Parent then
            continue
        end
        local n = j.Name
        local sign = n:find("Left") and -1 or 1
        local wide = sign == side
        local cf = C()
        if n == "Root" or n == "RootJoint" then
            cf = C(0.15 * side * dab, -dip, 0) * R(-0.09 * load, 0.18 * side * dab, side * 0.13 * dab)
        elseif n == "Waist" then
            cf = R(-0.18 * dab - 0.09 * pulse, -side * 0.26 * dab, side * (0.16 * dab + 0.05 * pulse))
        elseif n == "Neck" then
            cf = R(-0.29 * dab - 0.115 * pulse, side * 0.44 * dab, -side * 0.12 * dab)
        elseif n:find("Shoulder") then
            local folded = n:find(" Shoulder") and point(V(side * 0.73, 0.33, -0.77)) or cross
            cf = R(0.1 + 0.44 * load, 0, sign * 0.26):Lerp(wide and out or folded, dab)
        elseif n:find("Elbow") then
            cf = R(0.3 * load, 0, 0):Lerp(wide and R(0.07, 0, 0) or bend, dab)
        elseif n:find("Wrist") then
            cf = R(0.04, 0, sign * 0.12 * dab)
        elseif n:find("Hip") then
            cf = R(dip * 1.45, 0, sign * (0.1 + 0.07 * dab))
        elseif n:find("Knee") then
            cf = R(-dip * 2.8, 0, 0)
        end
        j.Transform = d.base[j]:Lerp(basis:Inverse() * cf * basis, weight)
    end
end
function M.emote(pl, volume)
    local d = begin(pl, false, volume)
    local head = d and d.ch:FindFirstChild("Head")
    if not head then
        return
    end
    local b = Instance.new("BillboardGui")
    b.Name = "Huss"
    b.StudsOffsetWorldSpace = V(0, 2.25, 0)
    b.MaxDistance = 65
    b.Size = UDim2.fromOffset(215, 48)
    b.Parent = head
    d.bubble = b
    local text = Instance.new("TextLabel")
    text.BackgroundTransparency = 1
    text.Size = UDim2.fromScale(1, 1)
    text.Font = Enum.Font.GothamBlack
    text.TextScaled = true
    text.Text = ""
    text.TextColor3 = Color3.fromHex("ffdd69")
    text.TextStrokeTransparency = 0.05
    text.Parent = b
    d.text = text
end
local function celebration(ui, panel, state, I)
    local frame, label, new, round = ui.frame, ui.label, ui.new, ui.round
    local u, rgb = UDim2.fromScale, Color3.fromHex
    local dark, gold, mint, cream = "111129", "ffcb41", "65ffda", "fff7df"
    local function center(obj, x, y)
        obj.AnchorPoint = Vector2.new(0.5, 0.5)
        obj.Position = u(x, y)
        return obj
    end
    local function outline(o, n)
        new("UIStroke", o, { Thickness = n, Color = rgb(dark), LineJoinMode = Enum.LineJoinMode.Round })
        return o
    end
    local layer = frame(panel, 0, 0, 1, 1, dark, 1)
    local fade = frame(layer, 0, 0, 1, 1, dark, 0)
    new("UIGradient", fade, {
        Rotation = 90,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.04),
            NumberSequenceKeypoint.new(0.34, 0.88),
            NumberSequenceKeypoint.new(0.62, 0.97),
            NumberSequenceKeypoint.new(1, 0.04),
        }),
    })
    local confetti = {}
    local rng = Random.new(67)
    local palette = { gold, mint, "ff576a", "ffeca7", "b084ff" }
    for i = 1, 52 do
        local strip = frame(layer, 0, 0, 0.006, 0.019, palette[(i - 1) % 5 + 1])
        strip.BorderSizePixel = 0
        confetti[i] = {
            strip = strip,
            delay = rng:NextNumber(0, 0.45),
            speed = rng:NextNumber(0.18, 0.67),
            side = i % 2 == 1 and 1 or -1,
            height = rng:NextNumber(0.55, 1.32),
            phase = rng:NextNumber(0, 6),
        }
    end
    local heading = center(frame(layer, 0, 0, 0.76, 0.183, dark, 1), 0.5, 0.166)
    outline(label(heading, "¡ESCAPASTE!", 0, 0.097, 1, 0.8, cream), 3)
    local scale = new("UIScale", heading, { Scale = 1 })
    for _, sign in { -1, 1 } do
        local star = outline(center(label(heading, "★", 0, 0, 0.083, 0.55, gold), 0.5 + sign * 0.337, 0.49), 2)
        star.Rotation = sign * 14
    end
    local words = {}
    for i = 1, 6 do
        local n = (i - 1) % 3
        local side = i <= 3 and 1 or -1
        local burst = outline(
            center(
                label(layer, "HUSS!", 0, 0, 0.19, 0.081, n == 1 and cream or i <= 3 and gold or mint),
                0.5 + side * (0.237 + 0.041 * (n % 2)),
                0.345 + 0.119 * n
            ),
            2.5
        )
        burst.Rotation = side * (10 - 9 * n)
        words[i] = { obj = burst, scale = new("UIScale", burst, { Scale = 1 }) }
    end
    local prizes = center(frame(layer, 0, 0, 0.61, 0.084, dark, 1), 0.5, 0.791)
    local drops = {}
    for i, def in
        { { "PremioMonedas", "MONEDAS", gold }, { "PremioXP", "XP", mint }, { "PremioGiros", "GIRO", "deb2ff" } }
    do
        local cell = center(round(frame(prizes, 0, 0, 0.312, 1, dark, 0.04), 12), (i - 0.5) / 3, 0.5)
        new("UIStroke", cell, { Color = rgb(def[3]), Thickness = 2 })
        local value = label(cell, "", 0.048, 0.17, 0.904, 0.66, def[3])
        drops[i] =
            { scale = new("UIScale", cell, { Scale = 0 }), cell = cell, text = value, stat = def[1], key = def[2] }
    end
    local bar = center(round(frame(panel, 0, 0, 0.46, 0.06, dark, 0.12), 15), 0.5, 0.912)
    local sub = label(bar, "", 0.04, 0.14, 0.92, 0.72, cream, Enum.Font.GothamBold)
    local function bounce(v)
        local t = math.clamp(v, 0, 1) - 1
        return 1 + 2.65 * t ^ 3 + 1.65 * t ^ 2
    end
    local function draw(t, pulse)
        local shortView = t > 4.65
        layer.Visible = not shortView
        bar.Position = u(0.5, shortView and 0.122 or 0.912)
        if shortView then
            return
        end
        local compact = panel.AbsoluteSize.X < panel.AbsoluteSize.Y * 1.46
        prizes.Size = u(compact and 0.78 or 0.576, 0.084)
        local alpha = ease((t - 4.13) / 0.52)
        heading.Position = u(0.5, 0.164 - 0.34 * alpha)
        prizes.Position = u(0.5, 0.791 + 0.38 * alpha)
        fade.BackgroundTransparency = alpha
        scale.Scale = math.max(0.01, bounce((t + lead) / 0.34)) * (1 + 0.04 * pulse)
        for i, obj in words do
            local age = t - beats[i]
            local a = ease((age - 0.69) / 0.42)
            obj.obj.Visible = age >= 0 and a < 1
            if obj.obj.Visible then
                obj.scale.Scale = (0.36 + 0.64 * bounce(age / 0.132)) * (1 - a * 0.88)
                obj.obj.TextTransparency = a
            end
        end
        for i, drop in drops do
            local age = t - 1.55 - (i - 1) * 0.138
            drop.cell.Visible = age >= 0
            if age >= 0 then
                drop.scale.Scale = math.max(0.01, bounce(age / 0.29))
                drop.text.Text = "+" .. (state:GetAttribute(drop.stat) or 0) .. "  " .. I.t(drop.key)
            end
        end
        for _, c in confetti do
            local f = (t - 1.43 - c.delay) * 0.55
            local obj = c.strip
            obj.Visible = f > 0 and f < 1.35
            if obj.Visible then
                obj.Position = u(0.5 + c.side * (0.47 - f * c.speed), 0.81 - 4 * f * (1 - f) * c.height)
                obj.Rotation = math.deg(c.phase + f * 11)
                obj.Size = u(0.006, 0.009 + 0.013 * math.abs(math.sin(c.phase + f * 13)))
                obj.BackgroundTransparency = ease((f - 0.76) / 0.45)
            end
        end
    end
    return draw, sub, bar
end
function M.start(me, cam, ui, panel, state, I, audio)
    local draw, sub, bar = celebration(ui, panel, state, I)
    if audioId > 0 then
        clip = audio("rbxassetid://" .. audioId, 0, false, 1)
        clip.Name = "HussVictoria"
        short = audio("rbxassetid://" .. audioId, 0, false, 1)
        short.Name = "HussEmote"
        short.PlaybackRegion = NumberRange.new(0, 0.69)
        task.spawn(function()
            pcall(function()
                game.ContentProvider:PreloadAsync({ clip, short })
            end)
        end)
    end
    -- Se usa solo si la grabación todavía no está disponible.
    swoosh = audio("rbxasset://sounds/action_falling.ogg", 0, false, 1.72)
    local function finishCamera()
        if not panel.Visible then
            return
        end
        cam.CameraType = Enum.CameraType.Custom
    end
    local function connect(pl)
        local function win()
            local won = pl:GetAttribute("Gano") == true
            if pl == me then
                if not won then
                    finishCamera()
                end
                panel.Visible = won
                if won then
                    draw(-lead, 0)
                end
            end
            if not won then
                stop(pl)
                return
            end
            if not pl.Character or not pl.Character:FindFirstChild("HumanoidRootPart") then
                if pl == me then
                    draw(5, 0)
                end
                return
            end
            local d = begin(pl, true, pl == me and 0.96 or 0)
            if d and pl == me then
                local light = Instance.new("PointLight")
                light.Name = "LuzVictoria"
                light.Range = 14
                light.Brightness = 1.05
                light.Color = Color3.fromRGB(255, 228, 184)
                local a = Instance.new("Attachment")
                a.Position = V(0, 2, -4)
                a.Parent = d.root
                light.Parent = a
                d.light = a
            end
        end
        pl:GetAttributeChangedSignal("Gano"):Connect(win)
        if pl:GetAttribute("Gano") then
            win()
        end
    end
    for _, pl in Players:GetPlayers() do
        connect(pl)
    end
    Players.PlayerAdded:Connect(connect)
    Players.PlayerRemoving:Connect(stop)
    Run.PreSimulation:Connect(function()
        for pl, d in dancers do
            local t = os.clock() - d.t0 - lead
            if
                pl.Character ~= d.ch
                or not d.root.Parent
                or pl:GetAttribute("Fuera")
                or (not d.win and t > 0.94)
                or (d.win and t > 4.7)
            then
                if pl == me and d.win then
                    draw(5, 0)
                    finishCamera()
                end
                stop(pl)
                continue
            end
            if t >= 0 and not d.started then
                d.started = true
                if d.sound and d.sound.IsReady then
                    d.sound.TimePosition = 0
                    d.sound:Play()
                    d.recorded = true
                    d.t0 = os.clock() - lead
                    t = 0
                end
            end
            local pulse = 0
            for i, beat in beats do
                if not d.win and i > 3 then
                    break
                end
                pulse = math.max(pulse, impulse(t, beat))
                if t >= beat and i > d.last then
                    d.last = i
                    if d.volume > 0 and not d.recorded then
                        swoosh:Stop()
                        swoosh.TimePosition = 0
                        swoosh.Volume = 0.24 * d.volume
                        swoosh.PlaybackSpeed = 1.65 + (i - 1) % 3 * 0.24
                        swoosh:Play()
                    end
                    if d.text then
                        d.text.Text = string.rep("HUSS! ", i)
                        d.text.Rotation = i % 2 == 0 and -5 or 5
                    end
                end
            end
            if t < (d.win and 1.9 or 0.94) then
                pose(d, t, pulse)
            elseif not d.released then
                for j, base in d.base do
                    if j.Parent then
                        j.Transform = base
                    end
                end
                d.released = true
                table.clear(d.base)
            end
            d.pulse = pulse
            if pl == me and d.win then
                draw(t, pulse)
            end
        end
    end)
    Run:BindToRenderStep("VictoriaDelPueblo", Enum.RenderPriority.Camera.Value + 1, function()
        local d = dancers[me]
        if not d or not d.win or not d.root.Parent then
            return
        end
        local t = os.clock() - d.t0
        local r = d.root
        local center = r.Position + V(0, 0.3, 0)
        local angle = 0.21 * math.cos(t * 1.64) * math.exp(-t * 0.42)
        local distance = (8.6 + 2.5 * (1 - ease(t / 0.46)) - 0.29 * (d.pulse or 0) + 1.2 * ease((t - 2.35) / 1.9))
        local h = d.ch:FindFirstChildOfClass("Humanoid")
        local scale = h
                and h.RigType == Enum.HumanoidRigType.R15
                and math.clamp((h.HipHeight + r.Size.Y / 2) / 3, 0.83, 1.45)
            or 1
        local front = (r.CFrame * R(0, angle, 0)).LookVector
        cam.CameraType = Enum.CameraType.Scriptable
        cam.CFrame = CFrame.lookAt(center + front * distance * scale + V(0, 0.5, 0), center)
        cam.Focus = C(center)
    end)
    return sub, bar
end
return M
