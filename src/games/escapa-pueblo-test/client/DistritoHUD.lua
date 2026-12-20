local input = game:GetService("UserInputService")
local I = require(
    game:GetService("ReplicatedStorage")
        :WaitForChild("Games")
        :WaitForChild("EscapaPuebloTest")
        :WaitForChild("Idiomas")
)
return function(gui, panel, net, theme, roleRow)
    local roleKeys = { { "🔧 ", "Ingeniería" }, { "🛡️ ", "Guardia" }, { "⚡ ", "Mensajero" } }
    local buttons = {}
    local roleButtons = {}
    local roleStrokes = {}
    local choice = 3
    local target = 1
    local handlers = {}
    input.InputBegan:Connect(function(key, used)
        if used or not gui.Enabled then
            return
        end
        if key.KeyCode == Enum.KeyCode.F or key.KeyCode == Enum.KeyCode.ButtonY then
            local b = buttons[1]
            if b and b.Visible and b.Active and handlers[1] then
                handlers[1]()
            end
        elseif key.KeyCode == Enum.KeyCode.G or key.KeyCode == Enum.KeyCode.ButtonB then
            local b = buttons[2]
            if b and b.Visible and b.Active and handlers[2] then
                handlers[2]()
            end
        end
    end)
    for i = 1, 5 do
        local b = panel(gui, "Distrito" .. i, (i - 2.5) * 84, 154, 81, 36, 12, true)
        b.TextWrapped = true
        b.Visible = false
        b.ZIndex = 7
        if i == 1 or i == 2 then
            local st = Instance.new("UIStroke")
            st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            st.Thickness = 1.6
            st.Color = Color3.fromHex("4be8ff")
            st.Parent = b
        end
        b.Activated:Connect(function()
            if handlers[i] then
                handlers[i]()
            end
        end)
        buttons[i] = b
    end
    local tone = Instance.new("Sound")
    tone.SoundId = "rbxasset://sounds/volume_slider.ogg"
    tone.Volume = 0.45
    tone.Parent = gui
    local last = ""
    local function button(i, title, callback)
        local b = buttons[i]
        b.Visible = true
        b.Text = title
        b.Active = callback ~= nil
        b.Selectable = b.Active
        b.BackgroundColor3 = Color3.fromHex(if callback then theme.Mint else theme.Ink)
        b.TextColor3 = Color3.fromHex(if callback then theme.Ink else theme.Cream)
        handlers[i] = callback
    end
    local function send(value)
        return function()
            net:FireServer("support", value)
        end
    end
    local function refreshRoles()
        for i, item in roleKeys do
            local selected = i == choice
            local label = (if selected then "✓ " else "") .. item[1] .. I.t(item[2])
            local rb = roleButtons[i]
            if rb then
                rb.Text = label
                rb.BackgroundColor3 = Color3.fromHex(if selected then "1d465e" else "23213e")
                rb.TextColor3 = Color3.fromHex(if selected then "ffffff" else "d6daff")
                local st = roleStrokes[i]
                if st then
                    st.Color = Color3.fromHex(if selected then "65ffda" else "4b4870")
                    st.Thickness = if selected then 2.4 else 1.2
                end
            end
        end
    end
    if roleRow then
        for i, item in roleKeys do
            local rb = Instance.new("TextButton")
            rb.Name = "Rol" .. i
            rb.Position = UDim2.fromScale((i - 1) * 0.338, 0)
            rb.Size = UDim2.fromScale(0.324, 1)
            rb.Font = Enum.Font.GothamBlack
            rb.TextSize = 13
            rb.TextWrapped = true
            rb.BorderSizePixel = 0
            rb.Text = item[1] .. I.t(item[2])
            rb.Parent = roleRow
            local corner = Instance.new("UICorner")
            corner.CornerRadius = UDim.new(0, 10)
            corner.Parent = rb
            local stroke = Instance.new("UIStroke")
            stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            stroke.Color = Color3.fromHex("4b4870")
            stroke.Thickness = 1.2
            stroke.Parent = rb
            roleButtons[i] = rb
            roleStrokes[i] = stroke
            rb.Activated:Connect(function()
                choice = i
                net:FireServer("role", i)
                refreshRoles()
            end)
        end
        refreshRoles()
        I.onChanged(refreshRoles)
    end
    local function queue()
        if roleRow then
            refreshRoles()
            return
        end
        for i, item in roleKeys do
            local name = item[1] .. I.t(item[2])
            button(i, (if i == choice then "✓ " else "") .. name, function()
                choice = i
                net:FireServer("role", i)
                queue()
            end)
            buttons[i].Size = UDim2.fromOffset(108, 36)
            buttons[i].Position = UDim2.new(0.5, (i - 2) * 114, 0, 198)
        end
        buttons[4].Visible = false
    end
    local function reset(cmd)
        for i, b in buttons do
            b.Visible = false
            b.Size = UDim2.fromOffset(88, 36)
            b.Position = UDim2.new(0.5, (i - 2.5) * 92, 0, 154)
        end
        table.clear(handlers)
        if cmd == "exit" then
            choice = 3
            target = 1
            last = ""
        end
    end
    local function update(s, _role, hint, warning, root, seconds, header)
        local alert = s.low or ""
        if s.crossed then
            local t = s.targets
            if target > #t then
                target = 1
            end
            local who = t[target]
            header.Text = "A SALVO   •   " .. seconds .. " s"
            hint.Text = if who then "Rescate • " .. who.name else "Faltan • " .. s.runners
            if s.charges.focus then
                button(1, "🔦 Luz Izq", send("left"))
                button(2, "🔦 Luz Der", send("right"))
            end
            if s.charges.siren then
                button(3, "📣 Sirena", send("siren"))
            end
            if s.charges.rescue and who and seconds > 2 then
                button(4, "🆘 Salvar\n" .. who.name, send(who.id))
                if #t > 1 then
                    buttons[5].Position = UDim2.new(0.5, 126, 0, 194)
                    button(5, "Otro ↻", function()
                        target = target % #t + 1
                    end)
                end
            end
        elseif s.trapped then
            hint.Text = if s.charges.rescue
                then "ATRAPADO • Espera el rescate"
                else "Rescate agotado • Fin de la huida"
        else
            if s.final then
                header.Text = "¡ÚLTIMA SALIDA!   " .. seconds .. " s"
            end
            if s.hasFlashlight then
                local pct = s.battery or 0
                local onTag = if s.flashlightOn then "ON" else "OFF"
                local xOff = if s.hasPistol then -80 else 0
                buttons[1].AnchorPoint = Vector2.new(0.5, 1)
                buttons[1].Size = UDim2.fromOffset(148, 38)
                buttons[1].Position = UDim2.new(0.5, xOff, 1, -104)
                button(1, string.format("[F] 🔦 %s %d%%", onTag, pct), send("flashlight"))
                buttons[1].BackgroundColor3 = Color3.fromHex(if s.flashlightOn then "ffe169" elseif pct > 0 then theme.Mint else "242138")
                buttons[1].TextColor3 = Color3.fromHex(if pct > 0 then theme.Ink else "b7b3d1")
            end
            if s.hasPistol then
                buttons[2].AnchorPoint = Vector2.new(0.5, 1)
                buttons[2].Size = UDim2.fromOffset(140, 38)
                buttons[2].Position = UDim2.new(0.5, 80, 1, -104)
                local pCd = s.pistolCd or 0
                if pCd <= 0 then
                    button(2, "[G] 🔫 " .. I.t("Pistola"), send("pistol"))
                else
                    button(2, "⏳ " .. tostring(pCd) .. "s", nil)
                end
            end
            if s.mark and root then
                hint.Text = "🧭 LUZ: "
                    .. s.label
                    .. "  "
                    .. math.floor((s.mark - root.Position).Magnitude)
                    .. " m"
            end
            if s.warning then
                alert = "⚠ ¡VIENE EL VIGÍA!"
            elseif s.burst then
                alert = "⚠ ¡VIENE RÁPIDO!"
            end
        end
        if alert ~= "" then
            warning.Visible = true
            warning.Text = alert
            if alert ~= last then
                tone.PlaybackSpeed = if s.burst then 0.6 else 1.8
                tone:Play()
            end
        end
        last = alert
    end
    return { reset = reset, update = update }
end
