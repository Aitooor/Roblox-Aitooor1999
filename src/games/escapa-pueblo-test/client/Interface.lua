-- Migrated verbatim from StarterPlayerScripts.Interfaz into GameFramework.
local Interface = {}

function Interface.start(apis)
    local fwLocale = apis and apis.Locale or nil

    local p = game.Players.LocalPlayer
    local RS = game.ReplicatedStorage
    local Run = game:GetService("RunService")
    local Tween = game:GetService("TweenService")
    local L = game.Lighting
    local cam = workspace.CurrentCamera
    local state = RS:WaitForChild("Partida")
    require(RS.Games.EscapaPuebloTest.PlazaMotion)(state)
    local I = require(
        game:GetService("ReplicatedStorage")
            :WaitForChild("Games")
            :WaitForChild("EscapaPuebloTest")
            :WaitForChild("Idiomas")
    )
    if fwLocale then
        I.attach(fwLocale)
    end
    local T = I.t
    local world = workspace:WaitForChild("Ronda")
    local V, C, R = Vector3.new, CFrame.new, CFrame.Angles
    local hudKit = apis and apis.CustomHudKit
    local rgb = hudKit and hudKit.rgb or Color3.fromHex
    local u = hudKit and hudKit.u or UDim2.fromScale
    local theme = require(RS.Games.EscapaPuebloTest.PuebloHud)
    local ink, white, gold, mint, red = theme.Ink, theme.Cream, theme.Gold, theme.Mint, theme.Danger
    local new = hudKit.new
    local round = hudKit.round
    local frame = hudKit.frame
    local function label(parent, txt, x, y, w, h, color, font)
        return hudKit.label(parent, txt, x, y, w, h, color, font, I.bind)
    end
    local function button(parent, txt, x, y, w, h, color, fg)
        return hudKit.button(parent, txt, x, y, w, h, color, fg, I.bind)
    end
    local function left(t)
        t.TextXAlignment = Enum.TextXAlignment.Left
        return t
    end
    local tween = hudKit.tween
    -- Los íconos del HUD se dibujan con formas nativas.
    local styles = {
        Pista = { "ffe874", "ff9f17", "9d430b", "4a260d" },
        Tienda = { "63ffec", "0acaba", "035a75", "063249" },
        Premios = { "da83ff", "9b37ed", "521980", "ffffff" },
    }
    local function shortcut(parent, txt, name, y)
        local c = styles[name]
        local b = new("TextButton", parent, {
            Name = name,
            Text = "",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = u(0.904, y + 0.038),
            Size = u(0.152, 0.077),
            AutoButtonColor = false,
            BackgroundColor3 = rgb(c[3]),
            BorderSizePixel = 0,
        })
        local function soft(v, n)
            new("UICorner", v, { CornerRadius = UDim.new(n, 0) })
            return v
        end
        soft(b, 0.28)
        local scale = new("UIScale", b, { Scale = 1 })
        local face = soft(frame(b, 0, -0.068, 1, 0.985, "ffffff"), 0.28)
        new("UIGradient", face, { Color = ColorSequence.new(rgb(c[1]), rgb(c[2])), Rotation = 85 })
        new("UIStroke", face, { Thickness = 2, Color = rgb(c[3]) })
        soft(frame(face, 0.082, 0.045, 0.835, 0.055, "ffffff", 0.45), 0.5)
        local icon = frame(face, 0.156, 0.51, 0.27, 0.78, ink, 1)
        icon.AnchorPoint = Vector2.new(0.5, 0.5)
        new("UIAspectRatioConstraint", icon, { AspectRatio = 1 })
        local function shape(x, top, w, h, color, r, angle)
            local f = frame(icon, x, top, w, h, color)
            f.AnchorPoint = Vector2.new(0.5, 0.5)
            f.Rotation = angle or 0
            return soft(f, r or 0.15)
        end
        local dark = c[3]
        if name == "Pista" then
            shape(0.68, 0.7, 0.22, 0.61, dark, 0.5, -45)
            shape(0.39, 0.39, 0.72, 0.72, dark, 0.5)
            shape(0.39, 0.39, 0.52, 0.52, "fffcea", 0.5)
            shape(0.39, 0.39, 0.38, 0.38, "70e3ff", 0.5)
            shape(0.32, 0.33, 0.12, 0.2, "ffffff", 0.5, 35)
        elseif name == "Tienda" then
            shape(0.5, 0.33, 0.52, 0.61, dark, 0.5)
            shape(0.5, 0.33, 0.29, 0.39, c[1], 0.5)
            shape(0.5, 0.61, 0.86, 0.69, dark, 0.22)
            shape(0.5, 0.61, 0.73, 0.54, "fff9e7", 0.18)
            shape(0.5, 0.65, 0.26, 0.26, "ffac1d", 0.18, 45)
        else
            for _, i in { -1, 1 } do
                shape(0.5 + i * 0.14, 0.215, 0.32, 0.36, dark, 0.48, 35 * i)
                shape(0.5 + i * 0.14, 0.215, 0.2, 0.23, "ffca30", 0.5, 35 * i)
            end
            shape(0.5, 0.65, 0.86, 0.64, dark, 0.14)
            shape(0.5, 0.66, 0.73, 0.48, "ff527a", 0.1)
            shape(0.5, 0.43, 0.98, 0.3, dark, 0.2)
            shape(0.5, 0.42, 0.86, 0.17, "fff6d0", 0.12)
            shape(0.5, 0.61, 0.18, 0.59, "ffce30", 0.05)
        end
        local t = label(face, txt, 0.305, 0.19, 0.655, 0.65, c[4])
        if name == "Premios" then
            t.TextStrokeColor3 = rgb(dark)
            t.TextStrokeTransparency = 0.3
        end
        local over = false
        b.MouseEnter:Connect(function()
            over = true
            tween(scale, 0.13, { Scale = 1.045 })
        end)
        b.MouseLeave:Connect(function()
            over = false
            tween(scale, 0.13, { Scale = 1 })
        end)
        b.MouseButton1Down:Connect(function()
            tween(scale, 0.07, { Scale = 0.95 })
        end)
        b.MouseButton1Up:Connect(function()
            tween(scale, 0.12, { Scale = over and 1.045 or 1 })
        end)
        return b, t
    end
    local screen = new("ScreenGui", p.PlayerGui, {
        Name = "EnEstePueblo",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        DisplayOrder = 6,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    local menu = frame(screen, 0, 0, 1, 1, ink, 1)
    menu.Name = "Inicio"
    local play, playText, rules, selectRuleTab, layoutRules
    do
        local shadow = frame(menu, 0, 0, 1, 1, "09081d")
        local shade = new("UIGradient", shadow, {})
        local function gradient(edge)
            shade.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.025),
                NumberSequenceKeypoint.new(edge * 0.57, 0.095),
                NumberSequenceKeypoint.new(edge, 1),
                NumberSequenceKeypoint.new(1, 1),
            })
        end
        local group = frame(menu, 0.065, 0.17, 0.445, 0.71, ink, 1)
        group.Name = "Portada"
        local DOORS = {
            {
                pill = "01    /    LA PUERTA ROJA",
                accent = red,
                glow = "ff727b",
                line1 = "Encontrá las tres llaves",
                line2 = "antes de que él te encuentre",
                line3 = "A VOS.",
                showEyes = true,
            },
            {
                pill = "02    /    JUEGOS DE CEREDY",
                accent = "8c4dff",
                glow = "d1b0ff",
                line1 = "Superá sus desafíos",
                line2 = "antes de que se apague",
                line3 = "LA ARENA.",
                showEyes = false,
            },
            {
                pill = "03    /    CIUDAD • APAGÓN",
                accent = "1ea8e8",
                glow = "72fff0",
                line1 = "Encendé las cuatro luces",
                line2 = "antes de que te atrape",
                line3 = "EL VIGÍA.",
                showEyes = false,
            },
        }
        local chapter = round(frame(group, 0, 0, 0.72, 0.077, red), 6)
        chapter.Name = "Capitulo"
        local chapterText = label(chapter, DOORS[1].pill, 0.04, 0.17, 0.92, 0.66)
        local chapterBtn = new("TextButton", chapter, {
            Name = "CambiarPuerta",
            Text = "",
            Size = u(1, 1),
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            ZIndex = 4,
        })
        left(label(group, "EN ESTE", 0, 0.11, 0.95, 0.165, white))
        local title = left(label(group, "PUEBLO", -0.006, 0.242, 0.98, 0.221, gold))
        title.Rotation = -3
        new("UIStroke", title, { Color = rgb("582333"), Thickness = 2 })
        local copy = frame(group, 0, 0.473, 1, 0.241, ink, 1)
        local copyBar = round(frame(copy, 0, 0.085, 0.009, 0.83, "ff4558"), 4)
        local copyLine1 = left(label(copy, DOORS[1].line1, 0.038, 0.01, 0.95, 0.286, white, Enum.Font.GothamBold))
        local copyLine2 = left(label(copy, DOORS[1].line2, 0.038, 0.305, 0.95, 0.283, white, Enum.Font.GothamMedium))
        local second = left(label(copy, DOORS[1].line3, 0.036, 0.592, 0.62, 0.415, "ff727b"))
        new("UIStroke", second, { Color = rgb("300f25"), Thickness = 1.4 })
        -- Botones de tela con el brillo de los ojos del Cosechador.
        local eyes = frame(copy, 0.42, 0.642, 0.158, 0.34, ink, 1)
        local function followText()
            eyes.Position = UDim2.new(0.036, math.floor(second.TextBounds.X + copy.AbsoluteSize.X * 0.033), 0.642, 0)
        end
        second:GetPropertyChangedSignal("TextBounds"):Connect(followText)
        copy:GetPropertyChangedSignal("AbsoluteSize"):Connect(followText)
        followText()
        eyes.Rotation = -8
        new("UIAspectRatioConstraint", eyes, { AspectRatio = 2.23 })
        for i = 0, 1 do
            local eye = round(frame(eyes, 0.01 + 0.55 * i, 0.055, 0.398, 0.89, "0b0916"), 100)
            new("UIStroke", eye, { Color = rgb("814339"), Thickness = 1.4 })
            for _, angle in { -42, 42 } do
                local seam = round(frame(eye, 0.433, 0.132, 0.134, 0.736, "9f3c32"), 4)
                seam.Rotation = angle
            end
            round(frame(eye, 0.295, 0.295, 0.41, 0.41, "ff3820"), 40)
            local core = round(frame(eye, 0.38, 0.38, 0.24, 0.24, "ffef96"), 40)
            local glow = new("UIStroke", core, { Color = rgb("ff8f22"), Thickness = 3, Transparency = 0.15 })
            Tween:Create(
                glow,
                TweenInfo.new(1.55, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
                { Transparency = 0.88 }
            ):Play()
        end
        local doorIndex = 1
        local function showDoor(idx)
            doorIndex = ((idx - 1) % #DOORS) + 1
            local d = DOORS[doorIndex]
            Tween:Create(chapter, TweenInfo.new(0.28), { BackgroundColor3 = rgb(d.accent) }):Play()
            Tween:Create(copyBar, TweenInfo.new(0.28), { BackgroundColor3 = rgb(d.accent) }):Play()
            second.TextColor3 = rgb(d.glow)
            I.bind(chapterText, d.pill)
            I.bind(copyLine1, d.line1)
            I.bind(copyLine2, d.line2)
            I.bind(second, d.line3)
            eyes.Visible = d.showEyes
        end
        chapterBtn.Activated:Connect(function()
            showDoor(doorIndex + 1)
        end)
        task.spawn(function()
            while menu.Parent do
                task.wait(4.5)
                if menu.Visible and group.Visible then
                    showDoor(doorIndex + 1)
                end
            end
        end)
        play, playText = button(group, "JUGAR    ›", 0, 0.762, 0.536, 0.143, gold, ink)
        play.Name = "Jugar"
        local help, helpText = button(group, "CÓMO JUGAR", 0.569, 0.762, 0.431, 0.143, "24223e", white)
        help.Name = "ComoJugar"
        helpText.Size = u(0.88, 0.52)
        helpText.Position = u(0.06, 0.24)
        new("UIStroke", help, { Color = rgb("958aa8"), Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
        rules = round(frame(screen, 0.045, 0.12, 0.555, 0.81, "100f23", 0.035), 16)
        rules.Name = "Reglas"
        rules.Visible = false
        rules.ZIndex = 12
        new("UIStroke", rules, { Color = rgb("514960"), Thickness = 1.4 })
        left(label(rules, "REGLAS DEL PUEBLO", 0.053, 0.032, 0.89, 0.072, gold))
        local RULE_TABS = {
            {
                label = "GENERAL",
                accent = gold,
                steps = {
                    {
                        gold,
                        "Elegí una puerta en la plaza",
                        "Cada puerta tiene su propio modo, reglas y monstruo. ¡Nuevas puertas llegarán pronto!",
                    },
                    {
                        "ff6775",
                        "Jugá solo o en grupo",
                        "Acercate a cualquier puerta activa, votá la dificultad y esperá la cuenta regresiva.",
                    },
                    {
                        "62f2ff",
                        "Sobreviví y escapá del pueblo",
                        "Al superar una puerta, completá el escape nocturno por el portón norte.",
                    },
                    {
                        mint,
                        "Ganá monedas y premios",
                        "Desbloqueá disfraces, emotes y giros gratis en la tienda de la plaza.",
                    },
                },
            },
            {
                label = "01 ROJA",
                accent = "ff6775",
                steps = {
                    {
                        "ff6775",
                        "Seguí las flechas rojas",
                        "Quedate junto a la puerta roja. Votá la dificultad y esperá a tu grupo.",
                    },
                    {
                        gold,
                        "Encontrá las 3 llaves",
                        "Revisá cajones y armarios. Con las 3, salí por la puerta turquesa.",
                    },
                    {
                        "d1b0ff",
                        "¿Oís pasos? Escondete",
                        "Metete en un armario o debajo de una cama hasta que pase el monstruo.",
                    },
                    {
                        mint,
                        "Escapá por el portón norte",
                        "Quedate junto a la palanca roja hasta oír la alarma. Cuando abra el portón, ¡cruzá!",
                    },
                },
            },
            {
                label = "02 CEREDY",
                accent = "b485ff",
                steps = {
                    {
                        "b485ff",
                        "Entrá por la puerta violeta",
                        "Acercate a la Casa 2 para entrar en la arena de los Juegos de Ceredy.",
                    },
                    {
                        gold,
                        "Superá cada prueba",
                        "Completá los minijuegos antes de que termine el tiempo de cada ronda.",
                    },
                    {
                        "ff6775",
                        "Esquivá a Ceredy",
                        "Mantenete en movimiento y usá el entorno para no quedar eliminado.",
                    },
                    {
                        mint,
                        "Reclamá tus recompensas",
                        "Ganar suma monedas y progreso para tus disfraces y premios de la plaza.",
                    },
                },
            },
            {
                label = "03 CIUDAD",
                accent = "62f2ff",
                steps = {
                    {
                        "62f2ff",
                        "Elegí tu rol y dificultad",
                        "Entrá por la puerta azul (Casa 7) como Ingeniería, Guardia o Mensajero.",
                    },
                    {
                        gold,
                        "Encendé 4 luces y pisá 3 sellos",
                        "Repará los 4 generadores de los barrios y luego pisá los 3 discos rosas del centro.",
                    },
                    {
                        "d1b0ff",
                        "Usá Turbo [Q] y tu poder [F]",
                        "Escapá de El Vigía usando refugios y agarrá 7 panes para activar SIX SEVEN.",
                    },
                    {
                        mint,
                        "Cruzá el portón y escapá de noche",
                        "Al cruzar el portón azul, El Vigía te perseguirá en el escape final del pueblo.",
                    },
                },
            },
        }
        local function symbol(row, k, col)
            local box = frame(row, 0, 0.155, 0.102, 0.69, ink, 1)
            new("UIAspectRatioConstraint", box, { AspectRatio = 1 })
            local function bar(x, y, w, h, color, angle)
                local b = round(frame(box, x, y, w, h, color or col), 2)
                b.Rotation = angle or 0
                return b
            end
            if k == 1 then
                bar(0.17, 0.02, 0.66, 0.96)
                bar(0.25, 0.11, 0.5, 0.87, "871834")
                bar(0.33, 0.19, 0.34, 0.32, "b22641")
                bar(0.57, 0.58, 0.122, 0.122, gold)
            elseif k == 2 then
                box.Rotation = -38
                round(bar(0.01, 0.215, 0.53, 0.53), 50)
                round(bar(0.135, 0.34, 0.28, 0.28, ink), 50)
                bar(0.49, 0.4, 0.49, 0.15)
                bar(0.824, 0.51, 0.145, 0.212)
                bar(0.61, 0.51, 0.123, 0.157)
            elseif k == 3 then
                bar(0.099, 0.05, 0.802, 0.9)
                bar(0.16, 0.122, 0.313, 0.76, "554068")
                bar(0.527, 0.122, 0.313, 0.76, "554068")
                bar(0.345, 0.448, 0.072, 0.17)
                bar(0.58, 0.448, 0.072, 0.17)
            else
                bar(0.09, 0.045, 0.58, 0.91)
                bar(0.18, 0.14, 0.49, 0.73, "17535a")
                bar(0.32, 0.42, 0.62, 0.14, white)
                bar(0.67, 0.31, 0.34, 0.135, white, 45)
                bar(0.67, 0.54, 0.34, 0.135, white, -45)
            end
        end
        local tabButtons, ruleRows = {}, {}
        local tabBar = frame(rules, 0.05, 0.115, 0.90, 0.068, ink, 1)
        tabBar.Name = "PestanasReglas"
        for k = 1, 4 do
            local row = frame(rules, 0.05, 0.205 + (k - 1) * 0.16, 0.90, 0.148, ink, 1)
            row.Name = "Paso" .. k
            symbol(row, k, RULE_TABS[1].steps[k][1])
            local heading = left(label(row, RULE_TABS[1].steps[k][2], 0.135, 0.04, 0.865, 0.36, RULE_TABS[1].steps[k][1]))
            local body = left(
                label(row, RULE_TABS[1].steps[k][3], 0.135, 0.43, 0.865, 0.52, "f3eefb", Enum.Font.GothamMedium)
            )
            body.TextWrapped = true
            frame(row, 0, -0.045, 1, 0.011, "49425d", 0.2)
            ruleRows[k] = { heading = heading, body = body }
        end
        selectRuleTab = function(idx)
            local tab = RULE_TABS[idx] or RULE_TABS[1]
            for i, btn in tabButtons do
                local active = i == idx
                btn.BackgroundColor3 = rgb(active and RULE_TABS[i].accent or "1d1b34")
                btn.TextLabel.TextColor3 = rgb(active and ink or white)
            end
            for k, step in tab.steps do
                ruleRows[k].heading.TextColor3 = rgb(step[1])
                I.bind(ruleRows[k].heading, step[2])
                I.bind(ruleRows[k].body, step[3])
            end
        end
        local tabW = 0.238
        local tabGap = (1 - tabW * #RULE_TABS) / (#RULE_TABS - 1)
        for i, tab in RULE_TABS do
            local b = button(tabBar, tab.label, (i - 1) * (tabW + tabGap), 0, tabW, 1, "1d1b34", white)
            b.Name = "TabReglas" .. i
            b.TextLabel.Size = u(0.92, 0.68)
            b.TextLabel.Position = u(0.04, 0.16)
            tabButtons[i] = b
            b.Activated:Connect(function()
                selectRuleTab(i)
            end)
        end
        selectRuleTab(1)
        local back = button(rules, "VOLVER", 0.05, 0.866, 0.9, 0.101, gold, ink)
        back.Name = "VolverReglas"
        help.Activated:Connect(function()
            selectRuleTab(1)
            if layoutRules then
                layoutRules()
            end
            rules.Visible = true
            group.Visible = false
        end)
        back.Activated:Connect(function()
            rules.Visible = false
            if menu.Visible then
                group.Visible = true
            end
        end)
        layoutRules = function()
            local size = menu.AbsoluteSize
            local ratio = size.X / math.max(size.Y, 1)
            if ratio < 1.12 then
                rules.Position = u(0.04, 0.153)
                rules.Size = u(0.92, 0.794)
            else
                local wide = ratio > 1.75
                local w = wide and 0.6 or 0.555
                rules.Size = u(w, 0.822)
                rules.Position = menu.Visible and u(0.045, 0.115) or u((1 - w) * 0.5, 0.095)
            end
        end
        local function resize()
            local size = menu.AbsoluteSize
            local ratio = size.X / math.max(size.Y, 1)
            if ratio < 1.12 then
                group.Position = u(0.065, 0.287)
                group.Size = u(0.87, 0.647)
                gradient(0.99)
            else
                group.Position = u(0.065, 0.17)
                group.Size = u(0.445, 0.71)
                gradient(0.71)
            end
            layoutRules()
        end
        menu:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
        resize()
    end
    local hud = frame(screen, 0, 0, 1, 1, ink, 1)
    hud.Visible = false
    local top = round(frame(hud, 0.246, 0.079, 0.508, 0.111, ink, 0.07), 13)
    local status = label(top, "PLAZA", 0.04, 0.11, 0.92, 0.28, gold)
    local taskLabel = label(top, "Elegí una puerta para jugar", 0.028, 0.465, 0.944, 0.401, white, Enum.Font.GothamBold)
    local hint, hintText = shortcut(hud, "PISTA", "Pista", 0.435)
    local helpHud = button(hud, "?  AYUDA", 0.018, 0.318, 0.132, 0.062, "24223e", white)
    helpHud.Name = "AyudaPlaza"
    new("UIStroke", helpHud, { Color = rgb("958aa8"), Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
    helpHud.Activated:Connect(function()
        local tabIdx = 1
        local rr = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
        local houses = workspace:FindFirstChild("Pueblo") and workspace.Pueblo:FindFirstChild("Casas")
        if rr and houses then
            local map = { { "Casa 3", 2 }, { "Casa 2", 3 }, { "Casa 7", 4 } }
            local best = 26
            for _, item in map do
                local house = houses:FindFirstChild(item[1])
                local entry = house and house:FindFirstChild("Entrada")
                if entry then
                    local dist = (rr.Position - entry.Position).Magnitude
                    if dist < best then
                        best = dist
                        tabIdx = item[2]
                    end
                end
            end
        end
        if selectRuleTab then
            selectRuleTab(tabIdx)
        end
        if layoutRules then
            layoutRules()
        end
        rules.Visible = not rules.Visible
    end)
    local mute, muteText = button(screen, "MÚSICA  ♪", 0.834, 0.329, 0.147, 0.074, ink, white)
    local toast = round(frame(hud, 0.186, 0.766, 0.628, 0.088, ink, 0.06))
    toast.Visible = false
    local notice = label(toast, "", 0.038, 0.18, 0.924, 0.64, white, Enum.Font.GothamBold)
    notice.TextWrapped = true
    local alert = round(frame(hud, 0.327, 0.205, 0.346, 0.055, "c32741", 0.04))
    local alertText = label(alert, "", 0.02, 0.13, 0.96, 0.74)
    local victory = frame(screen, 0, 0, 1, 1, ink, 1)
    victory.Name = "Victoria"
    victory.Visible = false
    victory.ZIndex = 15
    local marker = new("Part", workspace, {
        Name = "Pista",
        Anchored = true,
        CanCollide = false,
        CanTouch = false,
        CanQuery = false,
        Transparency = 1,
        Size = V(0.1, 0.1, 0.1),
    })
    local tag = new("BillboardGui", marker, { Size = UDim2.fromOffset(98, 52), AlwaysOnTop = true, Enabled = false })
    local tip = label(tag, "▼", 0, 0, 1, 1, mint)
    new("UIStroke", tip, { Thickness = 2, Color = rgb(ink) })
    local guideUntil = 0
    hint.Activated:Connect(function()
        if p:GetAttribute("Pase") then
            guideUntil = os.clock() + 8
        end
    end)
    local langBtn, langText = button(screen, "", 0.834, 0.223, 0.147, 0.074, "302e49", white)
    langBtn.Name = "Idioma"
    local function menuControls()
        local size = menu.AbsoluteSize
        if menu.Visible and size.X < 1.12 * size.Y then
            langBtn.Position = u(0.44, 0.075)
            langBtn.Size = u(0.18, 0.053)
            mute.Position = u(0.637, 0.075)
            mute.Size = u(0.318, 0.053)
        else
            langBtn.Position = u(0.834, 0.223)
            langBtn.Size = u(0.147, 0.074)
            mute.Position = u(0.834, 0.329)
            mute.Size = u(0.147, 0.074)
        end
    end
    menu:GetPropertyChangedSignal("AbsoluteSize"):Connect(menuControls)
    menu:GetPropertyChangedSignal("Visible"):Connect(menuControls)
    menuControls()
    local function translate(v)
        if v:IsA("TextLabel") and v.Parent:IsA("SurfaceGui") and I.dict[v.Text] then
            I.bind(v, v.Text)
        elseif v:IsA("ProximityPrompt") and v:GetAttribute("Panel") then
            v.AutoLocalize = false
            v.ActionText = T("Ver")
            v.ObjectText = T(v.Parent.Parent.Name)
        elseif v:IsA("ProximityPrompt") and v.Name == "Sentarse" then
            v.AutoLocalize = false
            v.ActionText = T("Sentarse")
        elseif v:IsA("ProximityPrompt") and v.Name == "Acceder" then
            v.AutoLocalize = false
            v.ActionText = T("Entrar en grupo")
            v.ObjectText = T("LA PUERTA ROJA")
        end
    end
    for _, v in workspace:GetDescendants() do
        translate(v)
    end
    workspace.DescendantAdded:Connect(function(v)
        task.defer(function()
            if v.Parent then
                translate(v)
            end
        end)
    end)
    langText.Text = I.names[I.id] .. "  ›"
    local function chat(on)
        pcall(function()
            game.StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, on)
        end)
    end
    chat(false)
    local output = new("AudioDeviceOutput", game.SoundService, { Player = p })
    local function audio(id, vol, loop, speed)
        local a = new(
            "AudioPlayer",
            game.SoundService,
            { Asset = id, Volume = vol, Looping = loop, PlaybackSpeed = speed or 1 }
        )
        new("Wire", a, { SourceInstance = a, TargetInstance = output })
        return a
    end
    local box = audio(RS:WaitForChild("Halloween Music Box").SoundId, 0.28, true, 0.83)
    box.Name = "Caja de invierno"

    local tension = audio(RS:WaitForChild("LaCasona").SoundId, 0.36, true, 0.91)
    tension.Name = "Dentro de la casa"
    local dark = audio(RS:WaitForChild("Creepy Night").SoundId, 0.35, true)
    local bell = audio("rbxasset://sounds/volume_slider.ogg", 0.44, false, 0.86)
    local thump = audio("rbxasset://sounds/action_jump_land.mp3", 0.64, false, 0.55)
    local roar = audio(RS:WaitForChild("Rugido").SoundId, 0.57, false, 1.36)
    roar.Name = "Rugido del Cosechador"
    local muted = false
    local song = nil
    local function music()
        local nextSong = p:GetAttribute("EnEspera") and box
            or state:GetAttribute("Fase") == "Noche" and dark
            or state:GetAttribute("Fase") == "Casa" and tension
            or box
        if song ~= nextSong or muted then
            if song then
                song:Stop()
            end
            song = nextSong
        end
        if not muted and not song.IsPlaying then
            song:Play()
        end
        muteText.Text = T(muted and "SIN MÚSICA" or "MÚSICA  ♪")
    end
    mute.Activated:Connect(function()
        muted = not muted
        music()
    end)
    local function ding(a, speed)
        a:Stop()
        a.TimePosition = 0
        a.PlaybackSpeed = speed
        a:Play()
    end
    langBtn.Activated:Connect(function()
        I.cycle()
        langText.Text = I.names[I.id] .. "  ›"
        music()
        for _, m in workspace.Pueblo.Casas:GetChildren() do
            if m.Entrada:FindFirstChild("Acceder") then
                translate(m.Entrada.Acceder)
            end
        end
    end)
    local msgId = 0
    local function message(txt, arg)
        if p:GetAttribute("Gano") then
            return
        end
        msgId += 1
        local id = msgId
        toast.Visible = true
        notice.Text = T(txt, arg)
        ding(bell, 0.92)
        task.delay(3.6, function()
            if msgId == id then
                toast.Visible = false
            end
        end)
    end
    state.Aviso.OnClientEvent:Connect(message)
    local cameraRun = 0
    local function focusPlayer()
        cameraRun += 1
        local current = cameraRun
        if not p:GetAttribute("Activo") then
            return
        end
        task.spawn(function()
            local started = os.clock()
            repeat
                Run.RenderStepped:Wait()
                if
                    current ~= cameraRun
                    or not p:GetAttribute("Activo")
                    or p:GetAttribute("Dentro")
                    or p:GetAttribute("Fuera")
                    or p:GetAttribute("Gano")
                then
                    return
                end
                local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
                local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
                local phase = state:GetAttribute("Fase")
                local house = phase == "Casa"
                if h and r and (house == (r.Position.X > 230)) and r.Position.Y > -28 and r.Position.Y < 42 then
                    local v = r.Position
                    local dir = phase == "Plaza" and V(-1, 0, -0.18).Unit or r.CFrame.LookVector
                    cam.CameraSubject = h
                    cam.Focus = C(v + V(0, 1.2, 0))
                    cam.CFrame = CFrame.lookAt(v - dir * (house and 5.7 or 9) + V(0, 3.9, 0), v + V(0, 1.2, 0))
                    cam.CameraType = Enum.CameraType.Custom
                    return
                end
            until os.clock() - started > 6
            cam.CameraType = Enum.CameraType.Custom
        end)
    end
    p.CharacterAdded:Connect(function(ch)
        ch:WaitForChild("HumanoidRootPart", 10)
        focusPlayer()
    end)
    p:GetAttributeChangedSignal("Entrada"):Connect(focusPlayer)
    local function lighting()
        local phase = p:GetAttribute("EnEspera") and "Plaza" or state:GetAttribute("Fase")
        p.CameraMaxZoomDistance = phase == "Casa" and 7.4 or 17
        local night = phase == "Noche" or phase == "Final" or phase == "Casa"
        L.ClockTime = night and 0.4 or 16.7
        L.Brightness = phase == "Casa" and 0.38 or night and 0.77 or 2.45
        L.ExposureCompensation = phase == "Casa" and -0.49 or night and -0.23 or 0
        L.Ambient = phase == "Casa" and Color3.fromRGB(27, 21, 37)
            or night and Color3.fromRGB(48, 42, 68)
            or Color3.fromRGB(105, 99, 128)
        L.OutdoorAmbient = phase == "Casa" and Color3.fromRGB(32, 38, 58)
            or night and Color3.fromRGB(58, 67, 103)
            or Color3.fromRGB(154, 160, 179)
        local atmosphere = L:FindFirstChildOfClass("Atmosphere")
        if atmosphere then
            atmosphere.Density = night and 0.48 or 0.28
        end
        guideUntil = 0
        music()
        if p:GetAttribute("Activo") and not p:GetAttribute("Gano") then
            local shade = frame(screen, 0, 0, 1, 1, ink, 0.15)
            shade.ZIndex = 10
            tween(shade, 0.68, { BackgroundTransparency = 1 })
            game.Debris:AddItem(shade, 0.8)
            if phase ~= "Grupo" and phase ~= "Final" then
                focusPlayer()
            end
        end
    end
    p:GetAttributeChangedSignal("EnEspera"):Connect(lighting)
    state:GetAttributeChangedSignal("Fase"):Connect(lighting)
    lighting()
    local function enter()
        if not p:GetAttribute("Activo") then
            menu.Visible = true
            hud.Visible = false
            chat(false)
            playText.Text = T("JUGAR    ›")
            return
        end
        menu.Visible = false
        hud.Visible = true
        chat(true)
        lighting()
    end
    p:GetAttributeChangedSignal("Activo"):Connect(enter)
    local waiting = false
    local function startRound()
        if waiting or not menu.Visible or rules.Visible then
            return
        end
        waiting = true
        playText.Text = T("ENTRANDO…")
        for _ = 1, 35 do
            if not menu.Visible then
                break
            end
            if p:GetAttribute("Perfil") and p.Character and p.Character:GetAttribute("Listo") then
                state.Jugar:FireServer()
            end
            task.wait(0.35)
        end
        waiting = false
        if menu.Visible then
            playText.Text = T("JUGAR    ›")
        end
    end
    play.Activated:Connect(startRound)
    local hand = workspace:WaitForChild("Pueblo"):WaitForChild("Saludo")
    local start = hand:GetPivot()
    local lastBeat = 0
    local function celebrate()
        local won = p:GetAttribute("Gano") == true
        if won then
            cameraRun += 1
            toast.Visible = false
            hud.Visible = false
            langBtn.Visible = false
            mute.Visible = false
            for _, track in { box, tension, dark } do
                tween(track, 0.17, { Volume = 0.04 })
            end
        else
            hud.Visible = p:GetAttribute("Activo") == true and not p:GetAttribute("Fuera")
            langBtn.Visible = true
            mute.Visible = true
            tween(box, 0.42, { Volume = 0.28 })
            tween(tension, 0.42, { Volume = 0.36 })
            tween(dark, 0.42, { Volume = 0.35 })
        end
    end
    p:GetAttributeChangedSignal("Gano"):Connect(celebrate)
    require(
        game:GetService("ReplicatedStorage")
            :WaitForChild("Games")
            :WaitForChild("EscapaPuebloTest")
            :WaitForChild("Panel")
    )(
        { shortcut = shortcut, frame = frame, round = round, button = button, label = label, new = new },
        screen,
        hud,
        p,
        state,
        I
    )
    require(
        game:GetService("ReplicatedStorage")
            :WaitForChild("Games")
            :WaitForChild("EscapaPuebloTest")
            :WaitForChild("Orientacion")
    )({ frame = frame, round = round, button = button, label = label, new = new }, hud, p, state, I, world)
    require(
        game:GetService("ReplicatedStorage")
            :WaitForChild("Games")
            :WaitForChild("EscapaPuebloTest")
            :WaitForChild("Ruidos")
    ).ui(
        { frame = frame, round = round, button = button, label = label, new = new },
        screen,
        hud,
        p,
        state,
        I,
        audio,
        output
    )
    local sub, victoryBar = require(
        game:GetService("ReplicatedStorage")
            :WaitForChild("Games")
            :WaitForChild("EscapaPuebloTest")
            :WaitForChild("Gesto")
    ).start(p, cam, { frame = frame, new = new, round = round, label = label }, victory, state, I, audio)
    local replayRow = frame(victory, 0.32, 0.175, 0.36, 0.064, ink, 1)
    replayRow.Visible = false
    replayRow.ZIndex = 18
    local replayBtn = button(replayRow, "OTRA RONDA", 0, 0, 0.62, 1, mint, ink)
    replayBtn.Font = Enum.Font.GothamBlack
    local plazaBtn = button(replayRow, "PLAZA", 0.65, 0, 0.35, 1, "25283d", white)
    plazaBtn.Font = Enum.Font.GothamBold
    local continuar = state:WaitForChild("Continuar")
    replayBtn.Activated:Connect(function()
        continuar:FireServer("replay")
    end)
    plazaBtn.Activated:Connect(function()
        continuar:FireServer("plaza")
    end)
    local echo = require(
        game:GetService("ReplicatedStorage"):WaitForChild("Games"):WaitForChild("EscapaPuebloTest"):WaitForChild("Ecos")
    )(output, state, function()
        return muted
    end)
    require(
        game:GetService("ReplicatedStorage")
            :WaitForChild("Games")
            :WaitForChild("EscapaPuebloTest")
            :WaitForChild("Cosecha")
    )(world, echo)
    require(
        game:GetService("ReplicatedStorage")
            :WaitForChild("Games")
            :WaitForChild("EscapaPuebloTest")
            :WaitForChild("Nevada")
    )(state)
    require(
        game:GetService("ReplicatedStorage")
            :WaitForChild("Games")
            :WaitForChild("EscapaPuebloTest")
            :WaitForChild("Sombra")
    )(state)
    require(
        game:GetService("ReplicatedStorage")
            :WaitForChild("Games")
            :WaitForChild("EscapaPuebloTest")
            :WaitForChild("Regalos")
    )(state, { button = button, new = new, frame = frame, round = round, label = label }, hud, screen, I)
    task.spawn(function()
        require(
            game:GetService("ReplicatedStorage")
                :WaitForChild("Games")
                :WaitForChild("EscapaPuebloTest")
                :WaitForChild("CeredyUI")
        )(hudKit, screen, I)
    end)
    require(
        game:GetService("ReplicatedStorage")
            :WaitForChild("Games")
            :WaitForChild("EscapaPuebloTest")
            :WaitForChild("Suspenso")
    )(
        { frame = frame, round = round, button = button, label = label, new = new },
        screen,
        hud,
        p,
        state,
        I,
        function(kind)
            if kind == "moneda" then
                ding(bell, 1.8)
            elseif kind == "trampa" then
                ding(thump, 0.75)
            else
                box.Volume = 0.06
                dark.Volume = 0.07
                tension.Volume = 0.05
                ding(thump, 0.59)
                ding(roar, 1.36)
                task.delay(0.79, function()
                    tween(roar, 0.43, { Volume = 0 })
                    tween(tension, 0.67, { Volume = 0.36 })
                    tween(box, 0.67, { Volume = 0.28 })
                    tween(dark, 0.67, { Volume = 0.35 })
                end)
                task.delay(1.31, function()
                    roar:Stop()
                    roar.Volume = 0.57
                end)
            end
        end
    )
    -- La navegación de Roblox maneja cruceta y confirmación. Cada ventana tiene
    -- su propio foco para que la selección no pase a botones que quedan detrás.
    do
        local input = game:GetService("UserInputService")
        local gui = game:GetService("GuiService")
        local tv = gui:IsTenFootInterface()
        local function pad()
            return tv or input.PreferredInput == Enum.PreferredInput.Gamepad
        end
        local shop, prizes = hud.Tienda, hud.Premios
        local panel, voices, caught, vote = screen.Panel, hud.Sonidos, screen.Captura, hud.Dificultad
        local prompt = round(frame(hud, 0.828, 0.746, 0.152, 0.051, ink, 0.08), 8)
        local caption = label(prompt, "", 0.02, 0.11, 0.96, 0.78, white)
        prompt.Visible = false
        local isPS = input:GetStringForKeyCode(Enum.KeyCode.ButtonB) == "ButtonCircle"
        local function contain(container)
            container.SelectionGroup = true
            local stop = Enum.SelectionBehavior.Stop
            container.SelectionBehaviorUp = stop
            container.SelectionBehaviorDown = stop
            container.SelectionBehaviorLeft = stop
            container.SelectionBehaviorRight = stop
        end
        for _, container in { panel, voices, caught, rules, vote } do
            contain(container)
        end
        local function visible(b)
            if not b or not b.Selectable or b.AbsoluteSize.X <= 0 or b.AbsoluteSize.Y <= 0 then
                return false
            end
            local n = b
            while n and n ~= screen do
                if n:IsA("GuiObject") and not n.Visible then
                    return false
                end
                n = n.Parent
            end
            return n == screen
        end
        local function window()
            if caught.Visible then
                return caught, caught:FindFirstChild("Continuar", true)
            end
            if menu.Visible then
                if rules.Visible then
                    return rules, rules.VolverReglas
                end
                return menu, play
            end
            if panel.Visible then
                for i = 1, 5 do
                    local b = panel:FindFirstChild("Tab" .. i, true)
                    if b and b.Line.Visible and b.Visible then
                        return panel, b
                    end
                end
                return panel, panel:FindFirstChild("CerrarTienda", true)
            end
            if voices.Visible then
                return voices, voices:FindFirstChild("Emote1", true)
            end
            if vote.Visible then
                return vote, vote.Nivel2
            end
            if hud.Salir.Visible then
                return hud.Salir, hud.Salir
            end
        end
        play.SelectionOrder = -1
        local lastWindow
        local function refresh()
            if not game:IsLoaded() or not screen.Enabled or screen.AbsoluteSize.X < 1 then
                return
            end
            local selected = gui.SelectedObject
            local own = selected and selected:IsDescendantOf(screen)
            local w, first = window()
            local enabled = pad() and not gui.MenuIsOpen
            prompt.Visible = enabled and hud.Visible and not w and shop.Visible
            if prompt.Visible then
                caption.Text = own and ((isPS and "○" or "B") .. "  " .. T("VOLVER")) or ("↑  " .. T("MENÚ"))
            end
            if not enabled then
                if own then
                    gui.SelectedObject = nil
                end
                lastWindow = nil
                return
            end
            if selected and not own then
                return
            end
            if w and (w ~= lastWindow or not visible(selected)) then
                if not visible(first) then
                    first = nil
                    for _, v in w:GetDescendants() do
                        if v:IsA("GuiButton") and visible(v) then
                            first = v
                            break
                        end
                    end
                end
                if first == play then
                    gui:Select(menu.Portada)
                else
                    gui.SelectedObject = first
                end
            elseif not w and (lastWindow or (own and not visible(selected))) then
                gui.SelectedObject = nil
            end
            lastWindow = w
        end
        -- El botón principal también inicia desde la portada si la consola
        -- recibe la confirmación antes de activar la navegación nativa.
        local accept
        input.InputEnded:Connect(function(key)
            if key ~= accept then
                return
            end
            accept = nil
            if not gui.MenuIsOpen and (gui.SelectedObject == play or not gui.SelectedObject) then
                startRound()
            end
        end)
        input.WindowFocusReleased:Connect(function()
            accept = nil
        end)
        input.InputBegan:Connect(function(key, used)
            if not pad() or gui.MenuIsOpen or input:GetFocusedTextBox() then
                return
            end
            local obj = gui.SelectedObject
            if obj and not obj:IsDescendantOf(screen) then
                return
            end
            local w = window()
            if key.KeyCode == Enum.KeyCode.ButtonA and w == menu and (not obj or obj == play) and not used then
                accept = key
            elseif key.KeyCode == Enum.KeyCode.ButtonB then
                if w == panel then
                    panel.Visible = false
                elseif w == voices then
                    voices.Visible = false
                elseif w == rules then
                    rules.Visible = false
                    menu.Portada.Visible = true
                elseif w == hud.Salir then
                    state.Salir:FireServer()
                elseif not w then
                    gui.SelectedObject = nil
                end
            elseif key.KeyCode == Enum.KeyCode.DPadUp and not w and not obj and visible(shop) then
                gui.SelectedObject = shop
            end
        end)
        local function arrange()
            local gap = hint.Visible and 0 or -0.105
            shop.Position = u(0.904, 0.579 + gap)
            prizes.Position = u(0.904, 0.683 + gap)
            prompt.Position = u(0.828, 0.746 + gap)
            shop.NextSelectionUp = hint.Visible and hint or mute
            mute.NextSelectionDown = hint.Visible and hint or shop
        end
        hint.NextSelectionDown = shop
        prizes.NextSelectionUp = shop
        shop.NextSelectionDown = prizes
        hint:GetPropertyChangedSignal("Visible"):Connect(arrange)
        arrange()
        local elapsed = 0
        Run.Heartbeat:Connect(function(dt)
            elapsed += dt
            if elapsed < 0.075 then
                return
            end
            elapsed = 0
            refresh()
        end)
    end
    local last, pan = 0, 0
    local plazaEnteredAt = 0
    local plazaSpawnPos = nil
    local shownTips = {}
    local tipUntil = 0
    local function showTip(key)
        if shownTips[key] then
            return
        end
        shownTips[key] = true
        local msg = T(key)
        notice.Text = msg
        toast.Visible = true
        tipUntil = os.clock() + 5.5
        task.delay(5.6, function()
            if os.clock() >= tipUntil and notice.Text == msg then
                toast.Visible = false
            end
        end)
    end
    local PLAZA_DOORS = {
        { house = "Casa 3", title = "01 • LA PUERTA ROJA", tip = "Encontrá 3 llaves y escapá del Cosechador" },
        { house = "Casa 2", title = "02 • JUEGOS DE CEREDY", tip = "Superá los minijuegos en la arena violeta" },
        { house = "Casa 7", title = "03 • CIUDAD • APAGÓN", tip = "Elegí rol, encendé 4 luces y escapá de El Vigía" },
    }
    p:SetAttribute("MenuPreparado", true)
    Run.RenderStepped:Connect(function(dt)
        local t = os.clock()
        if menu.Visible then
            cam.CameraType = Enum.CameraType.Scriptable
            -- Enfocar al Señor Rojo en el espacio libre entre la guía y los botones.
            pan += ((rules.Visible and 1 or 0) - pan) * (1 - math.exp(-dt * 8))
            local aspect = cam.ViewportSize.X / math.max(cam.ViewportSize.Y, 1)
            local offset = 0.15 + pan * (aspect > 1.75 and 0.091 or 0.068)
            local angle = math.atan(2 * offset * math.tan(math.rad(cam.FieldOfView / 2)) * math.clamp(aspect, 1, 2.5))
            local target = V(0, 15.2, 0)
            cam.Focus = C(target)
            cam.CFrame = CFrame.lookAt(V(14 + math.cos(t * 0.21) * 2, 14, 34 + pan * 1.35), target) * R(0, angle, 0)
        end
        hand:PivotTo(start * C(0, 0.55 * math.sin(t * 2.4), 0) * R(0, math.sin(t * 1.9) * 0.53, math.sin(t * 3) * 0.19))
        if t - last < 0.055 then
            return
        end
        last = t
        for _, obj in world:GetChildren() do
            if obj.Name == "Arbusto" then
                local fading = p:GetAttribute("Arbusto") == obj:GetPivot().Position
                if fading ~= (obj:GetAttribute("TenueLocal") == true) then
                    obj:SetAttribute("TenueLocal", fading)
                    for _, leaf in obj:GetChildren() do
                        if leaf:IsA("BasePart") then
                            leaf.LocalTransparencyModifier = fading and 0.78 or 0
                        end
                    end
                end
            end
            if obj:GetAttribute("Gira") then
                obj:PivotTo(C(obj:GetPivot().Position) * R(0, t * 1.65, 0))
            end
        end
        if menu.Visible or p:GetAttribute("Fuera") then
            tag.Enabled = false
            return
        end
        local phase = state:GetAttribute("Fase")
        local time = workspace:GetServerTimeNow()
        local sec = math.max(0, math.ceil((state:GetAttribute("Fin") or 0) - time))
        local ttl = string.format("%d:%02d", math.floor(sec / 60), sec % 60)
        local k = state:GetAttribute("Llaves") or 0
        local f = state:GetAttribute("Faros") or 0
        local stage, obj = T("PLAZA"), T("Elegí una puerta para jugar")
        local showPlazaBanner = false
        if p:GetAttribute("EnEspera") then
            plazaEnteredAt = 0
            plazaSpawnPos = nil
            phase = "Espera"
            stage = T("PARTIDA EN CURSO")
            obj = T("Esperá la próxima ronda en la plaza")
        elseif phase == "Plaza" then
            local rr = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
            if plazaEnteredAt == 0 then
                plazaEnteredAt = t
                plazaSpawnPos = rr and rr.Position
            end
            local nearDoor = nil
            local houses = workspace:FindFirstChild("Pueblo") and workspace.Pueblo:FindFirstChild("Casas")
            if rr and houses then
                for _, info in PLAZA_DOORS do
                    local house = houses:FindFirstChild(info.house)
                    local entry = house and house:FindFirstChild("Entrada")
                    if entry and (rr.Position - entry.Position).Magnitude <= 24 then
                        nearDoor = info
                        break
                    end
                end
            end
            if nearDoor then
                stage = T(nearDoor.title)
                obj = T(nearDoor.tip)
                showPlazaBanner = true
            elseif (t - plazaEnteredAt) < 8 and (not plazaSpawnPos or not rr or (rr.Position - plazaSpawnPos).Magnitude < 18) then
                stage = T("PLAZA")
                obj = T("Elegí una puerta para jugar")
                showPlazaBanner = true
            end
        else
            plazaEnteredAt = 0
            plazaSpawnPos = nil
        end
        if not p:GetAttribute("EnEspera") and phase == "Grupo" then
            stage = T("LA PUERTA ROJA")
                .. "   •   "
                .. T(theme.Levels[state:GetAttribute("Nivel") or 2])
                .. "   •   "
                .. (state:GetAttribute("Grupo") or 0)
                .. " "
                .. T("en grupo")
            obj = T(p:GetAttribute("EnPuerta") and "Entramos juntos en %s" or "Acercate para entrar • %s", sec)
        elseif phase == "Casa" then
            local rr = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
            local y = rr and rr.Position.Y or 0
            stage = T(y > 13 and "PISO 2" or y < -6 and "SÓTANO" or "PLANTA BAJA") .. "   /   " .. ttl
            obj = k < 3 and T("Llaves") .. "   " .. k .. " / 3" or T("Encontrá la salida")
        elseif phase == "Noche" then
            stage = T("MEDIANOCHE") .. "   /   " .. ttl
            local count = state:GetAttribute("Total") or 3
            local waitFor = math.ceil((state:GetAttribute("Apertura") or 0) - time)
            if f < count then
                obj = T(
                    p:GetAttribute("Fusible") and "Llevalo al generador celeste"
                        or world:FindFirstChild("Fusible") and "Buscá el fusible naranja"
                        or "Acompañá al equipo al generador"
                ) .. "   " .. f .. " / " .. count
            elseif waitFor > 0 then
                obj = T("Resistí") .. "   " .. waitFor .. " s"
            elseif (state:GetAttribute("Carga") or 0) < 100 then
                obj = T("Palanca roja al norte") .. "   " .. (state:GetAttribute("Carga") or 0) .. "%"
            else
                obj = T("¡Cruzá el portón norte!")
            end
        elseif phase == "Final" then
            stage = T("AMANECER")
            obj = T("Volvemos a la plaza en %s", sec)
        end
        status.Text = string.upper(stage)
        taskLabel.Text = obj
        local safe = math.ceil((p:GetAttribute("Escudo") or 0) - time)
        local danger = p:GetAttribute("Peligro")
        local bush = phase == "Noche" and p:GetAttribute("Arbusto") ~= nil
        alert.Visible = (phase == "Casa" or phase == "Noche")
            and (danger == true or safe > 0 or bush)
            and not victory.Visible
        alert.BackgroundColor3 = rgb(safe > 0 and "147366" or "c32741")
        alertText.Text = safe > 0 and T("REFUGIO") .. "   " .. safe .. " s" or T("¡CORRÉ!  ESTÁ CERCA")
        if bush and safe <= 0 then
            alert.BackgroundColor3 = rgb(danger and "a64c14" or "106657")
            alertText.Text = T(danger and "¡TE PUEDE OLER!" or "OCULTO EN EL ARBUSTO")
        end
        if alert.Visible and danger and t - lastBeat > 0.57 then
            lastBeat = t
            ding(thump, 0.56)
        end
        local v = p:GetAttribute("Guia")
        hint.Visible = phase ~= "Espera"
            and p:GetAttribute("Pase") == true
            and not p:GetAttribute("Dentro")
            and phase ~= "Final"
            and phase ~= "Grupo"
            and not victory.Visible
        tag.Enabled = p:GetAttribute("Pase") == true and hint.Visible and t < guideUntil and v ~= nil
        hintText.Text = T(tag.Enabled and "SEGUÍ ▼" or "PISTA")
        if tag.Enabled then
            marker.Position = v + V(0, 4 + math.sin(t * 5) * 0.46, 0)
            local pv, onscreen = cam:WorldToViewportPoint(marker.Position)
            if not onscreen then
                hintText.Text = pv.X < cam.ViewportSize.X / 2 and "◀ ◀" or "▶ ▶"
            end
        end
        local inMini = theme.inMinigame(p)
        top.Visible = not victory.Visible and not inMini and (phase ~= "Plaza" or showPlazaBanner)
        helpHud.Visible = phase == "Plaza" and not inMini and not victory.Visible and not menu.Visible
        if phase ~= "Plaza" and not menu.Visible and rules.Visible then
            rules.Visible = false
        end
        if not inMini and not victory.Visible and not menu.Visible then
            if phase == "Plaza" and not p:GetAttribute("EnEspera") then
                if (p:GetAttribute("Giros") or 0) > 0 and shownTips["plaza_done"] then
                    showTip("🎁 Tenés un giro gratis en la Tienda (botón TIENDA).")
                else
                    shownTips["plaza_done"] = true
                    showTip("💡 Acercate a una puerta para jugar o tocá ? AYUDA cuando quieras.")
                end
            elseif phase == "Casa" then
                showTip("💡 Revisá muebles con brillo para hallar 3 llaves. Si oís pasos, escondete.")
            elseif phase == "Noche" then
                if f < (state:GetAttribute("Total") or 3) then
                    showTip("💡 Llevá los fusibles naranjas al generador celeste y escondete en arbustos.")
                else
                    showTip("💡 ¡Generador listo! Quedate junto a la palanca roja al norte para abrir el portón.")
                end
            end
        end
        if victory.Visible or inMini or notice.Text == "" then
            toast.Visible = false
        end
        if inMini then
            alert.Visible = false
        end
        if victory.Visible then
            sub.Text = phase == "Final" and T("Otra ronda en %s", sec) or T("Esperando al grupo") .. "   •   " .. ttl
        end
        local showChoice = victory.Visible and phase == "Final"
        replayRow.Visible = showChoice
        if showChoice then
            replayRow.Position = UDim2.fromScale(0.32, victoryBar.Position.Y.Scale + 0.05)
            local want = p:GetAttribute("QuiereSeguir")
            local doorName = state:GetAttribute("UltimaPuerta") == "Ciudad" and "CIUDAD" or "PUERTA ROJA"
            replayBtn.Text = want == true and ("✓ " .. doorName) or ("▶ " .. doorName)
            replayBtn.BackgroundColor3 = rgb(want == true and "65ffda" or "42e8be")
            plazaBtn.Text = want == false and "✓ PLAZA" or "PLAZA"
            plazaBtn.BackgroundColor3 = rgb(want == false and "c32741" or "25283d")
        end
    end)
end

return Interface
