local players = game:GetService("Players")
local player = players.LocalPlayer
local rs = game:GetService("ReplicatedStorage")
local run = game:GetService("RunService")
local light = game:GetService("Lighting")
local theme = require(rs:WaitForChild("Games"):WaitForChild("EscapaPuebloTest"):WaitForChild("PuebloHud"))
local I = require(rs:WaitForChild("Games"):WaitForChild("EscapaPuebloTest"):WaitForChild("Idiomas"))
local net = rs:WaitForChild("CiudadApagon")
local V, C, R = Vector3.new, CFrame.new, CFrame.Angles
local gui = Instance.new("ScreenGui")
gui.Name = "Ciudad"
gui.ResetOnSpawn = false
gui.DisplayOrder = 55
gui.Enabled = false
gui.Parent = player.PlayerGui
local portalFade = Instance.new("Frame")
portalFade.Name = "PortalFade"
portalFade.Size = UDim2.fromScale(1, 1)
portalFade.BackgroundColor3 = Color3.fromHex("090c1a")
portalFade.BackgroundTransparency = 1
portalFade.BorderSizePixel = 0
portalFade.ZIndex = 40
portalFade.Visible = false
portalFade.Parent = gui
local function panel(parent, name, x, y, w, h, size, button)
    local t = Instance.new(if button then "TextButton" else "TextLabel")
    t.Name = name
    t.Size = UDim2.fromOffset(w, h)
    t.AnchorPoint = Vector2.new(0.5, 0)
    t.Position = UDim2.new(0.5, x, 0, y)
    t.BackgroundTransparency = 0.12
    t.BackgroundColor3 = Color3.fromHex(theme.Ink)
    t.TextColor3 = Color3.fromHex(theme.Cream)
    t.Font = if button then Enum.Font.GothamBlack else Enum.Font.GothamBold
    t.TextSize = size
    t.Text = ""
    t.BorderSizePixel = 0
    t.Parent = parent
    Instance.new("UICorner", t).CornerRadius = UDim.new(0, 7)
    return t
end
local arcade = require(script.Parent:WaitForChild("CiudadArcade"))(gui, panel, net)
local queueBox = Instance.new("Frame")
queueBox.Name = "Dificultad"
queueBox.AnchorPoint = Vector2.new(0.5, 0.5)
queueBox.Position = UDim2.fromScale(0.5, 0.72)
queueBox.Size = UDim2.fromScale(0.54, 0.175)
queueBox.BackgroundColor3 = Color3.fromHex("16142c")
queueBox.BackgroundTransparency = 0.04
queueBox.BorderSizePixel = 0
queueBox.Visible = false
queueBox.Parent = gui
local queueCorner = Instance.new("UICorner")
queueCorner.CornerRadius = UDim.new(0, 14)
queueCorner.Parent = queueBox
local queueStroke = Instance.new("UIStroke")
queueStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
queueStroke.Color = Color3.fromHex("4be8ff")
queueStroke.Thickness = 2
queueStroke.Transparency = 0.15
queueStroke.Parent = queueBox
local queueConstraint = Instance.new("UISizeConstraint")
queueConstraint.MinSize = Vector2.new(330, 108)
queueConstraint.MaxSize = Vector2.new(540, 136)
queueConstraint.Parent = queueBox
local queueTitle = Instance.new("TextLabel")
queueTitle.Name = "Titulo"
queueTitle.Position = UDim2.fromScale(0.035, 0.09)
queueTitle.Size = UDim2.fromScale(0.93, 0.24)
queueTitle.BackgroundTransparency = 1
queueTitle.TextColor3 = Color3.fromHex("fff5dc")
queueTitle.Font = Enum.Font.GothamBlack
queueTitle.TextScaled = true
queueTitle.Text = ""
queueTitle.Parent = queueBox
local queueTitleMax = Instance.new("UITextSizeConstraint")
queueTitleMax.MaxTextSize = 15
queueTitleMax.Parent = queueTitle
local district = require(script.Parent:WaitForChild("DistritoHUD"))(gui, panel, net, theme)
local stunned = false
local charging = false
local header = panel(gui, "Estado", 0, 10, 356, 38, 15)
header.BackgroundColor3 = Color3.fromHex("131226")
header.BackgroundTransparency = 0.08
header.Font = Enum.Font.GothamBlack
header:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, 12)
local headerStroke = Instance.new("UIStroke")
headerStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
headerStroke.Thickness = 1.8
headerStroke.Color = Color3.fromHex("4be8ff")
headerStroke.Parent = header
local hint = panel(gui, "Objetivo", 0, 88, 336, 30, 12)
hint.BackgroundColor3 = Color3.fromHex("16142c")
hint.BackgroundTransparency = 0.14
hint:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, 10)
local hintStroke = Instance.new("UIStroke")
hintStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
hintStroke.Thickness = 1.4
hintStroke.Color = Color3.fromHex("433f73")
hintStroke.Parent = hint
hint.TextWrapped = true
local quit = panel(gui, "Salir", 0, 12, 72, 34, 12, true)
quit.Position = UDim2.new(1, -220, 0, 12)
quit.Text = I.t(theme.Exit)
quit.BackgroundColor3 = Color3.fromHex(theme.Mint)
quit.TextColor3 = Color3.fromHex(theme.Ink)
header.TextColor3 = Color3.fromHex(theme.Gold)
I.onChanged(function()
    quit.Text = I.t(theme.Exit)
end)
quit.Activated:Connect(function()
    net:FireServer("leave")
end)
local warning = panel(gui, "Alerta", 0, 92, 210, 30, 13)
warning.BackgroundColor3 = Color3.fromHex("3a1020")
warning.BackgroundTransparency = 0.08
warning:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, 10)
local warnStroke = Instance.new("UIStroke")
warnStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
warnStroke.Thickness = 1.6
warnStroke.Color = Color3.fromHex("ff3860")
warnStroke.Parent = warning
warning.Visible = false
warning.TextColor3 = Color3.fromHex("ffe0e6")
local levelNames = theme.Levels
local voteOutlines = {}
local activeLevel = 2
local myVote = nil
local voteButtons = {}
for i = 1, 3 do
    local b = Instance.new("TextButton")
    b.Name = "Voto" .. i
    b.Position = UDim2.fromScale(0.027 + (i - 1) * 0.32, 0.42)
    b.Size = UDim2.fromScale(0.304, 0.45)
    b.BackgroundColor3 = Color3.fromHex(theme.LevelColors[i])
    b.TextColor3 = Color3.fromHex(theme.Ink)
    b.Font = Enum.Font.GothamBlack
    b.TextSize = 14
    b.BorderSizePixel = 0
    b.Text = levelNames[i]
    b.Parent = queueBox
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 10)
    c.Parent = b
    voteOutlines[i] = theme.voteOutline(b)
    b.Activated:Connect(function()
        myVote = i
        net:FireServer("vote", i)
    end)
    voteButtons[i] = b
end
local creature = require(rs.Games.EscapaPuebloTest.Vigia)
local active, world, role, latest, draw, pos, direction, track
local markers = {}
local saved = {}
local muted = {}
local version = 0
local names = { "Cine", "Mercado", "Taller", "Metro", "NÚCLEO" }
local cyan = Color3.fromHex("78ffee")
local amber = Color3.fromHex("ffb472")
local crimson = Color3.fromHex("ff3658")
local sealed = false
local escapeMarker = nil
local escapePos = nil
local tauntAnchor = nil
local tauntGui = nil
local tauntLabel = nil
local tauntUntil = 0
local currentPhase = 1
local comboActive = false
local function bearing(delta)
    local look = workspace.CurrentCamera.CFrame.LookVector
    local ahead = look.X * delta.X + look.Z * delta.Z
    local side = look.X * delta.Z - look.Z * delta.X
    return ({ "↑", "↗", "→", "↘", "↓", "↙", "←", "↖" })[math.floor(math.atan2(side, ahead) * 4 / math.pi + 0.5) % 8 + 1]
end
local phaseLighting = {
    [1] = { Ambient = Color3.fromHex("06070d"), OutdoorAmbient = Color3.fromHex("080a14"), Brightness = 0.08 },
    [2] = { Ambient = Color3.fromHex("18050b"), OutdoorAmbient = Color3.fromHex("1e0810"), Brightness = 0.14 },
    [3] = { Ambient = Color3.fromHex("24060d"), OutdoorAmbient = Color3.fromHex("260a14"), Brightness = 0.18 },
    [4] = { Ambient = Color3.fromHex("30040a"), OutdoorAmbient = Color3.fromHex("28050b"), Brightness = 0.12 },
}
local function applyPhaseLight(phase)
    local cfg = phaseLighting[phase]
    if not cfg then
        return
    end
    local tween = game:GetService("TweenService")
    tween:Create(light, TweenInfo.new(0.8), cfg):Play()
end
local function seal(center)
    sealed = true
    for _, marker in markers do
        marker.Parent.Enabled = false
    end
    if escapeMarker then
        escapeMarker.Parent.Enabled = false
    end
    local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    local anchorPos = if root then root.Position else center
    local tween = game:GetService("TweenService")
    local whoosh = Instance.new("Sound")
    whoosh.Name = "PortalWhoosh"
    whoosh.SoundId = "rbxasset://sounds/electronicpingshort.wav"
    whoosh.PlaybackSpeed = 0.5
    whoosh.Volume = 0.5
    whoosh.Parent = world
    whoosh:Play()
    local indigo = Color3.fromHex("7b6dff")
    local brightCyan = Color3.fromHex("5ceeff")
    for k = 1, 3 do
        local ring = Instance.new("Part")
        ring.Name = "PortalAro"
        ring.Shape = Enum.PartType.Cylinder
        ring.Anchored = true
        ring.CanCollide = false
        ring.CanTouch = false
        ring.CanQuery = false
        ring.Material = Enum.Material.Neon
        ring.Color = if k % 2 == 0 then indigo else brightCyan
        ring.Transparency = 0.25
        ring.Size = V(0.25, 4, 4)
        ring.CFrame = C(anchorPos - V(0, 2.5, 0)) * R(0, 0, math.pi / 2)
        ring.Parent = world
        local delaySec = (k - 1) * 0.22
        task.delay(delaySec, function()
            if ring.Parent then
                tween:Create(
                    ring,
                    TweenInfo.new(1.6, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                    {
                        Size = V(0.18, 16, 16),
                        CFrame = C(anchorPos + V(0, 8, 0)) * R(0, 0, math.pi / 2),
                        Transparency = 0.9,
                    }
                ):Play()
            end
        end)
    end
    for j = 1, 12 do
        local beam = Instance.new("Part")
        beam.Name = "PortalHaz"
        beam.Anchored = true
        beam.CanCollide = false
        beam.CanTouch = false
        beam.CanQuery = false
        beam.Size = V(0.22, 16, 0.22)
        beam.Material = Enum.Material.Neon
        beam.Color = if j % 2 == 0 then indigo else brightCyan
        beam.Transparency = 0.15
        local angle = j * (math.pi * 2 / 12)
        local cfStart = C(anchorPos) * R(0, angle, 0) * C(0, 0, 9)
        local cfEnd = C(anchorPos + V(0, 5, 0)) * R(0, angle + 1.4, 0) * C(0, 0, 2.2)
        beam.CFrame = cfStart
        beam.Parent = world
        tween:Create(
            beam,
            TweenInfo.new(1.6, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut),
            { CFrame = cfEnd, Transparency = 0.85 }
        ):Play()
    end
    task.delay(1.2, function()
        if active and sealed then
            portalFade.Visible = true
            portalFade.BackgroundTransparency = 1
            tween:Create(
                portalFade,
                TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
                { BackgroundTransparency = 0 }
            ):Play()
        end
    end)
end
local deferredGui = nil
local deferredEnabled = true
local function restoreDeferredGui()
    if deferredGui and deferredGui.Parent then
        deferredGui.Enabled = deferredEnabled
    end
    deferredGui = nil
    deferredEnabled = true
end
local function start(job, center, points, order)
    restoreDeferredGui()
    portalFade.Visible = false
    portalFade.BackgroundTransparency = 1
    sealed = false
    active = true
    role = job
    currentPhase = 1
    escapePos = nil
    escapeMarker = nil

    world = Instance.new("Folder")
    world.Name = "CiudadLocal"
    world.Parent = workspace
    local model
    draw, model = creature(world)
    local outline = Instance.new("Highlight")
    outline.Adornee = model
    outline.DepthMode = Enum.HighlightDepthMode.Occluded
    outline.FillColor = Color3.fromHex("ff431e")
    outline.OutlineColor = Color3.fromHex("ff9552")
    outline.FillTransparency = 0.92
    outline.Parent = model
    comboActive = false
    direction = V(1, 0, 1).Unit
    local pueblo = player.PlayerGui:FindFirstChild("EnEstePueblo")
    if pueblo then
        saved.gui = pueblo
        saved.enabled = pueblo.Enabled
        pueblo.Enabled = false
    end
    for k, value in
        {
            ClockTime = 0,
            Brightness = 0.08,
            Ambient = Color3.fromHex("06070d"),
            OutdoorAmbient = Color3.fromHex("080a14"),
            ExposureCompensation = -0.45,
            FogColor = Color3.fromHex("05060b"),
            FogStart = 18,
            FogEnd = 82,
        }
    do
        saved[k] = light[k]
        light[k] = value
    end
    local assets = {}
    for _, name in { "Halloween Music Box", "LaCasona", "Creepy Night" } do
        local sound = rs:FindFirstChild(name)
        if sound then
            assets[sound.SoundId] = true
        end
    end
    for _, a in game.SoundService:GetChildren() do
        if a:IsA("AudioPlayer") and assets[a.Asset] then
            muted[a] = a.Volume
            a.Volume = 0
        end
    end
    track = Instance.new("Sound")
    local music = rs:FindFirstChild("LaCasona")
    track.SoundId = if music then music.SoundId else "rbxasset://sounds/action_falling.ogg"
    track.Looped = true
    track.Volume = if player:GetAttribute("MusicaSilenciada") then 0 else (if music then 0.34 else 0.13)
    track.PlaybackSpeed = 0.72
    track.Parent = world
    track:Play()
    local cloud = Instance.new("Part")
    cloud.Size = V(100, 1, 100)
    cloud.Anchored = true
    cloud.CanCollide = false
    cloud.CanQuery = false
    cloud.Transparency = 1
    cloud.Parent = world
    local rain = Instance.new("ParticleEmitter")
    rain.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    rain.EmissionDirection = Enum.NormalId.Bottom
    rain.Orientation = Enum.ParticleOrientation.VelocityParallel
    rain.Speed = NumberRange.new(77)
    rain.Rate = 340
    rain.Lifetime = NumberRange.new(0.52)
    rain.Size = NumberSequence.new(0.32)
    rain.Squash = NumberSequence.new(-0.85)
    rain.Transparency = NumberSequence.new(0.38)
    rain.Parent = cloud
    for i, k in order do
        names[i] = ({ "Cine", "Merc.", "Taller", "Metro" })[k]
    end
    for i, v in points do
        local anchor = cloud:Clone()
        anchor:ClearAllChildren()
        anchor.Size = V(1, 1, 1)
        anchor.Position = center + v + V(0, 13, 0)
        anchor.Parent = world
        local b = Instance.new("BillboardGui")
        b.Size = UDim2.fromOffset(94, 24)
        b.AlwaysOnTop = true
        b.Parent = anchor
        markers[i] = panel(b, "Way", 0, 0, 94, 24, 12)
    end
    local phase = 0
    local footsteps = Instance.new("Sound")
    footsteps.SoundId = "rbxasset://sounds/action_jump_land.mp3"
    footsteps.PlaybackSpeed = 0.48
    footsteps.Parent = world
    local lastFoot = 0
    local beat = 0
    local pulse = Instance.new("Sound")
    pulse.SoundId = "rbxasset://sounds/volume_slider.ogg"
    pulse.Volume = 0.35
    pulse.Parent = world
    local heartbeat = Instance.new("Sound")
    heartbeat.Name = "LatidoCorazon"
    heartbeat.SoundId = "rbxasset://sounds/action_jump_land.mp3"
    heartbeat.PlaybackSpeed = 0.35
    heartbeat.Volume = 0
    heartbeat.Parent = world
    local heartBeatCd = 0
    tauntAnchor = Instance.new("Part")
    tauntAnchor.Name = "VigiaTaunt"
    tauntAnchor.Size = V(1, 1, 1)
    tauntAnchor.Anchored = true
    tauntAnchor.CanCollide = false
    tauntAnchor.CanTouch = false
    tauntAnchor.CanQuery = false
    tauntAnchor.Transparency = 1
    tauntAnchor.Parent = world
    tauntGui = Instance.new("BillboardGui")
    tauntGui.Size = UDim2.fromOffset(220, 42)
    tauntGui.AlwaysOnTop = true
    tauntGui.MaxDistance = 140
    tauntGui.Enabled = false
    tauntGui.Parent = tauntAnchor
    tauntLabel = panel(tauntGui, "TauntText", 0, 0, 220, 42, 15)
    tauntLabel.TextColor3 = Color3.fromHex("ffeb70")
    tauntLabel.BackgroundColor3 = Color3.fromHex("260f36")
    tauntLabel.Font = Enum.Font.GothamBlack
    Instance.new("UIStroke", tauntLabel).Color = crimson
    run:BindToRenderStep("CiudadVigia", Enum.RenderPriority.Camera.Value + 2, function(dt)
        local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if not latest or not root then
            return
        end
        arcade.render(root, dt)
        cloud.Position = root.Position + V(0, 35, 0)
        if not pos or (latest - pos).Magnitude > 95 then
            pos = latest
        end
        local step = (latest - pos) * math.min(1, dt * 22)
        pos += step
        if step.Magnitude > 0.01 then
            direction = step.Unit
        end
        phase += math.min(step.Magnitude * 0.36, 0.6) + dt * 0.58
        local range = (root.Position - pos).Magnitude
        if not sealed and math.floor(phase / math.pi) ~= lastFoot and range < 95 then
            footsteps.Volume = (1 - range / 95) * 1.15
            footsteps:Play()
        end
        lastFoot = math.floor(phase / math.pi)
        local nearRatio = math.clamp(1 - range / 58, 0, 1)
        heartBeatCd -= dt
        if not sealed and nearRatio > 0.08 and heartBeatCd <= 0 then
            heartBeatCd = math.max(0.32, 0.95 - nearRatio * 0.6)
            heartbeat.Volume = 0.2 + nearRatio * 0.85
            heartbeat.PlaybackSpeed = 0.34 + nearRatio * 0.14
            heartbeat:Play()
        end
        beat -= dt
        if beat <= 0 then
            beat = 0.94 / track.PlaybackSpeed
            pulse.PlaybackSpeed = ({ 0.28, 0.42, 0.33, 0.31 })[math.floor(time() / 4) % 4 + 1]
            pulse:Play()
        end
        draw(CFrame.lookAt(pos, pos + direction) * R(0, 0, if stunned then 1.18 else 0), phase, charging)
        if tauntAnchor and tauntGui then
            local showTaunt = time() < tauntUntil
            tauntGui.Enabled = showTaunt
            if showTaunt then
                tauntAnchor.Position = pos + V(0, 12.5, 0)
            end
        end
        outline.OutlineTransparency = if charging then 0 else math.clamp((range - 35) / 55, 0.15, 1)
        outline.Enabled = range < 90 and not sealed
        track.PlaybackSpeed = if comboActive then 1.28 else 0.72 + 0.07 * (currentPhase - 1) + 0.4 * nearRatio
    end)
end
local function stop(deferGui)
    if not active then
        return
    end
    active = false
    run:UnbindFromRenderStep("CiudadVigia")
    world:Destroy()
    for k, value in saved do
        if k ~= "gui" and k ~= "enabled" then
            light[k] = value
        end
    end
    if saved.gui then
        if deferGui then
            deferredGui = saved.gui
            deferredEnabled = saved.enabled
            saved.gui.Enabled = false
        else
            saved.gui.Enabled = saved.enabled
        end
    end
    for a, vol in muted do
        if a.Parent then
            a.Volume = vol
        end
    end
    table.clear(saved)
    table.clear(muted)
    table.clear(markers)
    escapeMarker = nil
    escapePos = nil
    tauntAnchor = nil
    tauntGui = nil
    tauntLabel = nil
    tauntUntil = 0
    currentPhase = 1
    pos = nil
    latest = nil
    draw = nil
    track = nil
end
player:GetAttributeChangedSignal("MusicaSilenciada"):Connect(function()
    if track and track.Parent then
        local music = rs:FindFirstChild("LaCasona")
        track.Volume = if player:GetAttribute("MusicaSilenciada") then 0 else (if music then 0.34 else 0.13)
    end
end)
player:GetAttributeChangedSignal("Fuera"):Connect(function()
    if active and saved.gui then
        local down = player:GetAttribute("Fuera") == true
        saved.gui.Enabled = down
        gui.Enabled = not down
    end
end)
net.OnClientEvent:Connect(
    function(
        cmd,
        a,
        b,
        left,
        alive,
        held,
        repair,
        safe,
        used,
        _present,
        score,
        combo,
        cd,
        frenzy,
        mode,
        bonk,
        phase,
        _sealProg,
        _goldId,
        _goldPos,
        gatePos,
        status
    )
        if cmd == "pop" then
            arcade.pop(a, b)
            return
        end
        if cmd == "bite" then
            arcade.pop("ÑAM ×" .. left, b, a, left)
            return
        end
        if cmd == "gold" then
            arcade.gold(b)
            return
        end
        if cmd == "powerup" then
            arcade.powerup(a, b)
            return
        end
        if cmd == "taunt" then
            if tauntLabel and tauntGui then
                tauntLabel.Text = tostring(a or "")
                tauntUntil = time() + 2.6
                tauntGui.Enabled = true
            end
            return
        end
        if cmd == "phase" and active then
            currentPhase = a or 1
            applyPhaseLight(currentPhase)
            arcade.phase(currentPhase)
            if b then
                escapePos = b
                if not escapeMarker and world then
                    local anchor = Instance.new("Part")
                    anchor.Size = V(1, 1, 1)
                    anchor.Anchored = true
                    anchor.CanCollide = false
                    anchor.CanQuery = false
                    anchor.Transparency = 1
                    anchor.Position = b + V(0, 18, 0)
                    anchor.Parent = world
                    local bg = Instance.new("BillboardGui")
                    bg.Size = UDim2.fromOffset(146, 32)
                    bg.AlwaysOnTop = true
                    bg.Parent = anchor
                    escapeMarker = panel(bg, "EscapeWay", 0, 0, 146, 32, 13)
                    escapeMarker.TextColor3 = crimson
                    escapeMarker.Font = Enum.Font.GothamBlack
                end
            end
            return
        end
        if cmd ~= "exit" then
            restoreDeferredGui()
        end
        district.reset(cmd)
        version += 1
        local down = active and player:GetAttribute("Fuera") == true
        gui.Enabled = not down or cmd == "exit"
        if active and saved.gui then
            saved.gui.Enabled = down
        end
        quit.Visible = cmd ~= "exit" and cmd ~= "seal"
        queueBox.Visible = cmd == "queue"
        hint.Visible = cmd ~= "queue"
        warning.Visible = false
        if cmd == "exit" then
            stop(true)
            myVote = nil
            header.Text = a .. (if left then "   •   RANGO " .. left else "")
            hint.Text = (if alive then "¡ESCAPASTE! Ahora escapa del pueblo de noche…\n" else "")
                .. "Puntos  "
                .. (b or 0)
                .. "    •    Récord de sesión  "
                .. arcade.stop(b)
                .. string.format("\n%d reparaciones • %d rescates • %d esquivas", held or 0, repair or 0, safe or 0)
                .. (if used and used ~= "" then "\n" .. tostring(used) else "")
            local id = version
            if alive and portalFade.Visible then
                local tween = game:GetService("TweenService")
                local fadeOut = tween:Create(
                    portalFade,
                    TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                    { BackgroundTransparency = 1 }
                )
                fadeOut:Play()
                fadeOut.Completed:Once(function()
                    if version == id then
                        portalFade.Visible = false
                    end
                end)
            else
                portalFade.Visible = false
                portalFade.BackgroundTransparency = 1
            end
            task.delay(if alive then 1.5 else 4.5, function()
                if version == id then
                    gui.Enabled = false
                    portalFade.Visible = false
                    portalFade.BackgroundTransparency = 1
                    restoreDeferredGui()
                end
            end)
        elseif cmd == "queue" then
            activeLevel = b or 2
            local votes = left or { 0, 0, 0 }
            header.Text = "CIUDAD   /   " .. levelNames[activeLevel] .. "   •   " .. a .. " s"
            queueTitle.Text = I.t("Votá la dificultad • El rol es aleatorio al empezar")
            for i = 1, 3 do
                local btn = voteButtons[i]
                local count = votes[i] or 0
                local isWinner = i == activeLevel
                local isMine = i == myVote
                btn.Text = (if isMine then "✓ " else "") .. I.t(levelNames[i]) .. "  ·  " .. count
                btn.BackgroundColor3 = Color3.fromHex(theme.LevelColors[i])
                btn.TextColor3 = Color3.fromHex(theme.Ink)
                voteOutlines[i].Enabled = isWinner or isMine
            end
        elseif cmd == "seal" and active then
            header.Text = "FASE 1 COMPLETADA • ¡AL PUEBLO!"
            hint.Text = "Saliste de la Ciudad. Ahora escapá del pueblo de noche…"
            seal(a)
        elseif cmd == "start" then
            activeLevel = alive or 2
            myVote = nil
            start(a, b, held, repair)
            arcade.start(world, left)
        elseif cmd == "tick" and active then
            latest = a
            stunned = bonk
            local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
            charging = status.burst
            local danger = root ~= nil and (root.Position - a).Magnitude < 58
            arcade.tick(
                score,
                combo,
                cd,
                frenzy,
                mode,
                phase or currentPhase,
                danger,
                safe,
                status.streak,
                status.bounty,
                status
            )
            if gatePos and not escapePos then
                escapePos = gatePos
            end
            local mins = math.floor(left / 60)
            local secs = left % 60
            local pNum = phase or currentPhase
            local litCount = 0
            local low
            for i, seconds in b do
                if seconds > 0 then
                    litCount += 1
                end
                if seconds == 10 or seconds == 3 then
                    low = names[i] .. " • " .. seconds .. " s"
                end
            end
            local timeStr = string.format("%d:%02d", mins, secs)
            if status.scanCountdown and status.scanCountdown > 0 then
                header.Text = string.format("⚠ ESCANEO EN %d — ¡CORRE A UNA LUZ!", status.scanCountdown)
                headerStroke.Color = Color3.fromHex("ff2a55")
            elseif pNum == 1 then
                header.Text = string.format("⚡ GENERADORES %d/4   •   %s", litCount, timeStr)
                headerStroke.Color = Color3.fromHex("4be8ff")
            elseif pNum == 2 then
                header.Text = string.format("🔑 BUSCA LA LLAVE DORADA   •   %s", timeStr)
                headerStroke.Color = Color3.fromHex("ffd45a")
            else
                header.Text = string.format("🚪 ¡CORRE AL PORTÓN!   •   %s", timeStr)
                headerStroke.Color = Color3.fromHex("ff3860")
            end
            header.TextColor3 = if pNum >= 3 then crimson elseif pNum == 2 then Color3.fromHex("ffd45a") elseif safe then cyan else amber
            if danger then
                warning.Visible = true
                warning.Text = if safe
                    then I.t("✓ A SALVO")
                    elseif pNum >= 3 then I.t("¡CORRE!")
                    else I.t("¡CORRE! USA TURBO (Q)")
            end
            if left <= 0 then
                header.Text = "SIN TIEMPO • " .. alive .. " en pie"
                header.TextColor3 = crimson
                headerStroke.Color = Color3.fromHex("ff2a55")
            end
            local defend = role == "Guardia" and not status.backup
            local nearest, best = nil, math.huge
            if root and pNum == 1 and not defend then
                for i, seconds in b do
                    local gap = (markers[i].Parent.Parent.Position - root.Position).Magnitude
                    if seconds == 0 and gap < best then
                        nearest, best = i, gap
                    end
                end
            end
            for i, m in markers do
                m.Parent.Enabled = i == nearest and not repair
                if i == nearest then
                    m.Text = "⚡ " .. names[i] .. " ↓"
                    m.TextColor3 = amber
                end
            end
            local target = if pNum == 2 then status.keyTarget elseif pNum == 1 and defend then a
                elseif nearest then markers[nearest].Parent.Parent.Position else nil
            if escapeMarker and root and escapePos then
                escapeMarker.Parent.Enabled = pNum >= 3
                escapeMarker.Text = "🚪 PORTÓN • " .. math.floor((root.Position - escapePos).Magnitude) .. " m"
            end
            local urgentHint = if status.frozen
                then "⚠ ¡PARALIZADO! Espera 2.5 s"
                elseif left <= 0 then "Sin energía. ¡Sobrevive hasta el final!"
                elseif repair then "⚡ ¡Quédate aquí!  " .. repair .. " s"
                elseif status.crossed then "✓ ¡Saliste!"
                elseif status.trapped then "ATRAPADO • Espera el rescate"
                else nil
            if not urgentHint and target and root and (status.scanCountdown or 0) <= 0 then
                local action = if pNum == 2 then "Recoge la llave dorada"
                    elseif defend then "Protege al grupo. Apunta al Vigía"
                    else "Acércate y enciende la luz"
                urgentHint = bearing(target - root.Position) .. "   " .. I.t(action)
            end
            hint.Position = UDim2.new(0.5, 0, 0, 54)
            if urgentHint then
                hint.Visible = true
                hint.Text = urgentHint
                hintStroke.Color = if status.frozen or left <= 0 then Color3.fromHex("ff3860") else Color3.fromHex("4be8ff")
            else
                hint.Visible = false
            end
            warning.Position = UDim2.new(
                0.5,
                0,
                0,
                if hint.Visible then 90 else 54
            )
            status.low = low
            district.update(status, role, hint, warning, root, left, header)
            if danger and not safe and not status.crossed and not status.trapped then
                warning.Text = bearing(a - root.Position) .. "  " .. I.t("¡VIENE EL VIGÍA!")
                warning.Visible = true
            end
            arcade.enableTurbo(not status.crossed and not status.trapped)
            comboActive = frenzy > 0
        end
    end
)
