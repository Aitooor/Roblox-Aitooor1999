local RS = game.ReplicatedStorage
local Run = game:GetService("RunService")
local R = CFrame.Angles
local M = { cooldown = 9 }
M.items = {
    { name = "Pisotón", cost = 0, asset = "Pisada", rate = 0.8, col = "67eed8" },
    { name = "Cascabeles", cost = 250, flag = "EmoteCascabel", asset = "Cascabeles", rate = 1.36, col = "ffcb53" },
    { name = "Aullido", cost = 600, flag = "EmoteAullido", asset = "Rugido", rate = 1.15, col = "ff7793" },
    { name = "Huss Huss Huss", cost = 1250, flag = "EmoteHush", col = "ff6bac" },
    {
        name = "Six Seven",
        cost = 1800,
        flag = "Emote67",
        asset = "Cascabeles",
        rate = 1.89,
        col = "bb9aff",
        speech = "Six! Seven!",
    },
    {
        name = "Backflip",
        cost = 2200,
        flag = "EmoteSalto",
        asset = "rbxasset://sounds/action_falling.ogg",
        rate = 2.4,
        col = "6acaff",
    },
}
function M.owned(p, item)
    return not item.flag or p:GetAttribute(item.flag) == true
end
local function gesture(pl, id)
    local ch = pl.Character
    if not ch then
        return
    end
    local joints = {}
    for _, j in ch:GetDescendants() do
        if
            (j:IsA("Motor6D") or j:IsA("AnimationConstraint"))
            and (
                j.Name:find("Shoulder")
                or j.Name:find("Elbow")
                or j.Name:find("Hip")
                or j.Name == "Root"
                or j.Name == "RootJoint"
                or j.Name:find("Knee")
                or j.Name:find("Wrist")
                or j.Name == "Waist"
                or j.Name == "Neck"
            )
        then
            table.insert(joints, j)
        end
    end
    local now = os.clock()
    local duration = id == 5 and 2.8 or 1.75
    local h = ch:FindFirstChildOfClass("Humanoid")
    local r6 = h and h.RigType == Enum.HumanoidRigType.R6
    local rootBase = {}
    local con
    con = Run.PreSimulation:Connect(function()
        local t = os.clock() - now
        if t > duration or not ch.Parent or pl:GetAttribute("Gano") or pl:GetAttribute("Fuera") then
            for j, initial in rootBase do
                if j.Parent then
                    j.Transform = initial
                end
            end
            con:Disconnect()
            return
        end
        local blend = math.min(1, t * 6, (duration - t) * 5)
        for _, j in joints do
            if not j.Parent then
                continue
            end
            local side = j.Name:find("Left") and -1 or 1
            local arm = j.Name:find("Shoulder")
            local rot
            if id == 1 then
                local kick = math.sin(t * math.pi * 2 / 0.68) * side
                if arm then
                    rot = R(-0.45 * kick, 0, side * 0.36)
                elseif j.Name:find("Hip") then
                    rot = R(0.99 * math.max(0, kick), 0, 0)
                elseif j.Name == "Waist" then
                    rot = R(-0.18, 0, 0.16 * kick * side)
                end
            elseif id == 2 then
                local swing = math.sin(17 * t) * side
                if arm then
                    rot = R(1.44 + 0.33 * swing, 0, side * 0.88)
                elseif j.Name:find("Elbow") then
                    rot = R(0.89 + 0.52 * swing, 0, 0)
                elseif j.Name == "Waist" then
                    rot = R(0, 0.43 * math.sin(t * 8), 0.1 * swing)
                end
            elseif id == 5 then
                local lift = side * math.sin(t * 8.4)
                if arm then
                    rot = r6 and R(0, 0, side * (1.21 + 0.42 * lift)) or R(0.48 + 0.43 * lift, 0, 0.34 * side)
                elseif j.Name:find("Elbow") then
                    rot = R(1.14 + 0.26 * lift, 0, 0)
                elseif j.Name:find("Wrist") then
                    rot = R(0.08, side * 1.51, 0)
                elseif j.Name == "Waist" then
                    rot = R(-0.1, 0, 0.13 * math.sin(t * 8.4))
                end
            elseif id == 6 then
                local f = math.clamp((t - 0.24) / 1.15, 0, 1)
                local tuck = math.sin(math.pi * f) ^ 2
                local crouch = math.max(0, 1 - math.abs(t - 0.19) / 0.19) + math.max(0, 1 - math.abs(t - 1.44) / 0.17)
                if j.Name == "Root" or j.Name == "RootJoint" then
                    rootBase[j] = rootBase[j] or j.Transform
                    local height = 4 * f * (1 - f) * 3.48 - 0.29 * crouch
                    local angle = 2 * math.pi * f * f * (3 - 2 * f)
                    local cf = CFrame.new(0, height, 0) * R(angle, 0, 0)
                    if r6 then
                        cf = j.C0:Inverse() * cf * j.C0
                    end
                    j.Transform = cf * rootBase[j]
                elseif arm then
                    rot = R(2.85 * math.sin(math.pi * f) - 1.82 * tuck - 0.83 * crouch, 0, side * 0.24)
                elseif j.Name:find("Hip") then
                    rot = R(1.93 * tuck + 0.5 * crouch, 0, 0)
                elseif j.Name:find("Knee") then
                    rot = R(-1.78 * tuck - 0.7 * crouch, 0, 0)
                elseif j.Name == "Waist" then
                    rot = R(-0.45 * tuck - 0.32 * crouch, 0, 0)
                elseif j.Name == "Neck" then
                    rot = R(-0.34 * tuck, 0, 0)
                end
            else
                if arm then
                    rot = R(1.2, -side * 0.68, side * 0.23)
                elseif j.Name:find("Elbow") then
                    rot = R(1.75, -side * 0.44, 0)
                elseif j.Name == "Neck" then
                    rot = R(0.54 + 0.07 * math.sin(t * 21), 0, 0)
                elseif j.Name == "Waist" then
                    rot = R(0.23, 0, 0)
                end
            end
            if rot then
                j.Transform = j.Transform:Lerp(rot, blend)
            end
        end
    end)
end
function M.ui(ui, screen, hud, p, state, I, audio, output)
    local T = I.t
    local frame, round, button, label, new = ui.frame, ui.round, ui.button, ui.label, ui.new
    local remote = state:WaitForChild("Emote")
    local ink, white = "16162f", "fff7e5"
    local open, caption = button(hud, "", 0.421, 0.887, 0.158, 0.077, "7343cc", white)
    open.Name = "Emotes"
    new(
        "UIStroke",
        open,
        { Thickness = 2, Color = Color3.fromHex("b78aff"), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }
    )
    local panel = round(frame(hud, 0.187, 0.19, 0.626, 0.62, ink, 0.016), 17)
    panel.Visible = false
    panel.Name = "Sonidos"
    panel.BackgroundColor3 = Color3.new(1, 1, 1)
    new("UIGradient", panel, {
        Color = ColorSequence.new(Color3.fromHex("45277a"), Color3.fromHex("111331")),
        Rotation = 62,
    })
    new("UIStroke", panel, {
        Color = Color3.fromHex("bc88ff"),
        Thickness = 3,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    })
    local title = label(panel, "♪ EMOTES", 0.045, 0.042, 0.38, 0.105, "ffcd4d")
    title.TextXAlignment = Enum.TextXAlignment.Left
    local balance = label(panel, "", 0.46, 0.046, 0.36, 0.09, "ffcd4d")
    local close = button(panel, "×", 0.888, 0.036, 0.082, 0.115, "dc355d", white)
    round(close, 9)
    new("UIStroke", close, {
        Color = Color3.fromHex("ff8ba3"),
        Thickness = 2,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    })
    local sub = label(panel, "", 0.035, 0.163, 0.93, 0.06, "e6ddff", Enum.Font.GothamMedium)
    sub.TextWrapped = true
    sub.Visible = false
    local rows = {}
    local armed = nil
    panel:GetPropertyChangedSignal("Visible"):Connect(function()
        pcall(function()
            game.StarterGui:SetCoreGuiEnabled(
                Enum.CoreGuiType.Chat,
                not panel.Visible and not screen.Panel.Visible and p:GetAttribute("Activo") == true
            )
        end)
    end)
    local function hide()
        armed = nil
        panel.Visible = false
    end
    close.Activated:Connect(hide)
    open.Activated:Connect(function()
        if panel.Visible then
            hide()
        else
            panel.Visible = true
        end
    end)
    state:GetAttributeChangedSignal("Fase"):Connect(hide)
    local function refresh()
        local phase = state:GetAttribute("Fase")
        local lobby = phase == "Plaza"
        local cd = math.max(0, math.ceil((p:GetAttribute("ProximoEmote") or 0) - workspace:GetServerTimeNow()))
        open.Visible = not p:GetAttribute("EnEspera")
            and (lobby or phase == "Casa" or phase == "Noche")
            and not (
                p:GetAttribute("Fuera")
                or p:GetAttribute("Gano")
                or p:GetAttribute("Dentro")
                or screen.Panel.Visible
            )
        caption.Text = cd > 0 and ("♪   " .. cd .. " s") or ("♪ " .. T("EMOTES"))
        if not open.Visible then
            hide()
        end
        if not panel.Visible then
            return
        end
        balance.Text = "◆ " .. (p:GetAttribute("Monedas") or 0)
        sub.Text = T(
            lobby and "Desbloqueá sonidos con monedas. Probá los tuyos acá."
                or "Hacé ruido para atraer al monstruo a tu posición."
        )
        local count = 0
        for i, row in ipairs(rows) do
            local own = M.owned(p, row.item)
            row.frame.Visible = lobby or own
            if row.frame.Visible then
                count += 1
                local col = (count - 1) % 2
                row.frame.Position = UDim2.fromScale(0.035 + col * 0.475, 0.195 + math.floor((count - 1) / 2) * 0.258)
            end
            row.text.Text = own and (cd > 0 and cd .. " s" or T(lobby and "Probar" or "Hacer ruido"))
                or (armed == i and T("Confirmar") .. " ◆ " .. row.item.cost or "◆ " .. row.item.cost)
        end
    end
    for i, item in M.items do
        local box = round(
            frame(
                panel,
                0.035 + ((i - 1) % 2) * 0.475,
                0.195 + math.floor((i - 1) / 2) * 0.258,
                0.455,
                0.232,
                "332057"
            ),
            12
        )
        box.BackgroundColor3 = Color3.new(1, 1, 1)
        new("UIGradient", box, {
            Color = ColorSequence.new(
                Color3.fromHex(item.col):Lerp(Color3.fromHex("251839"), 0.45),
                Color3.fromHex("211738")
            ),
            Rotation = 75,
        })
        new("UIStroke", box, {
            Color = Color3.fromHex("b395e3"),
            Thickness = 1.8,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        })
        for j, h in { 4, 6, 9, 5, 7 } do
            round(frame(box, 0.02 + j * 0.023, 0.26 - h * 0.02, 0.016, h * 0.04, item.col), 4)
        end
        local l = label(box, item.name, 0.19, 0.075, 0.77, 0.36, white)
        l.TextXAlignment = Enum.TextXAlignment.Left
        local act, txt = button(box, "", 0.045, 0.54, 0.91, 0.37, ink, item.col)
        round(act, 7)
        act.BackgroundTransparency = 0.13
        act.Name = "Emote" .. i
        rows[i] = { frame = box, text = txt, item = item }
        act.Activated:Connect(function()
            if M.owned(p, item) then
                if workspace:GetServerTimeNow() < (p:GetAttribute("ProximoEmote") or 0) then
                    return
                end
                remote:FireServer("Usar", i)
                hide()
            elseif state:GetAttribute("Fase") == "Plaza" then
                if (p:GetAttribute("Monedas") or 0) < item.cost and item.flag then
                    local RobuxOffer = require(
                        RS:WaitForChild("Games"):WaitForChild("EscapaPuebloTest"):WaitForChild("RobuxOffer")
                    )
                    RobuxOffer.show(screen, p, state:WaitForChild("Tienda"), I, item.flag, item.name, item.cost, "♪")
                    return
                end
                if armed == i then
                    armed = nil
                    remote:FireServer("Comprar", i)
                else
                    armed = i
                end
                refresh()
            end
        end)
    end
    local voices, speech = {}, {}
    local landing = audio("rbxasset://sounds/action_jump_land.mp3", 0.4, false, 0.85)
    for i, item in M.items do
        if i == 4 then
            continue
        end
        voices[i] = audio(
            item.asset:find("rbxasset://", 1, true) and item.asset or RS:WaitForChild(item.asset).SoundId,
            0,
            false,
            item.rate
        )
        voices[i].Name = "Emote" .. i
        if item.speech then
            local v = new(
                "AudioTextToSpeech",
                game.SoundService,
                { Name = "Voz" .. i, VoiceId = "2", Text = item.speech, AutoLocalize = false }
            )
            new("Wire", v, { SourceInstance = v, TargetInstance = output })
            speech[i] = v
        end
    end
    remote.OnClientEvent:Connect(function(pl, id, pos)
        local ch = p.Character
        local r = ch and ch:FindFirstChild("HumanoidRootPart")
        if not r or not pl or not M.items[id] then
            return
        end
        local dist = (r.Position - pos).Magnitude
        if dist > 107 then
            return
        end
        if id == 4 then
            if not p:GetAttribute("Gano") then
                require(
                    game:GetService("ReplicatedStorage"):WaitForChild("Games"):WaitForChild("EscapaPuebloTest").Gesto
                ).emote(pl, 0.88 * (1 - dist / 107))
            end
            return
        end
        gesture(pl, id)
        local a = voices[id]
        local volume = (1 - dist / 107) * (id == 1 and 0.94 or 0.48)
        if speech[id] then
            local v = speech[id]
            v.Volume = volume * 1.57
            v.TimePosition = 0
            v:Play()
            volume *= 0.28
            local head = pl.Character and pl.Character:FindFirstChild("Head")
            if head then
                local bubble = new("BillboardGui", head, {
                    Size = UDim2.fromOffset(178, 40),
                    StudsOffsetWorldSpace = Vector3.new(0, 2.2, 0),
                    MaxDistance = 65,
                })
                local text = label(bubble, "6   7", 0, 0, 1, 1, M.items[id].col)
                new("UIStroke", text, { Color = Color3.fromHex(ink), Thickness = 2 })
                game.Debris:AddItem(bubble, 2.45)
                task.spawn(function()
                    for k = 1, 3 do
                        if not bubble.Parent then
                            break
                        end
                        text.Rotation = k % 2 == 0 and 7 or -7
                        task.wait(0.74)
                    end
                end)
            end
        elseif id == 6 then
            task.delay(1.39, function()
                landing.TimePosition = 0
                landing.Volume = volume
                landing:Play()
            end)
        end
        for _ = 1, id == 1 and 4 or 1 do
            if a.IsPlaying then
                a:Stop()
            end
            a.Volume = volume
            a.TimePosition = 0
            a:Play()
            if id == 1 then
                task.wait(0.34)
            end
        end
    end)
    task.spawn(function()
        while screen.Parent do
            refresh()
            task.wait(0.12)
        end
    end)
end
return M
