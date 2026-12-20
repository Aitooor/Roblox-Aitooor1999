local Players = game:GetService("Players")
local Run = game:GetService("RunService")
local Games = require(script.Parent.CeredyGames)
local Gesto = require(script.Parent.Gesto)
local V = Vector3.new
local O = V(0, 2, 950)
local theme = require(script.Parent.PuebloHud)
local ink, plum, cream, gold, red, mint = theme.Ink, "302145", theme.Cream, theme.Gold, theme.Danger, theme.Mint
return function(kit, screen)
    local me = Players.LocalPlayer
    local net = game.ReplicatedStorage:WaitForChild("Ceredy")
    local action = net.Action
    local frame, label, round = kit.frame, kit.label, kit.round
    local gui = kit.new(
        "ScreenGui",
        me.PlayerGui,
        { Name = "Teatro", DisplayOrder = 24, Enabled = false, ResetOnSpawn = false, IgnoreGuiInset = true }
    )
    local root = frame(gui, 0, 0, 1, 1, ink, 1)
    local panel = round(frame(root, 0.535, 0.175, 0.435, 0.72, ink, 0.055), 18)
    kit.new("UIStroke", panel, { Thickness = 2, Color = kit.rgb("935988") })
    local body = frame(panel, 0.05, 0.05, 0.9, 0.9, ink, 1)
    local top = round(frame(root, 0.2, 0.044, 0.6, 0.088, ink, 0.07), 14)
    local header = label(top, "", 0.03, 0.22, 0.62, 0.56, gold)
    local timer = label(top, "", 0.68, 0.21, 0.12, 0.58, mint)
    local exit = kit.button(top, theme.Exit, 0.82, 0.15, 0.15, 0.7, mint, ink)
    exit.Activated:Connect(function()
        action:FireServer("Leave")
    end)
    local tag = round(frame(root, 0.045, 0.83, 0.445, 0.085, ink, 0.06), 14)
    local caption = label(tag, "", 0.035, 0.16, 0.93, 0.68, cream)
    local bar = round(frame(panel, 0.04, 0.976, 0.92, 0.012, gold, 0), 3)
    local st, started, previous, base, focus, oldCam, oldScreen, clockStart
    local forestTint = kit.new(
        "ColorCorrectionEffect",
        game.Lighting,
        { Name = "DuskCeredy", Enabled = false, TintColor = kit.rgb("a9cced"), Brightness = -0.025, Contrast = 0.045 }
    )
    local free = false
    local toggle, toggleLabel = kit.button(root, "MOVERME", 0.045, 0.73, 0.24, 0.075, plum, cream)
    toggle.Activated:Connect(function()
        free = not free
        panel.Visible = not free
        toggleLabel.Text = free
                and (st.phase == "Lobby" and "VER REGLAS" or st.phase == "Forest" and "VER BOSQUE" or "VER DUELO")
            or "MOVERME"
    end)
    local letter = round(frame(root, 0.3, 0.655, 0.4, 0.15, "f3e2c6", 0.02), 9)
    label(letter, "CARTA DEL PUEBLO    •    PARA", 0.08, 0.1, 0.84, 0.23, "874b37")
    local recipient = label(letter, "", 0.05, 0.37, 0.9, 0.48, ink)
    local function txt(t, y, h, c)
        return label(body, t, 0.015, y, 0.97, h, c or cream)
    end
    local function btn(t, x, y, w, h, color, act, value, enabled)
        local b, l = kit.button(body, t, x, y, w, h, color, cream)
        if enabled then
            b.Activated:Connect(function()
                action:FireServer(act, value)
            end)
        else
            b.Active = false
            b.Selectable = false
        end
        return b, l
    end
    local function reset()
        if not gui.Enabled then
            return
        end
        gui.Enabled = false
        forestTint.Enabled = false
        screen.Enabled = oldScreen
        local cam = workspace.CurrentCamera
        if me.Character then
            cam.CameraSubject = me.Character:FindFirstChildOfClass("Humanoid")
        end
        cam.CameraType = oldCam.kind
        cam.FieldOfView = oldCam.fov
        cam.CFrame = oldCam.cf
        if focus then
            focus:Destroy()
            focus = nil
        end
        local room = workspace:FindFirstChild("ArenaCeredy")
        if base and room and room:FindFirstChild("Ceredy") then
            room.Ceredy:PivotTo(base)
        end
        base = nil
        previous = nil
    end
    local bars, feet = {}, {}
    local function play(mine)
        local g = Games.BY_ID[st.currentGame]
        local d, m = st.mine, st.meta
        txt(g.title, 0.015, 0.11, gold)
        txt(g.desc, 0.16, 0.15)
        local function option(t, i, n, act, arg, col)
            btn(t, 0, 0.36 + (i - 1) * 0.64 / n, 1, 0.54 / n, col or "693994", act, arg, mine)
        end
        if g.id == "rps" then
            for i, v in { "Piedra", "Papel", "Tijera" } do
                option(v .. (m.discard == i and "   •   Ceredy la descartó" or ""), i, 3, "Move", i)
            end
        elseif g.id == "ttt" then
            for i, v in d.board do
                btn(
                    v,
                    0.16 + (i - 1) % 3 * 0.23,
                    0.35 + math.floor((i - 1) / 3) * 0.22,
                    0.21,
                    0.2,
                    v == "X" and "167664" or v == "O" and "a92c57" or plum,
                    "Cell",
                    i,
                    mine and v == ""
                )
            end
        elseif g.id == "riddle" then
            txt(m.question, 0.315, 0.125, mint)
            for i, t in m.options do
                btn(
                    t,
                    (i - 1) % 2 * 0.515,
                    0.48 + math.floor((i - 1) / 2) * 0.255,
                    0.485,
                    0.22,
                    "653d89",
                    "Answer",
                    i,
                    mine
                )
            end
        elseif g.id == "dice" then
            txt("CEREDY   " .. d.ceredySum, 0.36, 0.09, red)
            txt(d.mine[1] .. "  +  " .. d.mine[2] .. "   =   " .. d.sum, 0.48, 0.145, mint)
            btn("PLANTARSE", 0, 0.7, 0.47, 0.22, "157265", "Roll", false, mine)
            btn("RELANZAR", 0.5, 0.7, 0.5, 0.22, "843860", "Roll", true, mine)
        elseif g.id == "blink" then
            txt((d.pulses or 0) .. "  /  3", 0.37, 0.16, gold)
            local green = m.pulseState == "GREEN"
            local ready = green and d.window ~= m.window
            btn(
                ready and "¡AHORA!" or green and "✓" or "QUIETO",
                0.05,
                0.59,
                0.9,
                0.29,
                green and "117f62" or "b42246",
                "Pulse",
                0,
                mine
            )
        elseif g.id == "race" then
            for i, n in { d.steps, m.ceredyProgress } do
                local y = 0.34 + (i - 1) * 0.175
                local title = txt((i == 1 and st.pickerName or "Ceredy") .. "   " .. math.floor(n) .. " / 18", y, 0.079)
                local rail = round(frame(body, 0, y + 0.096, 1, 0.043, plum, 0), 6)
                bars[i] = {
                    title = title,
                    fill = round(frame(rail, 0, 0, math.max(0.01, n / 18), 1, i == 1 and mint or red, 0), 6),
                }
            end
            for i, t in { "IZQUIERDA", "DERECHA" } do
                feet[i] =
                    btn(t, (i - 1) * 0.52, 0.72, 0.48, 0.24, i == 1 + d.steps % 2 and "147964" or plum, "Step", i, mine)
            end
        end
    end
    local function render(msg)
        st = msg
        if st.phase == "Idle" then
            reset()
            return
        end
        local cam = workspace.CurrentCamera
        if not gui.Enabled then
            oldScreen = screen.Enabled
            screen.Enabled = false
            oldCam = { cf = cam.CFrame, kind = cam.CameraType, fov = cam.FieldOfView }
            gui.Enabled = true
        end
        local changed = previous ~= st.phase
        if changed then
            previous = st.phase
            started = os.clock()
            clockStart = math.max(0.1, st.deadline - workspace:GetServerTimeNow())
            panel.Position = kit.u(0.56, 0.175)
            kit.tween(panel, 0.22, { Position = kit.u(0.535, 0.175) })
        end
        forestTint.Enabled = st.phase == "Forest" and (st.myAlive or not free)
        local mine = st.pickerUserId == me.UserId
        local who = st.pickerName or ""
        if changed then
            free = false
            toggleLabel.Text = "MOVERME"
        end
        toggle.Visible = st.phase == "Lobby"
            or (not mine and (st.phase == "Pick" or st.phase == "Play"))
            or (st.phase == "Forest" and not st.myAlive)
        if st.phase == "Lobby" then
            toggleLabel.Text = free and "VER REGLAS" or "MOVERME"
        end
        if st.phase == "Forest" then
            toggleLabel.Text = free and "VER BOSQUE" or "MOVERME"
        end
        letter.Visible = false
        tag.Position = kit.u(0.045, 0.83)
        header.Text = "CEREDY   /   "
            .. (
                st.phase == "Lobby" and "SALA"
                or "DUELO  "
                    .. math.min(7, st.round + ((st.phase == "Pick" or st.phase == "Draw") and 1 or 0))
                    .. "  DE  7"
            )
        caption.Text = mine and "ES TU TURNO" or "EN JUEGO   •   " .. who
        if not changed and st.phase == "Play" and st.currentGame == "race" and bars[1] then
            for i, n in { st.mine.steps, st.meta.ceredyProgress } do
                bars[i].title.Text = (i == 1 and who or "Ceredy") .. "   " .. math.floor(n) .. " / 18"
                bars[i].fill.Size = kit.u(math.max(0.01, n / 18), 1)
                feet[i].BackgroundColor3 = kit.rgb(i == 1 + st.mine.steps % 2 and "147964" or plum)
            end
            return
        end
        body:ClearAllChildren()
        panel.Visible = not free and st.phase ~= "Draw" and st.phase ~= "Forest"
        if st.phase == "Forest" then
            header.Text = "ESCONDITE   •   " .. st.aliveCount .. " EN PIE"
            tag.Position = kit.u(0.28, 0.15)
            caption.Text = not st.myAlive and "¡Te encontró! Mirá quién sobrevive"
                or st.forest == "seen" and "¡TE VIO!   Perdela entre los árboles"
                or st.forest == "hidden" and "OCULTO   •   Quedate quieto"
                or "Metete en un arbusto y frená"
        elseif st.phase == "ForestResult" then
            txt("Fin del escondite", 0.12, 0.13, gold)
            txt(st.myAlive and "¡Sobreviviste!" or "Ceredy te encontró", 0.35, 0.14, st.myAlive and mint or red)
            txt(st.myAlive and "+10 monedas   +15 XP" or "Podés mirar desde la tribuna", 0.58, 0.14)
            caption.Text = "SIGUEN EN PIE   •   " .. st.saved
        elseif st.phase == "Lobby" then
            caption.Text = "EN LA TRIBUNA   •   " .. st.lobbyCount .. " / 6"
            txt("La carta de Ceredy", 0.04, 0.145, gold)
            txt("Vos elegís el juego. Ella juega limpio.", 0.26, 0.09)
            txt("Cada juego se usa una sola vez. En el segundo turno todos juegan al escondite.", 0.395, 0.18)
            txt("Si pierde, se va del pueblo. Ganá más duelos o quedá último en pie.", 0.61, 0.17, mint)
            if st.owner == me.UserId then
                btn("EMPEZAR", 0, 0.825, 1, 0.16, "763eb3", "StartNow", nil, true)
            else
                txt("Esperando al grupo…", 0.84, 0.1, gold)
            end
        elseif st.phase == "Draw" then
            caption.Text = "¿A QUIÉN LE TOCA?"
        elseif st.phase == "Pick" then
            txt(mine and "Elegí tu juego" or who .. " elige", 0, 0.115, gold)
            txt("Cada elección quema una carta.", 0.14, 0.08)
            for i, g in Games.LIST do
                local used = st.usedGames[g.id]
                local b, l = btn(
                    used and "×   " .. g.short or g.short,
                    (i - 1) % 2 * 0.515,
                    0.265 + math.floor((i - 1) / 2) * 0.25,
                    0.48,
                    0.215,
                    used and "251e34" or "302145",
                    "PickGame",
                    g.id,
                    mine and not used
                )
                l.TextColor3 = kit.rgb(used and "90839b" or cream)
                kit.new("UIStroke", b, {
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    Thickness = 2,
                    Color = kit.rgb(used and "423653" or g.color),
                })
            end
        elseif st.phase == "Play" then
            play(mine)
        elseif st.phase == "Result" then
            local r = st.results[tostring(st.pickerUserId)]
            txt(who, 0.08, 0.115)
            txt(
                r.survived and "¡SOBREVIVIÓ!" or st.round == 1 and "PERDIÓ EL DUELO" or "ELIMINADO",
                0.25,
                0.14,
                r.survived and mint or red
            )
            txt(r.note, 0.48, 0.17)
            txt(
                r.survived and "+10 monedas   +15 XP"
                    or st.round == 1 and "¡Otra oportunidad en el bosque!"
                    or "Pasás a la tribuna",
                0.72,
                0.12,
                gold
            )
            caption.Text = "SIGUEN EN PIE   •   " .. st.aliveCount
        elseif st.phase == "Ranking" then
            local winners = st.finish.winnerIds
            txt(#winners > 0 and "¡Ceredy perdió!" or "Ganó Ceredy", 0, 0.117, gold)
            txt("PUESTO    /    DUELOS    /    PUNTOS", 0.149, 0.059)
            for i, r in st.ranking do
                local y = 0.235 + (i - 1) * 0.126
                local line = round(frame(body, 0, y, 1, 0.115, r.win and "165950" or plum, 0), 7)
                label(
                    line,
                    (r.win and "★ " or i .. ". ") .. r.name .. "   •   " .. r.roundsSurvived .. "   /   " .. r.score,
                    0.02,
                    0.07,
                    0.96,
                    0.43,
                    r.win and gold or cream
                )
                label(
                    line,
                    r.left and "Salió" or "+" .. r.coins .. " monedas    +" .. r.xp .. " XP",
                    0.02,
                    0.55,
                    0.96,
                    0.35,
                    mint
                )
            end
            caption.Text = #winners > 0 and "¡HUSS HUSS HUSS!" or "EL TELÓN SE CIERRA"
            if changed then
                for i, id in winners do
                    local p = Players:GetPlayerByUserId(id)
                    if p then
                        Gesto.emote(p, i == 1 and 0.8 or 0)
                    end
                end
            end
        end
    end
    net.Sync.OnClientEvent:Connect(render)
    Run:BindToRenderStep("CeredyStage", Enum.RenderPriority.Camera.Value + 5, function()
        if not gui.Enabled then
            return
        end
        local t = os.clock() - started
        local rem = math.max(0, st.deadline - workspace:GetServerTimeNow())
        timer.Text = math.ceil(rem) .. "s"
        bar.Size = kit.u(0.92 * math.clamp(rem / clockStart, 0, 1), 0.012)
        local camera = workspace.CurrentCamera
        if st.phase == "Forest" or free then
            local target = not free and st.watch and Players:GetPlayerByUserId(st.watch) or me
            local hum = target and target.Character and target.Character:FindFirstChildOfClass("Humanoid")
            if hum then
                camera.CameraSubject = hum
            end
            camera.CameraType = Enum.CameraType.Custom
            camera.FieldOfView = 70
            if st.phase == "Forest" and st.myAlive and rem > 32 then
                header.Text = "¡ESCONDETE!   " .. math.ceil(rem - 32) .. "s"
            end
            return
        end
        if me.Character and me.Character:FindFirstChildOfClass("Humanoid") then
            camera.CameraSubject = me.Character:FindFirstChildOfClass("Humanoid")
        end
        local room = workspace:FindFirstChild("ArenaCeredy")
        if not room or not room:FindFirstChild("Ceredy") then
            return
        end
        local cam = workspace.CurrentCamera
        cam.CameraType = Enum.CameraType.Scriptable
        cam.FieldOfView = 53
        local draw = st.phase == "Draw"
        local win = st.phase == "Ranking" and #st.finish.winnerIds > 0
        local pos, target = V(4, 10, 16), V(10, 11, -10)
        if draw then
            pos = V(0, 17, 38)
            target = V(0, 7, 4)
            letter.Visible = t > 1.65
            recipient.Text = st.pickerName
            caption.Text = t < 1.7 and "¿A QUIÉN LE TOCA?" or "CEREDY ELIGIÓ A   " .. st.pickerName
        elseif win then
            pos = V(1, 6, 17)
            target = V(5, 3.8, 4)
        elseif st.phase == "Lobby" then
            pos = V(4, 13, 37)
            target = V(15, 10, 4)
        elseif st.phase == "Result" then
            pos = V(2, 10, 10)
            target = V(8, 13, -11)
        end
        if draw and t > 1.45 then
            local x = (st.slot - 3.5) * 7
            local alpha = math.clamp((t - 1.45) * 2, 0, 1)
            pos = pos:Lerp(V(x, 10, 31), alpha)
            target = target:Lerp(V(x, 6, 20), alpha)
        elseif st.phase == "Pick" or (st.phase == "Play" and st.currentGame == "blink") then
            pos = V(1, 18, 4)
            target = V(6, 18, -13)
        elseif st.phase == "Play" then
            pos = V(5, 10, 22)
            target = V(14, 7, -10)
        end
        local goal = CFrame.lookAt(O + pos, O + target)
        cam.CFrame = goal
        if not draw then
            local ratio = cam.ViewportSize.X / math.max(1, cam.ViewportSize.Y)
            cam.CFrame = goal * CFrame.Angles(0, math.atan(0.34) - math.atan(0.235 * ratio), 0)
        end
        base = base or room.Ceredy:GetPivot()
        local angle = draw and (t < 1.7 and math.sin(t * 9) * 0.48 or math.atan((st.slot - 3.5) * 7 / 36)) or 0
        room.Ceredy:PivotTo(
            base
                * CFrame.new(
                    0,
                    win and -math.min(24, t * 13) or 0.24 * math.sin(os.clock() * 2),
                    st.phase == "Pick" and math.min(4, t * 4) or 0
                )
                * CFrame.Angles(0.04 * math.sin(os.clock()), angle, 0.025 * math.cos(os.clock()))
        )
        if draw and t > 1.65 and not focus then
            local p = Players:GetPlayerByUserId(st.pickerUserId)
            if p and p.Character then
                focus = kit.new(
                    "Highlight",
                    p.Character,
                    { FillColor = kit.rgb(gold), OutlineColor = kit.rgb(cream), FillTransparency = 0.34 }
                )
            end
        elseif not draw and focus then
            focus:Destroy()
            focus = nil
        end
    end)
end
