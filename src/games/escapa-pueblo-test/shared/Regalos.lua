local V, C, R = Vector3.new, CFrame.new, CFrame.Angles
local RS = game.ReplicatedStorage
local catalog =
    require(game:GetService("ReplicatedStorage"):WaitForChild("Games"):WaitForChild("EscapaPuebloTest").Catalogo)
local prizes = RS:WaitForChild("Premios")
local function controls(state, ui, hud, screen, I)
    local p = game.Players.LocalPlayer
    local remote = state:WaitForChild("Altura")
    local input = game:GetService("UserInputService")
    local mobile = input.TouchEnabled and not input.KeyboardEnabled
    local up, upTxt =
        ui.button(hud, "", mobile and 0.275 or 0.258, 0.887, mobile and 0.135 or 0.150, 0.077, "15686d", "ffffff")
    local down, downTxt =
        ui.button(hud, "", mobile and 0.590 or 0.592, 0.887, mobile and 0.135 or 0.150, 0.077, "372765", "ffffff")
    up.Name = "Subir"
    down.Name = "Bajar"
    local keycaps = {}
    for i, b in { up, down } do
        b.Selectable = false
        local cap = ui.round(ui.frame(b, 0.155, 0.57, 0.69, 0.335, i == 1 and "0a454d" or "23174b"), 5)
        ui.label(cap, "", 0.03, 0.05, 0.94, 0.9, "ffffff")
        keycaps[i] = cap
    end
    local tv = game.GuiService:IsTenFootInterface()
    local xbox = input:GetStringForKeyCode(Enum.KeyCode.ButtonR2) == "ButtonRT"
    local held = {}
    local last, sent = 0, 0
    local function send()
        local n = 0
        for _, dir in held do
            n += dir
        end
        n = math.sign(n)
        if n ~= last or (n ~= 0 and os.clock() - sent >= 0.2) then
            remote:FireServer(n)
            last = n
            sent = os.clock()
        end
    end
    local function release()
        table.clear(held)
        send()
    end
    for i, b in { up, down } do
        b.Visible = false
        ui.new("UIStroke", b, {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Thickness = 2,
            Color = Color3.fromHex(i == 1 and "71ffda" or "cc99ff"),
        })
        b.InputBegan:Connect(function(key)
            if
                b.Visible
                and (
                    key.UserInputType == Enum.UserInputType.Touch
                    or key.UserInputType == Enum.UserInputType.MouseButton1
                )
            then
                local dir = i == 1 and 1 or -1
                if dir == 1 and not p:GetAttribute("Volando") then
                    for k, v in held do
                        if v < 0 then
                            held[k] = nil
                        end
                    end
                    last = 0
                end
                held[key] = dir
                local conn
                conn = key.Changed:Connect(function()
                    if
                        key.UserInputState == Enum.UserInputState.End
                        or key.UserInputState == Enum.UserInputState.Cancel
                    then
                        if conn then
                            conn:Disconnect()
                            conn = nil
                        end
                        if held[key] then
                            held[key] = nil
                            send()
                        end
                    end
                end)
                send()
            end
        end)
    end
    local keys =
        { [Enum.KeyCode.Space] = 1, [Enum.KeyCode.Q] = -1, [Enum.KeyCode.ButtonR2] = 1, [Enum.KeyCode.ButtonL2] = -1 }
    local allowProcessed = {
        [Enum.KeyCode.Space] = true,
        [Enum.KeyCode.ButtonR2] = true,
        [Enum.KeyCode.ButtonL2] = true,
    }
    input.InputBegan:Connect(function(key, processed)
        local dir = keys[key.KeyCode]
        if up.Visible and dir and (not processed or allowProcessed[key.KeyCode]) and not input:GetFocusedTextBox() then
            if dir == 1 and not p:GetAttribute("Volando") then
                for k, v in held do
                    if v < 0 then
                        held[k] = nil
                    end
                end
                last = 0
            end
            held[key] = dir
            send()
        end
    end)
    input.InputEnded:Connect(function(key)
        if held[key] then
            held[key] = nil
            send()
        end
    end)
    input.WindowFocusReleased:Connect(release)
    input.TextBoxFocused:Connect(release)
    local drive, rig, jump, pose
    local velocity, steer, alt, speedY
    local wasFlying = false
    local jumping = Enum.HumanoidStateType.Jumping
    local function reset()
        if pose then
            pose:Stop(0.12)
            pose:Destroy()
            pose = nil
        end
        if drive then
            drive:Destroy()
            drive = nil
        end
        if rig and rig.Parent then
            rig:SetStateEnabled(jumping, jump)
        end
        rig = nil
    end
    p:GetAttributeChangedSignal("Vuelo"):Connect(function()
        if p:GetAttribute("Vuelo") == "Alfombra" then
            screen.Panel.Visible = false
        end
    end)
    game:GetService("RunService").PreSimulation:Connect(function(dt)
        local ch = p.Character
        local r = ch and ch:FindFirstChild("HumanoidRootPart")
        local h = ch and ch:FindFirstChildOfClass("Humanoid")
        local ready = hud.Visible
            and state:GetAttribute("Fase") == "Plaza"
            and p:GetAttribute("Vuelo") == "Alfombra"
            and p:GetAttribute("Pase")
            and h
            and h.Health > 0
            and not h.Sit
            and r
            and not r.Anchored
        local flying = ready and p:GetAttribute("Volando")
        if wasFlying and not flying then
            for k, v in held do
                if v < 0 then
                    held[k] = nil
                end
            end
            if not next(held) then
                last = 0
            end
        end
        wasFlying = flying == true
        local show = ready and not screen.Panel.Visible and not hud.Sonidos.Visible
        up.Visible = show == true
        down.Visible = up.Visible and flying == true
        if show then
            local pad = tv or input.PreferredInput == Enum.PreferredInput.Gamepad
            local pc = not pad and input.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
            upTxt.Text = "▲ " .. I.t(flying and "SUBIR" or "DESPEGAR")
            downTxt.Text = "▼ " .. I.t("BAJAR")
            for i, cap in keycaps do
                local label = i == 1 and upTxt or downTxt
                cap.Visible = pc or pad
                label.Size = UDim2.fromScale(0.92, cap.Visible and 0.43 or 0.6)
                label.Position = UDim2.fromScale(0.04, cap.Visible and 0.08 or 0.2)
                cap.TextLabel.Text = i == 1 and (pc and I.t("ESPACIO") or (xbox and "RT" or "R2"))
                    or (pc and "Q" or (xbox and "LT" or "L2"))
            end
            send()
        elseif last ~= 0 or next(held) then
            release()
        end
        local a = flying and r:FindFirstChild("AnclajeAlfombra")
        if drive and (drive.Parent ~= a or rig ~= h) then
            reset()
        end
        if not a then
            return
        end
        if not drive then
            rig = h
            jump = h:GetStateEnabled(jumping)
            h:SetStateEnabled(jumping, false)
            drive = Instance.new("LinearVelocity")
            drive.Name = "DireccionAlfombra"
            drive.Attachment0 = a
            drive.RelativeTo = Enum.ActuatorRelativeTo.World
            drive.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
            drive.PrimaryTangentAxis = Vector3.xAxis
            drive.SecondaryTangentAxis = Vector3.zAxis
            drive.ForceLimitsEnabled = true
            drive.MaxForce = math.max(1, r.AssemblyMass) * 120
            local v = r.AssemblyLinearVelocity
            velocity = Vector2.new(v.X, v.Z)
            steer = velocity
            alt = r.Position.Y + 1.1
            speedY = 6
            -- Liberar el apoyo del Humanoid antes de aplicar la subida progresiva.
            h:ChangeState(Enum.HumanoidStateType.Freefall)
            drive.PlaneVelocity = velocity
            drive.Parent = a
            local anim = ch:FindFirstChild("Animate")
            local idle = anim and anim:FindFirstChild("idle")
            local clip = idle and idle:FindFirstChildOfClass("Animation")
            local animator = h:FindFirstChildOfClass("Animator")
            if clip and animator then
                local ok, track = pcall(animator.LoadAnimation, animator, clip)
                if ok then
                    pose = track
                    pose.Priority = Enum.AnimationPriority.Movement
                    pose.Looped = true
                    pose:Play(0.16)
                end
            end
        end
        local dir = show and h.MoveDirection or Vector3.zero
        -- Filtrar los cambios de dirección sin depender de la tasa de fotogramas.
        dt = math.min(dt, 0.08)
        local goal = Vector2.new(dir.X, dir.Z) * 24
        steer = steer:Lerp(goal, 1 - math.exp(-12 * dt))
        velocity = velocity:Lerp(steer, 1 - math.exp(-20 * dt))
        drive.PlaneVelocity = velocity
        -- El servidor decide la altura. La simulación local interpola cada muestra
        -- para que el despegue y los cambios de altura no sigan el ritmo de la red.
        local lift = a:FindFirstChild("Sustentacion")
        if lift then
            local target = a:GetAttribute("DestinoY") or alt
            local gap = target - alt
            local desired = math.clamp(gap * 13, -15, 15)
            speedY += (desired - speedY) * (1 - math.exp(-26 * dt))
            alt += math.clamp(speedY * dt, math.min(0, gap), math.max(0, gap))
            lift.Position = V(r.Position.X, alt, r.Position.Z)
        end
    end)
end
return function(state, ui, hud, screen, I)
    controls(state, ui, hud, screen, I)
    local models = {}
    local wingState = {}
    local wheel, base
    local function delete(p)
        if models[p] then
            for _, m in models[p] do
                m:Destroy()
            end
            models[p] = nil
        end
        wingState[p] = nil
    end
    local function getVisibleHeadTop(ch, head)
        local baseTop = head.Size.Y * 0.5
        local topY = baseTop
        for _, item in ch:GetChildren() do
            if item:IsA("Accessory") then
                local handle = item:FindFirstChild("Handle")
                if handle and handle:IsA("BasePart") and handle.Transparency < 0.95 then
                    local rel = handle.Position.Y + handle.Size.Y * 0.5 - head.Position.Y
                    if rel > baseTop and rel < 2.2 then
                        topY = math.max(topY, rel)
                    end
                end
            end
        end
        return topY
    end
    game.Players.PlayerRemoving:Connect(delete)
    local run = game:GetService("RunService")
    run:BindToRenderStep("AlfombrasPlaza", Enum.RenderPriority.Character.Value + 1, function()
        for pl, group in models do
            local carpet = group.Alfombra
            if not carpet then
                continue
            end
            local ch = pl.Character
            local root = ch and ch:FindFirstChild("HumanoidRootPart")
            local h = ch and ch:FindFirstChildOfClass("Humanoid")
            if not root or not h then
                continue
            end
            local head = ch:FindFirstChild("Head")
            local charH = h.HipHeight + root.Size.Y + (head and head.Size.Y or 1.2)
            local cScale = math.clamp(charH / 5.0, 0.72, 1.35)
            if carpet:GetAttribute("Tam") ~= cScale then
                carpet:ScaleTo(cScale)
                carpet:SetAttribute("Tam", cScale)
            end
            local leg = ch:FindFirstChild("Left Leg")
            local foot = ch:FindFirstChild("LeftFoot") or ch:FindFirstChild("RightFoot")
            local offset
            if foot then
                offset = math.max(1.2, (root.Position.Y - (foot.Position.Y - foot.Size.Y * 0.5)) + 0.14 * cScale)
            else
                offset = h.HipHeight + root.Size.Y * 0.5 + 0.18 * cScale + (leg and leg.Size.Y or 0)
            end
            carpet:PivotTo(root.CFrame * C(0, -offset, 0))
        end
    end)
    local cachedFair = nil
    local lastWheel = 0
    run.RenderStepped:Connect(function(dt)
        local t = os.clock()
        local plaza = state:GetAttribute("Fase") == "Plaza"
        if not wheel or not wheel.Parent then
            if not cachedFair or not cachedFair.Parent then
                cachedFair = workspace.Pueblo:FindFirstChild("Feria")
            end
            local w = cachedFair and cachedFair:FindFirstChild("Rueda")
            if w ~= wheel then
                wheel = w
                base = w and w:GetPivot()
            end
        end
        if wheel and t - lastWheel >= 0.024 then
            lastWheel = t
            wheel:PivotTo(base * R(0, 0, t * 0.73))
        end
        for _, p in game.Players:GetPlayers() do
            local ch = p.Character
            local r = ch and ch:FindFirstChild("HumanoidRootPart")
            local head = ch and ch:FindFirstChild("Head")
            local h = ch and ch:FindFirstChildOfClass("Humanoid")
            if
                not (r and h and head and p:GetAttribute("Activo"))
                or p:GetAttribute("Dentro")
                or p:GetAttribute("Fuera")
            then
                delete(p)
                continue
            end
            local torso = ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso") or r
            models[p] = models[p] or {}
            local group = models[p]
            for _, it in catalog.items do
                local o = group[it.id]
                local on = p:GetAttribute(it.slot) == it.id and (plaza or it.slot == "Cabeza" or it.slot == "Espalda")
                if it.slot == "Vuelo" then
                    on = on and p:GetAttribute("Volando")
                end
                if not on then
                    if o then
                        o:Destroy()
                        group[it.id] = nil
                    end
                    if it.slot == "Espalda" then
                        wingState[p] = nil
                    end
                    continue
                end
                local fresh = not o
                if fresh then
                    o = prizes[it.id]:Clone()
                    group[it.id] = o
                    if it.slot == "Pet" then
                        o:ScaleTo(0.64)
                    end
                    o.Parent = workspace
                end
                if it.slot == "Pet" then
                    local sideX = math.max(2.2, torso.Size.X * 1.15 + 0.85)
                    local hoverY = (head.Position.Y - r.Position.Y) - 0.35 + 0.30 * math.sin(t * 3)
                    local cf = r.CFrame * C(sideX, hoverY, 2.0) * R(0, math.pi, 0)
                    if fresh or (o:GetPivot().Position - cf.Position).Magnitude > 18 then
                        o:PivotTo(cf)
                    else
                        o:PivotTo(o:GetPivot():Lerp(cf, 1 - math.exp(-(group.Alfombra and 14 or 6) * dt)))
                    end
                elseif it.slot == "Vuelo" then
                    continue
                elseif it.slot == "Espalda" then
                    local bodyScale = math.clamp((torso.Size.X * 0.5 + torso.Size.Y * 0.5) / 1.8, 0.55, 1.45)
                    local scale = bodyScale * (plaza and 0.78 or 0.56)
                    if o:GetAttribute("Tam") ~= scale then
                        o:ScaleTo(scale)
                        o:SetAttribute("Tam", scale)
                    end
                    local backZ = torso.Size.Z * 0.5 + 0.08 * scale
                    local upY = torso.Name == "UpperTorso" and torso.Size.Y * 0.08 or torso.Size.Y * 0.22
                    local baseCf = torso.CFrame * C(0, upY, backZ)
                    local centro = o:FindFirstChild("Centro")
                    local alaIzq = o:FindFirstChild("AlaIzq")
                    local alaDer = o:FindFirstChild("AlaDer")
                    if centro and alaIzq and alaDer then
                        local ws = wingState[p]
                        if not ws then
                            ws = { phase = 0, amp = 0.14 }
                            wingState[p] = ws
                        end
                        local spd = Vector2.new(r.AssemblyLinearVelocity.X, r.AssemblyLinearVelocity.Z).Magnitude
                        local air = p:GetAttribute("Volando") == true or h.FloorMaterial == Enum.Material.Air
                        local freq, targetAmp = 2.1, 0.14
                        if air then
                            freq, targetAmp = 8.2, 0.44
                        elseif spd > 4 then
                            freq, targetAmp = 5.4, 0.28
                        end
                        ws.phase += dt * freq
                        ws.amp += (targetAmp - ws.amp) * math.min(1, dt * 8)
                        local flap = 0.26 + math.sin(ws.phase) * ws.amp
                        local lift = math.cos(ws.phase) * ws.amp * 0.22
                        centro:PivotTo(baseCf)
                        alaIzq:PivotTo(
                            baseCf * C(-0.34 * scale, 0.14 * scale, 0.06 * scale) * R(lift, flap, -flap * 0.16)
                        )
                        alaDer:PivotTo(
                            baseCf * C(0.34 * scale, 0.14 * scale, 0.06 * scale) * R(lift, -flap, flap * 0.16)
                        )
                    else
                        o:PivotTo(baseCf)
                    end
                else
                    local headScale =
                        math.clamp(math.max(head.Size.Y, math.min(head.Size.X, head.Size.Z)) / 1.15, 0.62, 1.50)
                    local crownScale = headScale * 0.85
                    if o:GetAttribute("Tam") ~= crownScale then
                        o:ScaleTo(crownScale)
                        o:SetAttribute("Tam", crownScale)
                    end
                    local topY = getVisibleHeadTop(ch, head)
                    o:PivotTo(head.CFrame * C(0, topY + 0.36 * headScale + 0.07 * math.sin(t * 3), 0))
                end
            end
        end
    end)
end
