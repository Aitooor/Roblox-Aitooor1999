-- Señales de objetivo del pueblo y elección de dificultad del grupo en el porche.
return function(ui, hud, p, state, I, world)
    local frame, round, new, label, button = ui.frame, ui.round, ui.new, ui.label, ui.button
    local T = I.t
    local theme = require(script.Parent.PuebloHud)
    local levels, colors = theme.Levels, theme.LevelColors
    local box = round(frame(hud, 0.23, 0.574, 0.54, 0.17, "16142c", 0.04), 14)
    box.Name = "Dificultad"
    box.Visible = false
    new("UIStroke", box, { Color = Color3.fromHex("7167ac"), Thickness = 2 })
    local title = label(box, "", 0.035, 0.09, 0.93, 0.23, "fff5dc")
    local votes = {}
    for i, color in colors do
        local b, tx = button(box, "", 0.027 + (i - 1) * 0.32, 0.424, 0.304, 0.443, color, theme.Ink)
        b.Name = "Nivel" .. i
        local stroke = theme.voteOutline(b)
        votes[i] = { tx = tx, stroke = stroke }
        b.Activated:Connect(function()
            state.Votar:FireServer(i)
        end)
    end
    local styles = {
        Fusible = { "FUSIBLE", "ffbd56" },
        Generador = { "ENTREGÁ ACÁ", "62fff8" },
        Palanca = {
            "PALANCA",
            "ff8384",
        },
    }
    local markers = {}
    local function attach(m)
        local node = m:FindFirstChild("Luz")
        local style = styles[m.Name]
        if not node or not style or markers[m] then
            return
        end
        local tag = new("BillboardGui", p.PlayerGui, {
            Name = "Objetivo" .. m.Name,
            AlwaysOnTop = true,
            LightInfluence = 0,
            Adornee = node,
            Size = UDim2.fromOffset(118, 44),
            StudsOffsetWorldSpace = Vector3.new(0, 6, 0),
            Enabled = false,
        })
        local card = round(frame(tag, 0.04, 0.04, 0.92, 0.55, "121126", 0.08), 7)
        new("UIStroke", card, { Thickness = 1.5, Color = Color3.fromHex(style[2]) })
        local tx = label(card, "", 0.045, 0.1, 0.91, 0.8, style[2])
        label(tag, "▼", 0.37, 0.56, 0.26, 0.43, style[2])
        markers[m] = { tag = tag, tx = tx }
    end
    local arrow = round(frame(hud, 0.34, 0.283, 0.32, 0.053, "112436", 0.09), 8)
    arrow.Visible = false
    local direction = label(arrow, "", 0.02, 0.13, 0.96, 0.74, "72fff3")
    local function refresh()
        local stage = state:GetAttribute("Fase")
        local active = p:GetAttribute("Activo")
            and not p:GetAttribute("EnEspera")
            and not p:GetAttribute("Fuera")
            and not p:GetAttribute("Gano")
        box.Visible = active and stage == "Grupo" and p:GetAttribute("EnPuerta") == true or false
        if box.Visible then
            title.Text = T("Votá la dificultad • Alejate para salir")
            for i, record in votes do
                local own = p:GetAttribute("Voto") == i
                record.stroke.Enabled = own
                record.tx.Text = (own and "✓ " or "")
                    .. T(levels[i])
                    .. "  ·  "
                    .. (state:GetAttribute("Votos" .. i) or 0)
            end
        end
        local night = active and stage == "Noche"
        local want = nil
        if night then
            if (state:GetAttribute("Faros") or 0) < (state:GetAttribute("Total") or 1) then
                want = p:GetAttribute("Fusible") and "Generador" or "Fusible"
            elseif (state:GetAttribute("Carga") or 0) < 100 then
                want = "Palanca"
            end
            for _, m in world:GetChildren() do
                if styles[m.Name] then
                    attach(m)
                end
            end
        end
        arrow.Visible = false
        for m, data in markers do
            if not night or m.Parent ~= world then
                data.tag:Destroy()
                markers[m] = nil
                continue
            end
            data.tag.Enabled = m.Name == want
            data.tx.Text = T(styles[m.Name][1])
            if data.tag.Enabled and want == "Generador" then
                local cam = workspace.CurrentCamera
                local pos = data.tag.Adornee.Position
                local _, inside = cam:WorldToViewportPoint(pos)
                if not inside then
                    arrow.Visible = true
                    direction.Text = cam.CFrame:PointToObjectSpace(pos).X < 0 and "◀  " .. T("GENERADOR")
                        or T("GENERADOR") .. "  ▶"
                end
            end
        end
    end
    task.spawn(function()
        while hud.Parent do
            refresh()
            task.wait(0.12)
        end
    end)
end
