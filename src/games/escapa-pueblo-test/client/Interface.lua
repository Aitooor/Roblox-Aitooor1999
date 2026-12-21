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
    local TagsCatalog = require(RS:WaitForChild("Games"):WaitForChild("EscapaPuebloTest"):WaitForChild("TagsCatalog"))
    local catalog = require(RS:WaitForChild("Games"):WaitForChild("EscapaPuebloTest"):WaitForChild("Catalogo"))
    if fwLocale then
        I.attach(fwLocale)
    end
    local T = I.t
    local world = workspace:WaitForChild("Ronda")
    local retencion = state:WaitForChild("Retencion", 10)
    local menuHouseName = "Casa 2"
    local playUiSound = nil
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
    -- Paleta y estilo unificado de TIENDA / PREMIOS (no tocar Panel.lua ni FeriaUI.lua).
    local function styleTiendaShell(f)
        round(f, 17)
        f.BackgroundColor3 = Color3.new(1, 1, 1)
        f.BackgroundTransparency = 0.016
        local oldGrad = f:FindFirstChildOfClass("UIGradient")
        if oldGrad then
            oldGrad:Destroy()
        end
        new("UIGradient", f, {
            Color = ColorSequence.new(rgb("45277a"), rgb("111331")),
            Rotation = 62,
        })
        local oldSt = f:FindFirstChildOfClass("UIStroke")
        if oldSt then
            oldSt:Destroy()
        end
        new("UIStroke", f, {
            Color = rgb("bc88ff"),
            Thickness = 3,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        })
    end
    local function styleTiendaClose(b)
        b.BackgroundColor3 = rgb("dc355d")
        b.TextColor3 = rgb(white)
        b.Text = "×"
        round(b, 9)
        local oldSt = b:FindFirstChildOfClass("UIStroke")
        if oldSt then
            oldSt:Destroy()
        end
        new("UIStroke", b, {
            Color = rgb("ff8ba3"),
            Thickness = 2,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        })
    end
    local function shadeCard(f, topHex, botHex, rot)
        f.BackgroundColor3 = Color3.new(1, 1, 1)
        local oldGrad = f:FindFirstChildOfClass("UIGradient")
        if oldGrad then
            oldGrad:Destroy()
        end
        return new("UIGradient", f, {
            Color = ColorSequence.new(rgb(topHex), rgb(botHex or "251839")),
            Rotation = rot or 75,
        })
    end
    local function shadeCardColor(f, topCol, botCol, rot)
        f.BackgroundColor3 = Color3.new(1, 1, 1)
        local oldGrad = f:FindFirstChildOfClass("UIGradient")
        if oldGrad then
            oldGrad:Destroy()
        end
        return new("UIGradient", f, {
            Color = ColorSequence.new(topCol, botCol),
            Rotation = rot or 75,
        })
    end
    -- Los íconos del HUD se dibujan con formas nativas.
    local styles = {
        Pista = { "ffe874", "ff9f17", "9d430b", "4a260d" },
        Tienda = { "63ffec", "0acaba", "035a75", "063249" },
        Premios = { "da83ff", "9b37ed", "521980", "ffffff" },
        Tags = { "ffd859", "ff7b29", "7a3309", "3a1604" },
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
        elseif name == "Tags" then
            shape(0.5, 0.5, 0.78, 0.56, dark, 0.22, -20)
            shape(0.5, 0.5, 0.66, 0.44, "fff6d8", 0.18, -20)
            shape(0.28, 0.56, 0.14, 0.14, dark, 0.5)
            shape(0.56, 0.46, 0.26, 0.26, "ff7b29", 0.2, 25)
            shape(0.56, 0.46, 0.14, 0.14, "ffe874", 0.5)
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
                door = 2,
                house = "Casa 2",
                pill = "02    /    JUEGOS DE CEREDY",
                accent = "8c4dff",
                glow = "d1b0ff",
                line1 = "Superá sus desafíos",
                line2 = "antes de que se apague",
                line3 = "LA ARENA.",
                showEyes = false,
            },
            {
                door = 3,
                house = "Casa 3",
                pill = "03    /    LA PUERTA ROJA",
                accent = red,
                glow = "ff727b",
                line1 = "Encontrá las tres llaves",
                line2 = "antes de que él te encuentre",
                line3 = "A VOS.",
                showEyes = true,
            },
            {
                door = 7,
                house = "Casa 7",
                pill = "07    /    CIUDAD • APAGÓN",
                accent = "1ea8e8",
                glow = "72fff0",
                line1 = "Encendé las cuatro luces",
                line2 = "antes de que te atrape",
                line3 = "EL VIGÍA.",
                showEyes = false,
            },
        }
        table.sort(DOORS, function(a, b)
            return (a.door or 999) < (b.door or 999)
        end)
        local chapter = round(frame(group, 0, 0, 0.72, 0.077, DOORS[1].accent), 6)
        chapter.Name = "Capitulo"
        chapter.ZIndex = 20
        new("UIStroke", chapter, {
            Color = rgb(white),
            Thickness = 1.4,
            Transparency = 0.72,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        })
        local chapterText = label(chapter, DOORS[1].pill, 0.04, 0.17, 0.82, 0.66)
        chapterText.ZIndex = 21
        local chapterArrow = label(chapter, "▼", 0.86, 0.17, 0.10, 0.66, white, Enum.Font.GothamBlack)
        chapterArrow.ZIndex = 21
        local chapterBtn = new("TextButton", chapter, {
            Name = "CambiarPuerta",
            Text = "",
            Size = u(1, 1),
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            ZIndex = 22,
        })
        left(label(group, "EN ESTE", 0, 0.11, 0.95, 0.165, white))
        local title = left(label(group, "PUEBLO", -0.006, 0.242, 0.98, 0.221, gold))
        title.Rotation = -3
        new("UIStroke", title, { Color = rgb("582333"), Thickness = 2 })
        local copy = frame(group, 0, 0.473, 1, 0.241, ink, 1)
        local copyBar = round(frame(copy, 0, 0.085, 0.009, 0.83, DOORS[1].accent), 4)
        local copyLine1 = left(label(copy, DOORS[1].line1, 0.038, 0.01, 0.95, 0.286, white, Enum.Font.GothamBold))
        local copyLine2 = left(label(copy, DOORS[1].line2, 0.038, 0.305, 0.95, 0.283, white, Enum.Font.GothamMedium))
        local second = left(label(copy, DOORS[1].line3, 0.036, 0.592, 0.62, 0.415, DOORS[1].glow))
        new("UIStroke", second, { Color = rgb("300f25"), Thickness = 1.4 })
        -- Botones de tela con el brillo de los ojos del Cosechador.
        local eyes = frame(copy, 0.42, 0.642, 0.158, 0.34, ink, 1)
        eyes.Visible = DOORS[1].showEyes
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
        local dropW = 0.76
        local dropH = 0.072 * #DOORS + 0.036
        local dropdown = round(frame(group, 0, 0.088, dropW, dropH, "12112a", 0.03), 10)
        dropdown.Name = "DesplegablePuertas"
        dropdown.Visible = false
        dropdown.ZIndex = 30
        dropdown.ClipsDescendants = true
        local dropdownStroke = new("UIStroke", dropdown, {
            Color = rgb(DOORS[1].accent),
            Thickness = 1.8,
            Transparency = 0.18,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        })
        new("UIPadding", dropdown, {
            PaddingTop = UDim.new(0, 6),
            PaddingBottom = UDim.new(0, 6),
            PaddingLeft = UDim.new(0, 6),
            PaddingRight = UDim.new(0, 6),
        })
        new("UIListLayout", dropdown, {
            FillDirection = Enum.FillDirection.Vertical,
            Padding = UDim.new(0, 5),
            SortOrder = Enum.SortOrder.LayoutOrder,
        })
        local doorIndex = 1
        local dropdownOpen = false
        local lastDoorSwitch = os.clock()
        local dropdownRows = {}
        local function refreshDropdownRows()
            local cur = DOORS[doorIndex]
            dropdownStroke.Color = rgb(cur.accent)
            for idx, r in dropdownRows do
                local active = idx == doorIndex
                local d = DOORS[idx]
                r.btn.BackgroundColor3 = rgb(active and "28254d" or "181632")
                r.stroke.Color = rgb(active and d.accent or "3c3866")
                r.stroke.Transparency = active and 0.08 or 0.55
                r.check.Visible = active
            end
        end
        local function setDropdownOpen(open)
            dropdownOpen = open
            Tween:Create(chapterArrow, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Rotation = open and 180 or 0,
            }):Play()
            if open then
                refreshDropdownRows()
                dropdown.Size = UDim2.fromScale(dropW, 0.01)
                dropdown.Visible = true
                Tween:Create(dropdown, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    Size = UDim2.fromScale(dropW, dropH),
                }):Play()
            else
                dropdown.Visible = false
            end
        end
        local function showDoor(idx, silent)
            doorIndex = ((idx - 1) % #DOORS) + 1
            lastDoorSwitch = os.clock()
            local d = DOORS[doorIndex]
            menuHouseName = d.house or "Casa 2"
            Tween:Create(chapter, TweenInfo.new(0.28), { BackgroundColor3 = rgb(d.accent) }):Play()
            Tween:Create(copyBar, TweenInfo.new(0.28), { BackgroundColor3 = rgb(d.accent) }):Play()
            second.TextColor3 = rgb(d.glow)
            I.bind(chapterText, d.pill)
            I.bind(copyLine1, d.line1)
            I.bind(copyLine2, d.line2)
            I.bind(second, d.line3)
            eyes.Visible = d.showEyes
            refreshDropdownRows()
            if not silent and playUiSound then
                playUiSound(1.32)
            end
        end
        for idx, d in DOORS do
            local row = new("TextButton", dropdown, {
                Name = "OpcionPuerta" .. idx,
                LayoutOrder = idx,
                Size = UDim2.new(1, 0, 1 / #DOORS, -4),
                BackgroundColor3 = rgb("181632"),
                BackgroundTransparency = 0.04,
                AutoButtonColor = false,
                Text = "",
                ZIndex = 31,
            })
            round(row, 8)
            local rStroke = new("UIStroke", row, {
                Color = rgb("3c3866"),
                Thickness = 1.4,
                Transparency = 0.55,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            })
            local accentPill = new("Frame", row, {
                Size = UDim2.new(0, 6, 0.64, 0),
                Position = UDim2.new(0, 7, 0.18, 0),
                BackgroundColor3 = rgb(d.accent),
                BorderSizePixel = 0,
                ZIndex = 32,
            })
            round(accentPill, 999)
            local rowText = left(label(row, d.pill, 0.07, 0.16, 0.80, 0.68, white, Enum.Font.GothamBlack))
            rowText.ZIndex = 32
            I.bind(rowText, d.pill)
            local check = label(row, "✓", 0.88, 0.16, 0.09, 0.68, d.glow, Enum.Font.GothamBlack)
            check.ZIndex = 32
            check.Visible = idx == doorIndex
            row.MouseEnter:Connect(function()
                if idx ~= doorIndex then
                    row.BackgroundColor3 = rgb("2a2752")
                end
            end)
            row.MouseLeave:Connect(function()
                if idx ~= doorIndex then
                    row.BackgroundColor3 = rgb("181632")
                end
            end)
            row.Activated:Connect(function()
                showDoor(idx)
                lastDoorSwitch = os.clock() + 1.5
                setDropdownOpen(false)
            end)
            dropdownRows[idx] = { btn = row, stroke = rStroke, check = check }
        end
        refreshDropdownRows()
        showDoor(1, true)
        chapterBtn.Activated:Connect(function()
            setDropdownOpen(not dropdownOpen)
            if playUiSound then
                playUiSound(1.18)
            end
        end)
        game:GetService("UserInputService").InputBegan:Connect(function(k, used)
            if not dropdownOpen then
                return
            end
            if (k.KeyCode == Enum.KeyCode.Backspace or k.KeyCode == Enum.KeyCode.ButtonB) and not used then
                setDropdownOpen(false)
            elseif
                k.UserInputType == Enum.UserInputType.MouseButton1 or k.UserInputType == Enum.UserInputType.Touch
            then
                local pos = k.Position
                local dp, ds = dropdown.AbsolutePosition, dropdown.AbsoluteSize
                local cp, cs = chapter.AbsolutePosition, chapter.AbsoluteSize
                local inDrop = pos.X >= dp.X and pos.X <= dp.X + ds.X and pos.Y >= dp.Y and pos.Y <= dp.Y + ds.Y
                local inChip = pos.X >= cp.X and pos.X <= cp.X + cs.X and pos.Y >= cp.Y and pos.Y <= cp.Y + cs.Y
                if not inDrop and not inChip then
                    setDropdownOpen(false)
                end
            end
        end)
        game:GetService("GuiService").MenuOpened:Connect(function()
            if dropdownOpen then
                setDropdownOpen(false)
            end
        end)
        menu:GetPropertyChangedSignal("Visible"):Connect(function()
            if not menu.Visible and dropdownOpen then
                setDropdownOpen(false)
            end
        end)
        group:GetPropertyChangedSignal("Visible"):Connect(function()
            if not group.Visible and dropdownOpen then
                setDropdownOpen(false)
            end
        end)
        task.spawn(function()
            while menu.Parent do
                task.wait(0.5)
                if menu.Visible and group.Visible and not dropdownOpen and (os.clock() - lastDoorSwitch) >= 4.5 then
                    showDoor(doorIndex + 1, true)
                end
            end
        end)
        play, playText = button(group, "JUGAR    ›", 0, 0.762, 0.536, 0.143, gold, ink)
        play.Name = "Jugar"
        play.Activated:Connect(function()
            if dropdownOpen then
                setDropdownOpen(false)
            end
        end)
        local help, helpText = button(group, "CÓMO JUGAR", 0.569, 0.762, 0.431, 0.143, "24223e", white)
        help.Name = "ComoJugar"
        help.Activated:Connect(function()
            if dropdownOpen then
                setDropdownOpen(false)
            end
        end)
        helpText.Size = u(0.88, 0.52)
        helpText.Position = u(0.06, 0.24)
        new("UIStroke", help, { Color = rgb("958aa8"), Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
        rules = round(frame(screen, 0.04, 0.07, 0.60, 0.86, "12112a", 0.02), 17)
        rules.Name = "Reglas"
        rules.Visible = false
        rules.ZIndex = 12
        styleTiendaShell(rules)
        local rulesClose = new("TextButton", rules, {
            Name = "CerrarReglas",
            AnchorPoint = Vector2.new(1, 0),
            Position = u(0.96, 0.028),
            Size = u(0.062, 0.078),
            Font = Enum.Font.GothamBlack,
            TextSize = 20,
            Text = "×",
            BorderSizePixel = 0,
            ZIndex = 15,
        })
        styleTiendaClose(rulesClose)
        local headerBar = frame(rules, 0.04, 0.028, 0.92, 0.088, ink, 1)
        local headerBadge = round(frame(headerBar, 0, 0.06, 0.088, 0.88, gold), 999)
        new("UIAspectRatioConstraint", headerBadge, { AspectRatio = 1 })
        new("UIStroke", headerBadge, { Color = rgb("8c5200"), Thickness = 2 })
        local headerQ = label(headerBadge, "?", 0.1, 0.06, 0.8, 0.88, ink, Enum.Font.GothamBlack)
        headerQ.TextScaled = true
        local headerTitle =
            left(label(headerBar, "¿CÓMO SE JUEGA?", 0.085, 0.08, 0.9, 0.84, gold, Enum.Font.GothamBlack))
        headerTitle.TextScaled = true
        local RULE_TABS = {
            {
                label = "★ GENERAL",
                accent = gold,
                controls = {
                    { "WASD", "MOVER", "4be8ff" },
                    { "SPACE", "SALTAR", mint },
                    { "E", "USAR / HABLAR", gold },
                },
                steps = {
                    {
                        gold,
                        "ELEGÍ UNA PUERTA",
                        "Entrá por la 03, 02 o 07",
                        "doors3",
                    },
                    {
                        "ff5c6c",
                        "JUGÁ EN GRUPO",
                        "Solo o con tus amigos",
                        "group",
                    },
                    {
                        "4be8ff",
                        "ESCAPÁ DE NOCHE",
                        "Cruzá el portón norte",
                        "nightgate",
                    },
                    {
                        mint,
                        "GANÁ PREMIOS",
                        "Monedas, skins y giros",
                        "rewards",
                    },
                },
            },
            {
                label = "02 CEREDY",
                accent = "b485ff",
                controls = {
                    { "WASD", "MOVER", "4be8ff" },
                    { "SPACE", "SALTAR", mint },
                    { "E", "INTERACTUAR", "b485ff" },
                },
                steps = {
                    {
                        "b485ff",
                        "PUERTA VIOLETA 02",
                        "Entrá a la arena de Ceredy",
                        "door02",
                    },
                    {
                        gold,
                        "GANÁ PRUEBAS",
                        "Superá cada minijuego",
                        "star_timer",
                    },
                    {
                        "ff5c6c",
                        "ESQUIVÁ A CEREDY",
                        "¡No pares de moverte!",
                        "dodge",
                    },
                    {
                        mint,
                        "MUCHOS PREMIOS",
                        "Sumá monedas y disfraces",
                        "crown_coins",
                    },
                },
            },
            {
                label = "03 ROJA",
                accent = "ff5c6c",
                controls = {
                    { "WASD", "MOVER", "4be8ff" },
                    { "E", "REVISAR / ESCONDER", gold },
                    { "SPACE", "SALTAR", mint },
                },
                steps = {
                    {
                        "ff5c6c",
                        "PUERTA ROJA 03",
                        "Seguí las flechas rojas",
                        "door03",
                    },
                    {
                        gold,
                        "BUSCÁ 3 LLAVES",
                        "Revisá muebles brillantes",
                        "keys3",
                    },
                    {
                        "d1b0ff",
                        "ESCONDETE",
                        "Metete en armarios o camas",
                        "hide",
                    },
                    {
                        mint,
                        "PORTÓN NORTE",
                        "Tocá la palanca y corré",
                        "lever",
                    },
                },
            },
            {
                label = "07 CIUDAD",
                accent = "4be8ff",
                controls = {
                    { "WASD", "MOVER", "4be8ff" },
                    { "E", "REPARAR", gold },
                    { "Q", "TURBO", "72fff0" },
                    { "F", "PODER", "d1b0ff" },
                },
                steps = {
                    {
                        "4be8ff",
                        "PUERTA AZUL 07",
                        "Elegí tu rol y dificultad",
                        "door07",
                    },
                    {
                        gold,
                        "4 LUCES Y 3 SELLOS",
                        "Repará luces y pisá discos",
                        "lights_seals",
                    },
                    {
                        "d1b0ff",
                        "TURBO [Q] Y PODER [F]",
                        "7 panes = modo SIX SEVEN",
                        "keys_qf",
                    },
                    {
                        mint,
                        "ESCAPE FINAL",
                        "Cruzá el portón azul",
                        "blue_escape",
                    },
                },
            },
        }
        local function drawIllustration(canvas, iconId, col)
            for _, child in canvas:GetChildren() do
                child:Destroy()
            end
            local function box(x, y, w, h, color, r, rot, strokeCol)
                local f = frame(canvas, x, y, w, h, color)
                f.AnchorPoint = Vector2.new(0.5, 0.5)
                f.Rotation = rot or 0
                round(f, r or 6)
                if strokeCol then
                    new("UIStroke", f, { Color = rgb(strokeCol), Thickness = 1.6 })
                end
                return f
            end
            local function txt(parent, str, x, y, w, h, color)
                local t = new("TextLabel", parent, {
                    Text = str,
                    Position = u(x, y),
                    Size = u(w, h),
                    BackgroundTransparency = 1,
                    TextColor3 = rgb(color),
                    Font = Enum.Font.GothamBlack,
                    TextScaled = true,
                })
                return t
            end
            local function badgePill(str, x, y, w, h, bg, fg)
                local pill = box(x, y, w, h, bg, 999, 0, "12112a")
                txt(pill, str, 0.08, 0.08, 0.84, 0.84, fg)
                return pill
            end
            local function miniDoor(x, y, w, h, color, numStr)
                local d = box(x, y, w, h, color, 6, 0, "0d0b1a")
                local inner = box(x, y + 0.01, w * 0.72, h * 0.76, "121024", 4, 0)
                inner.ZIndex = 2
                local knob = box(x + w * 0.22, y + h * 0.05, w * 0.16, w * 0.16, gold, 999)
                knob.ZIndex = 4
                local num = txt(inner, numStr, 0.06, 0.18, 0.88, 0.64, white)
                num.ZIndex = 3
                return d
            end
            if iconId == "doors3" then
                miniDoor(0.24, 0.54, 0.24, 0.68, "e63946", "03")
                miniDoor(0.50, 0.48, 0.26, 0.76, "8c4dff", "02")
                miniDoor(0.76, 0.54, 0.24, 0.68, "1ea8e8", "07")
            elseif iconId == "group" then
                box(0.36, 0.72, 0.26, 0.36, "4be8ff", 10, 0, "0d0b1a")
                box(0.36, 0.38, 0.24, 0.36, "ffe1b8", 999, 0, "0d0b1a")
                box(0.32, 0.36, 0.05, 0.09, ink, 999)
                box(0.40, 0.36, 0.05, 0.09, ink, 999)
                box(0.64, 0.72, 0.26, 0.36, "ff5c6c", 10, 0, "0d0b1a")
                box(0.64, 0.38, 0.24, 0.36, "ffd29d", 999, 0, "0d0b1a")
                box(0.60, 0.36, 0.05, 0.09, ink, 999)
                box(0.68, 0.36, 0.05, 0.09, ink, 999)
                badgePill("▶", 0.50, 0.80, 0.24, 0.30, mint, ink)
            elseif iconId == "nightgate" then
                box(0.26, 0.28, 0.26, 0.40, gold, 999)
                box(0.32, 0.24, 0.22, 0.36, "1b1936", 999)
                box(0.56, 0.56, 0.56, 0.62, "2a3552", 6, 0, "4be8ff")
                for i = -1, 1 do
                    box(0.56 + i * 0.14, 0.56, 0.05, 0.56, "4be8ff", 4)
                end
                badgePill("▶", 0.76, 0.72, 0.28, 0.30, mint, ink)
            elseif iconId == "rewards" then
                local c = box(0.34, 0.52, 0.36, 0.56, gold, 999, 0, "915600")
                txt(c, "$", 0.16, 0.10, 0.68, 0.80, "6e3d00")
                box(0.68, 0.62, 0.34, 0.46, "ff4d8d", 6, 0, "0d0b1a")
                box(0.68, 0.40, 0.40, 0.16, "ff80b0", 5, 0, "0d0b1a")
                box(0.68, 0.58, 0.08, 0.50, gold, 2)
                box(0.68, 0.28, 0.18, 0.14, gold, 999, -20)
            elseif iconId == "door03" then
                miniDoor(0.42, 0.50, 0.38, 0.78, "ff4558", "03")
                badgePill("▶", 0.76, 0.62, 0.28, 0.32, "ff5c6c", white)
            elseif iconId == "keys3" then
                local k = frame(canvas, 0.44, 0.52, 0.66, 0.66, ink, 1)
                k.AnchorPoint = Vector2.new(0.5, 0.5)
                k.Rotation = -28
                local head = frame(k, 0.24, 0.50, 0.42, 0.42, gold)
                head.AnchorPoint = Vector2.new(0.5, 0.5)
                round(head, 999)
                new("UIStroke", head, { Color = rgb("8c5200"), Thickness = 2 })
                local hole = frame(head, 0.50, 0.50, 0.42, 0.42, "1b1936")
                hole.AnchorPoint = Vector2.new(0.5, 0.5)
                round(hole, 999)
                local stem = frame(k, 0.64, 0.50, 0.50, 0.16, gold)
                stem.AnchorPoint = Vector2.new(0.5, 0.5)
                round(stem, 4)
                local t1 = frame(k, 0.78, 0.64, 0.12, 0.22, gold)
                t1.AnchorPoint = Vector2.new(0.5, 0.5)
                round(t1, 3)
                local t2 = frame(k, 0.64, 0.62, 0.10, 0.16, gold)
                t2.AnchorPoint = Vector2.new(0.5, 0.5)
                round(t2, 3)
                badgePill("×3", 0.76, 0.30, 0.28, 0.30, gold, ink)
            elseif iconId == "hide" then
                box(0.46, 0.54, 0.54, 0.78, "6e478a", 6, 0, "0d0b1a")
                box(0.32, 0.54, 0.22, 0.66, "55346d", 4)
                box(0.60, 0.54, 0.22, 0.66, "55346d", 4)
                box(0.39, 0.56, 0.06, 0.14, gold, 999)
                box(0.53, 0.56, 0.06, 0.14, gold, 999)
                box(0.40, 0.42, 0.07, 0.11, "ff3820", 999)
                box(0.52, 0.42, 0.07, 0.11, "ff3820", 999)
                badgePill("!", 0.78, 0.30, 0.22, 0.32, "ff4558", white)
            elseif iconId == "lever" then
                box(0.26, 0.72, 0.24, 0.24, "42425e", 5, 0, "0d0b1a")
                box(0.30, 0.48, 0.08, 0.42, "cfd6e6", 4, 24)
                box(0.36, 0.30, 0.16, 0.24, "ff3b5c", 999, 0, "0d0b1a")
                box(0.66, 0.56, 0.34, 0.60, "17535a", 6, 0, mint)
                badgePill("▶", 0.72, 0.60, 0.26, 0.30, mint, ink)
            elseif iconId == "door02" then
                miniDoor(0.44, 0.52, 0.38, 0.78, "8c4dff", "02")
                badgePill("♠", 0.75, 0.34, 0.26, 0.34, "d1b0ff", ink)
            elseif iconId == "star_timer" then
                local st = badgePill("★", 0.40, 0.50, 0.42, 0.66, gold, "6e3d00")
                st.Rotation = -8
                badgePill("!", 0.74, 0.64, 0.28, 0.38, "ff5c6c", white)
            elseif iconId == "dodge" then
                box(0.24, 0.70, 0.22, 0.14, "4be8ff", 999, -24)
                box(0.38, 0.52, 0.22, 0.14, "4be8ff", 999, 24)
                box(0.52, 0.36, 0.22, 0.14, "4be8ff", 999, -24)
                box(0.76, 0.54, 0.28, 0.42, "5a228c", 999, 0, "ff5c6c")
                box(0.71, 0.50, 0.06, 0.10, "ffef96", 999)
                box(0.81, 0.50, 0.06, 0.10, "ffef96", 999)
            elseif iconId == "crown_coins" then
                box(0.50, 0.36, 0.46, 0.32, gold, 6, 0, "915600")
                badgePill("★", 0.50, 0.34, 0.40, 0.44, gold, "6e3d00")
                box(0.34, 0.72, 0.22, 0.30, "ffbe2e", 999, 0, "915600")
                box(0.50, 0.76, 0.22, 0.30, gold, 999, 0, "915600")
                box(0.66, 0.72, 0.22, 0.30, "ffbe2e", 999, 0, "915600")
            elseif iconId == "door07" then
                miniDoor(0.42, 0.52, 0.38, 0.78, "1ea8e8", "07")
                box(0.74, 0.32, 0.14, 0.22, "ff9f1c", 999, 0, "0d0b1a")
                box(0.74, 0.54, 0.14, 0.22, "4be8ff", 999, 0, "0d0b1a")
                box(0.74, 0.76, 0.14, 0.22, "ff69b4", 999, 0, "0d0b1a")
            elseif iconId == "lights_seals" then
                local gen = box(0.34, 0.50, 0.34, 0.58, "165c7d", 8, 0, "4be8ff")
                txt(gen, "★", 0.12, 0.12, 0.76, 0.76, "72fff0")
                badgePill("×4", 0.46, 0.26, 0.24, 0.28, "4be8ff", ink)
                local ring = box(0.70, 0.60, 0.32, 0.48, "1b1936", 999, 0, "ff66c4")
                new("UIStroke", ring, { Color = rgb("ff66c4"), Thickness = 4 })
                badgePill("×3", 0.76, 0.30, 0.24, 0.28, "ff66c4", ink)
            elseif iconId == "keys_qf" then
                badgePill("Q", 0.30, 0.56, 0.30, 0.52, "4be8ff", ink)
                badgePill("F", 0.64, 0.56, 0.30, 0.52, gold, ink)
                badgePill("×7", 0.80, 0.26, 0.24, 0.28, "ff9f1c", ink)
            elseif iconId == "blue_escape" then
                box(0.36, 0.54, 0.38, 0.68, "104b69", 6, 0, "4be8ff")
                box(0.36, 0.54, 0.22, 0.46, "0c2a3d", 4)
                box(0.54, 0.34, 0.20, 0.28, "ff385c", 999, 0, "0d0b1a")
                box(0.54, 0.34, 0.08, 0.12, "ffef96", 999)
                badgePill("▶", 0.72, 0.66, 0.30, 0.34, mint, ink)
            else
                badgePill("?", 0.50, 0.50, 0.42, 0.64, col, ink)
            end
        end
        local tabButtons, ruleCards = {}, {}
        local tabBar = frame(rules, 0.04, 0.128, 0.92, 0.072, ink, 1)
        tabBar.Name = "PestanasReglas"
        local cardGrid = frame(rules, 0.04, 0.22, 0.92, 0.525, ink, 1)
        cardGrid.Name = "CuadriculaReglas"
        local cardPositions = {
            { 0, 0 },
            { 0.52, 0 },
            { 0, 0.525 },
            { 0.52, 0.525 },
        }
        for k = 1, 4 do
            local pos = cardPositions[k]
            local card = round(frame(cardGrid, pos[1], pos[2], 0.48, 0.475, "3a2566"), 12)
            card.Name = "Paso" .. k
            local grad = shadeCard(card, "3a2566", "1a1333", 75)
            local stroke = new(
                "UIStroke",
                card,
                { Color = rgb(gold), Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }
            )
            local topBar = round(frame(card, 0.08, 0, 0.84, 0.032, gold), 999)
            local numBadge = round(frame(card, 0.035, 0.06, 0.11, 0.20, gold), 999)
            new("UIAspectRatioConstraint", numBadge, { AspectRatio = 1 })
            local numText = label(numBadge, tostring(k), 0.1, 0.08, 0.8, 0.84, ink, Enum.Font.GothamBlack)
            numText.TextScaled = true
            local canvas = frame(card, 0.5, 0.33, 0.76, 0.56, ink, 1)
            canvas.AnchorPoint = Vector2.new(0.5, 0.5)
            canvas.Name = "Ilustracion"
            new("UIAspectRatioConstraint", canvas, { AspectRatio = 1.55 })
            local heading = label(card, "", 0.05, 0.62, 0.90, 0.17, gold, Enum.Font.GothamBlack)
            heading.TextScaled = true
            local body = label(card, "", 0.06, 0.79, 0.88, 0.17, "f4f0ff", Enum.Font.GothamBold)
            body.TextScaled = true
            body.TextWrapped = true
            ruleCards[k] = {
                grad = grad,
                stroke = stroke,
                topBar = topBar,
                numBadge = numBadge,
                canvas = canvas,
                heading = heading,
                body = body,
            }
        end
        local controlsBar = round(frame(rules, 0.04, 0.765, 0.92, 0.086, "211939"), 12)
        controlsBar.Name = "ControlesReglas"
        new(
            "UIStroke",
            controlsBar,
            { Color = rgb("bc88ff"), Thickness = 1.6, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }
        )
        local function renderControls(items)
            for _, ch in controlsBar:GetChildren() do
                if ch:IsA("GuiObject") then
                    ch:Destroy()
                end
            end
            local n = #items
            if n == 0 then
                return
            end
            local gap = 0.02
            local w = (0.96 - (n - 1) * gap) / n
            for i, item in items do
                local chip = frame(controlsBar, 0.02 + (i - 1) * (w + gap), 0.14, w, 0.72, ink, 1)
                local keyW = #item[1] >= 5 and 0.40 or 0.28
                local keyCap = round(frame(chip, 0.02, 0.06, keyW, 0.88, "2c2952"), 8)
                new("UIStroke", keyCap, { Color = rgb(item[3]), Thickness = 1.8 })
                local keyTxt = label(keyCap, item[1], 0.06, 0.10, 0.88, 0.80, item[3], Enum.Font.GothamBlack)
                keyTxt.TextScaled = true
                local lblX = keyW + 0.05
                local lblTxt = left(label(chip, item[2], lblX, 0.14, 0.96 - lblX, 0.72, white, Enum.Font.GothamBlack))
                lblTxt.TextScaled = true
            end
        end
        selectRuleTab = function(idx)
            local tab = RULE_TABS[idx] or RULE_TABS[1]
            for i, btn in tabButtons do
                local active = i == idx
                local acc = RULE_TABS[i].accent
                btn.BackgroundColor3 = rgb(active and "332057" or "211939")
                btn.TextLabel.TextColor3 = rgb(active and acc or white)
                local st = btn:FindFirstChildOfClass("UIStroke")
                if st then
                    st.Color = rgb(active and acc or "574474")
                    st.Thickness = active and 3 or 1.2
                end
                local line = btn:FindFirstChild("Line")
                if line then
                    line.Visible = active
                end
            end
            for k, step in tab.steps do
                local card = ruleCards[k]
                if card.grad then
                    card.grad.Color = ColorSequence.new(rgb(step[1]):Lerp(rgb("251839"), 0.50), rgb("1b1433"))
                end
                card.stroke.Color = rgb(step[1])
                card.topBar.BackgroundColor3 = rgb(step[1])
                card.numBadge.BackgroundColor3 = rgb(step[1])
                card.heading.TextColor3 = rgb(step[1])
                I.bind(card.heading, step[2])
                I.bind(card.body, step[3])
                drawIllustration(card.canvas, step[4], step[1])
            end
            if tab.controls then
                renderControls(tab.controls)
            end
        end
        local tabW = 0.238
        local tabGap = (1 - tabW * #RULE_TABS) / (#RULE_TABS - 1)
        for i, tab in RULE_TABS do
            local b = button(tabBar, tab.label, (i - 1) * (tabW + tabGap), 0, tabW, 1, "211939", white)
            b.Name = "TabReglas" .. i
            round(b, 10)
            new(
                "UIStroke",
                b,
                { Color = rgb("574474"), Thickness = 1.2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }
            )
            b.TextLabel.Size = u(0.92, 0.62)
            b.TextLabel.Position = u(0.04, 0.14)
            local stripe = round(frame(b, 0.20, 0.88, 0.60, 0.08, tab.accent), 4)
            stripe.Name = "Line"
            tabButtons[i] = b
            b.Activated:Connect(function()
                selectRuleTab(i)
            end)
        end
        selectRuleTab(1)
        local back = button(rules, "¡ENTENDIDO!", 0.04, 0.872, 0.92, 0.098, gold, ink)
        back.Name = "VolverReglas"
        shadeCard(back, "ffbf43", "e08b1b", 85)
        new("UIStroke", back, { Color = rgb(white), Thickness = 1.8, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
        rulesClose.Activated:Connect(function()
            rules.Visible = false
            if menu.Visible then
                group.Visible = true
            end
        end)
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
                rules.Position = u(0.03, 0.08)
                rules.Size = u(0.94, 0.86)
            else
                local wide = ratio > 1.75
                local w = wide and 0.64 or 0.60
                rules.Size = u(w, 0.86)
                rules.Position = menu.Visible and u(0.04, 0.07) or u((1 - w) * 0.5, 0.07)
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
    local taskLabel =
        label(top, "Elegí una puerta para jugar", 0.028, 0.465, 0.944, 0.401, white, Enum.Font.GothamBold)
    local hint, hintText = shortcut(hud, "PISTA", "Pista", 0.435)
    local helpHud = new("TextButton", hud, {
        Name = "AyudaPlaza",
        Text = "",
        Position = u(0.018, 0.340),
        Size = u(0.136, 0.064),
        BackgroundColor3 = rgb("2a2752"),
        AutoButtonColor = false,
        BorderSizePixel = 0,
    })
    round(helpHud, 999)
    new("UIStroke", helpHud, { Color = rgb("4be8ff"), Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
    local helpHudScale = new("UIScale", helpHud, { Scale = 1 })
    local helpBadge = round(frame(helpHud, 0.05, 0.12, 0.28, 0.76, gold), 999)
    new("UIAspectRatioConstraint", helpBadge, { AspectRatio = 1 })
    local helpQ = label(helpBadge, "?", 0.1, 0.08, 0.8, 0.84, ink, Enum.Font.GothamBlack)
    helpQ.TextScaled = true
    local helpLbl = left(label(helpHud, "AYUDA", 0.35, 0.16, 0.58, 0.68, white, Enum.Font.GothamBlack))
    helpLbl.TextScaled = true
    local helpOver = false
    helpHud.MouseEnter:Connect(function()
        helpOver = true
        tween(helpHudScale, 0.12, { Scale = 1.05 })
    end)
    helpHud.MouseLeave:Connect(function()
        helpOver = false
        tween(helpHudScale, 0.12, { Scale = 1 })
    end)
    helpHud.MouseButton1Down:Connect(function()
        tween(helpHudScale, 0.07, { Scale = 0.94 })
    end)
    helpHud.MouseButton1Up:Connect(function()
        tween(helpHudScale, 0.12, { Scale = helpOver and 1.05 or 1 })
    end)
    helpHud.Activated:Connect(function()
        local tabIdx = 1
        local rr = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
        local houses = workspace:FindFirstChild("Pueblo") and workspace.Pueblo:FindFirstChild("Casas")
        if rr and houses then
            local map = { { "Casa 2", 2 }, { "Casa 3", 3 }, { "Casa 7", 4 } }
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
    local auraGui = new("ScreenGui", p.PlayerGui, {
        Name = "AuraControls",
        DisplayOrder = 95,
        IgnoreGuiInset = true,
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    local topBar = new("Frame", auraGui, {
        Name = "BarraGlobal",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -12, 0, 12),
        Size = UDim2.fromOffset(164, 34),
        BackgroundTransparency = 1,
    })
    local function layoutAuraBar()
        local compact = game:GetService("UserInputService").TouchEnabled or cam.ViewportSize.X < 900
        topBar.Position = UDim2.new(1, -12, 0, compact and 56 or 12)
    end
    cam:GetPropertyChangedSignal("ViewportSize"):Connect(layoutAuraBar)
    layoutAuraBar()
    local inviteBtn = new("TextButton", topBar, {
        Name = "InvitarAmigos",
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromOffset(36, 34),
        BackgroundColor3 = rgb(ink),
        BackgroundTransparency = 0.16,
        Text = "👥",
        TextColor3 = rgb(white),
        Font = Enum.Font.GothamBlack,
        TextSize = 17,
        BorderSizePixel = 0,
        AutoButtonColor = true,
    })
    inviteBtn:SetAttribute("NoAutoI18n", true)
    round(inviteBtn, 10)
    new("UIStroke", inviteBtn, {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Thickness = 1.6,
        Color = rgb("4be8ff"),
        Transparency = 0.25,
    })
    inviteBtn.Activated:Connect(function()
        pcall(function()
            game:GetService("SocialService"):PromptGameInvite(p)
        end)
        if playUiSound then
            playUiSound(1.26)
        end
    end)
    local mute = new("TextButton", topBar, {
        Name = "Musica",
        Position = UDim2.fromOffset(42, 0),
        Size = UDim2.fromOffset(36, 34),
        BackgroundColor3 = rgb(ink),
        BackgroundTransparency = 0.16,
        Text = "🔊",
        TextColor3 = rgb(white),
        Font = Enum.Font.GothamBlack,
        TextSize = 17,
        BorderSizePixel = 0,
        AutoButtonColor = true,
    })
    round(mute, 10)
    local muteStroke = new("UIStroke", mute, {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Thickness = 1.6,
        Color = rgb(mint),
        Transparency = 0.25,
    })
    local langBtn = new("TextButton", topBar, {
        Name = "Idioma",
        Position = UDim2.fromOffset(84, 0),
        Size = UDim2.fromOffset(80, 34),
        BackgroundColor3 = rgb("26243d"),
        BackgroundTransparency = 0.16,
        Text = "",
        TextColor3 = rgb(white),
        Font = Enum.Font.GothamBlack,
        TextSize = 13,
        BorderSizePixel = 0,
        AutoButtonColor = true,
    })
    langBtn:SetAttribute("NoAutoI18n", true)
    round(langBtn, 10)
    new("UIStroke", langBtn, {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Thickness = 1.6,
        Color = rgb("7982ff"),
        Transparency = 0.25,
    })
    local langText = new("TextLabel", langBtn, {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        TextColor3 = rgb(white),
        Font = Enum.Font.GothamBlack,
        TextSize = 13,
        Text = "",
    })
    local muteText = new("TextLabel", mute, {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Visible = false,
        Text = "",
    })
    -- Visual 3x4 language picker modal (available from any screen/game).
    local langModal = new("Frame", auraGui, {
        Name = "LangModal",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(0.54, 0.56),
        BackgroundColor3 = rgb(ink),
        BackgroundTransparency = 0.04,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 20,
    })
    styleTiendaShell(langModal)
    new("UISizeConstraint", langModal, { MaxSize = Vector2.new(600, 380), MinSize = Vector2.new(280, 220) })
    local langModalScale = new("UIScale", langModal, { Scale = 1 })
    local function auraPadActive()
        local uis = game:GetService("UserInputService")
        local gs = game:GetService("GuiService")
        return gs:IsTenFootInterface()
            or uis.PreferredInput == Enum.PreferredInput.Gamepad
            or (uis.GamepadEnabled and not uis.TouchEnabled)
    end
    local function focusAuraModal(modal, firstBtn)
        local gs = game:GetService("GuiService")
        if modal.Visible then
            if auraPadActive() then
                local target = firstBtn
                if not target then
                    for _, desc in modal:GetDescendants() do
                        if desc:IsA("GuiButton") and desc.Visible then
                            target = desc
                            break
                        end
                    end
                end
                if target then
                    gs.SelectedObject = target
                end
            end
        elseif gs.SelectedObject and gs.SelectedObject:IsDescendantOf(modal) then
            gs.SelectedObject = nil
        end
    end
    local function syncModalScales(list)
        local viewportCam = workspace.CurrentCamera
        if not viewportCam then
            return
        end
        local vp = viewportCam.ViewportSize
        local sc = if vp.X < 760 or vp.Y < 440 then math.clamp(math.min(vp.X / 760, vp.Y / 440), 0.72, 1) else 1
        for _, mScale in list do
            mScale.Scale = sc
        end
    end
    local langTitle = new("TextLabel", langModal, {
        Position = UDim2.fromOffset(18, 14),
        Size = UDim2.new(1, -68, 0, 28),
        BackgroundTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.GothamBlack,
        TextSize = 18,
        TextColor3 = rgb(gold),
        Text = "🌐 " .. T("IDIOMA"),
        ZIndex = 21,
    })
    langTitle:SetAttribute("NoAutoI18n", true)
    local langClose = new("TextButton", langModal, {
        Name = "Cerrar",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -14, 0, 12),
        Size = UDim2.fromOffset(34, 34),
        Font = Enum.Font.GothamBlack,
        TextSize = 20,
        Text = "×",
        BorderSizePixel = 0,
        ZIndex = 21,
    })
    styleTiendaClose(langClose)
    local langGrid = new("Frame", langModal, {
        Position = UDim2.fromOffset(16, 56),
        Size = UDim2.new(1, -32, 1, -72),
        BackgroundTransparency = 1,
        ZIndex = 21,
    })
    langGrid:SetAttribute("NoAutoI18n", true)
    new("UIGridLayout", langGrid, {
        CellSize = UDim2.fromScale(0.313, 0.22),
        CellPadding = UDim2.fromScale(0.03, 0.04),
        SortOrder = Enum.SortOrder.LayoutOrder,
    })
    local langCards = {}
    local function refreshLangCards()
        local currentOpt = I.options and I.options[I.id]
        langText.Text = (if currentOpt then currentOpt.flag else "🌐") .. " " .. I.names[I.id] .. " ▼"
        langTitle.Text = "🌐 " .. T("IDIOMA")
        for i, card in langCards do
            local active = i == I.id
            card.nameLbl.TextColor3 = rgb(if active then "ffffff" else "f4eeff")
            card.chkLbl.Visible = active
            card.grad.Color = ColorSequence.new(
                rgb(if active then "0bbba8" else "382463"),
                rgb(if active then "0e4b49" else "1d1636")
            )
            card.stroke.Color = rgb(if active then mint else "7a66a8")
            card.stroke.Thickness = if active then 2.6 else 1.5
        end
    end
    for i, opt in ipairs(I.options or {}) do
        local cardBtn = new("TextButton", langGrid, {
            Name = "Opt_" .. opt.code,
            LayoutOrder = i,
            BackgroundColor3 = Color3.new(1, 1, 1),
            Text = "",
            Selectable = true,
            AutoButtonColor = false,
            BorderSizePixel = 0,
            ZIndex = 22,
        })
        round(cardBtn, 11)
        local grad = shadeCard(cardBtn, "382463", "1d1636", 75)
        local stroke = new("UIStroke", cardBtn, {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Thickness = 1.5,
            Color = rgb("7a66a8"),
        })
        local flagLbl = new("TextLabel", cardBtn, {
            Position = UDim2.fromScale(0.06, 0.14),
            Size = UDim2.fromScale(0.22, 0.72),
            BackgroundTransparency = 1,
            TextScaled = true,
            Text = opt.flag,
            ZIndex = 23,
        })
        flagLbl:SetAttribute("NoAutoI18n", true)
        local nameLbl = new("TextLabel", cardBtn, {
            Position = UDim2.fromScale(0.29, 0.14),
            Size = UDim2.fromScale(0.66, 0.72),
            BackgroundTransparency = 1,
            TextXAlignment = Enum.TextXAlignment.Left,
            Font = Enum.Font.GothamBlack,
            TextScaled = true,
            TextColor3 = rgb(white),
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = opt.name,
            ZIndex = 23,
        })
        nameLbl:SetAttribute("NoAutoI18n", true)
        new("UITextSizeConstraint", nameLbl, { MaxTextSize = 15, MinTextSize = 9 })
        local chkLbl = new("TextLabel", cardBtn, {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.fromScale(0.95, 0.08),
            Size = UDim2.fromOffset(18, 18),
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamBlack,
            TextSize = 13,
            TextColor3 = rgb(mint),
            Text = "✓",
            Visible = false,
            ZIndex = 24,
        })
        chkLbl:SetAttribute("NoAutoI18n", true)
        langCards[i] = { btn = cardBtn, stroke = stroke, grad = grad, nameLbl = nameLbl, chkLbl = chkLbl }
        cardBtn.Activated:Connect(function()
            I.setLanguage(opt.id, true)
            langModal.Visible = false
            focusAuraModal(langModal)
            if playUiSound then
                playUiSound(1.24)
            end
            if retencion then
                retencion:FireServer("pref", opt.code, p:GetAttribute("MusicaSilenciada") == true)
            end
        end)
    end
    langClose.Activated:Connect(function()
        langModal.Visible = false
        focusAuraModal(langModal)
    end)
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
    local tag = new("BillboardGui", marker, { Size = UDim2.fromOffset(176, 64), AlwaysOnTop = true, Enabled = false })
    local tipPill = round(frame(tag, 0.04, 0.04, 0.92, 0.50, "14122d", 0.10), 999)
    tipPill.Name = "FondoPista"
    new("UIStroke", tipPill, { Color = rgb(mint), Thickness = 1.8, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
    local tipObj = label(tipPill, "", 0.06, 0.10, 0.88, 0.80, gold, Enum.Font.GothamBlack)
    tipObj.Name = "ObjetoPista"
    tipObj:SetAttribute("NoAutoI18n", true)
    local tip = label(tag, "▼", 0, 0.52, 1, 0.48, mint, Enum.Font.GothamBlack)
    new("UIStroke", tip, { Thickness = 2, Color = rgb(ink) })
    local markerAtt = new("Attachment", marker, { Name = "RadarDestino" })
    local guideBeam = new("Beam", marker, {
        Name = "HazRadarVIP",
        Attachment1 = markerAtt,
        FaceCamera = true,
        Width0 = 0.26,
        Width1 = 0.50,
        LightEmission = 1,
        LightInfluence = 0,
        Segments = 14,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, rgb("ffe874")),
            ColorSequenceKeypoint.new(1, rgb(mint)),
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.55),
            NumberSequenceKeypoint.new(0.18, 0.12),
            NumberSequenceKeypoint.new(0.85, 0.18),
            NumberSequenceKeypoint.new(1, 0.65),
        }),
        Enabled = false,
    })
    local guideUntil = 0
    local guideCooldownUntil = 0
    hintText:SetAttribute("NoAutoI18n", true)
    hint.Activated:Connect(function()
        local nowT = os.clock()
        if p:GetAttribute("Pase") and nowT >= guideCooldownUntil then
            guideUntil = nowT + 10
            guideCooldownUntil = guideUntil + 4
        end
    end)
    local function menuControls()
        refreshLangCards()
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
    refreshLangCards()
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
    p:SetAttribute("MusicaSilenciada", false)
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
        mute.Text = muted and "🔇" or "🔊"
        muteStroke.Color = rgb(muted and "ff5c7c" or mint)
        muteText.Text = T(muted and "SIN MÚSICA" or "MÚSICA  ♪")
    end
    mute.Activated:Connect(function()
        muted = not muted
        p:SetAttribute("MusicaSilenciada", muted)
        music()
        if retencion then
            local curOpt = I.options[I.id]
            retencion:FireServer("pref", curOpt and curOpt.code or nil, muted)
        end
    end)
    local function ding(a, speed)
        a:Stop()
        a.TimePosition = 0
        a.PlaybackSpeed = speed
        a:Play()
    end
    playUiSound = function(speed)
        if not muted then
            ding(bell, speed or 1.2)
        end
    end
    local function applySavedPrefs()
        local savedLang = p:GetAttribute("Idioma")
        if type(savedLang) == "string" then
            for idx, opt in I.options do
                if opt.code == savedLang and I.id ~= idx then
                    I.setLanguage(idx, true)
                    break
                end
            end
        end
        local savedMute = p:GetAttribute("MusicaSilenciada")
        if type(savedMute) == "boolean" and savedMute ~= muted then
            muted = savedMute
            music()
        end
    end
    if p:GetAttribute("Perfil") then
        applySavedPrefs()
    end
    p:GetAttributeChangedSignal("Perfil"):Connect(function()
        if p:GetAttribute("Perfil") then
            applySavedPrefs()
        end
    end)
    local function onLangUpdated()
        refreshLangCards()
        music()
        for _, m in workspace.Pueblo.Casas:GetChildren() do
            if m.Entrada:FindFirstChild("Acceder") then
                translate(m.Entrada.Acceder)
            end
        end
    end
    I.onChanged(onLangUpdated)
    langBtn.Activated:Connect(function()
        langModal.Visible = not langModal.Visible
        if langModal.Visible then
            refreshLangCards()
        end
        focusAuraModal(langModal, langClose)
    end)
    game:GetService("UserInputService").InputBegan:Connect(function(k, used)
        if not langModal.Visible then
            return
        end
        if (k.KeyCode == Enum.KeyCode.Backspace or k.KeyCode == Enum.KeyCode.ButtonB) and not used then
            langModal.Visible = false
        elseif k.UserInputType == Enum.UserInputType.MouseButton1 or k.UserInputType == Enum.UserInputType.Touch then
            local pos = k.Position
            local ap, as = langModal.AbsolutePosition, langModal.AbsoluteSize
            local inside = pos.X >= ap.X and pos.X <= ap.X + as.X and pos.Y >= ap.Y and pos.Y <= ap.Y + as.Y
            local bp, bs = langBtn.AbsolutePosition, langBtn.AbsoluteSize
            local onBtn = pos.X >= bp.X and pos.X <= bp.X + bs.X and pos.Y >= bp.Y and pos.Y <= bp.Y + bs.Y
            if not inside and not onBtn then
                langModal.Visible = false
            end
        end
    end)
    game:GetService("GuiService").MenuOpened:Connect(function()
        langModal.Visible = false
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
        guideCooldownUntil = 0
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
            for _, track in { box, tension, dark } do
                tween(track, 0.17, { Volume = 0.04 })
            end
        else
            hud.Visible = p:GetAttribute("Activo") == true and not p:GetAttribute("Fuera")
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
            if rules.Visible then
                return rules, rules.VolverReglas
            end
            if menu.Visible then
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
        local function closeOpenModal(fromConsole)
            if rules.Visible then
                rules.Visible = false
                if menu.Visible then
                    menu.Portada.Visible = true
                end
                return true
            elseif panel.Visible then
                panel.Visible = false
                return true
            elseif voices.Visible then
                voices.Visible = false
                return true
            elseif fromConsole and hud.Salir.Visible then
                state.Salir:FireServer()
                return true
            end
            return false
        end
        gui.MenuOpened:Connect(function()
            closeOpenModal(false)
        end)
        input.InputBegan:Connect(function(key, used)
            if input:GetFocusedTextBox() then
                return
            end
            if key.KeyCode == Enum.KeyCode.Escape or (key.KeyCode == Enum.KeyCode.Backspace and not used) then
                closeOpenModal(false)
                return
            end
            if
                key.UserInputType == Enum.UserInputType.MouseButton1
                or key.UserInputType == Enum.UserInputType.Touch
            then
                local modal = (rules.Visible and rules) or (panel.Visible and panel) or (voices.Visible and voices)
                if modal then
                    local pos = key.Position
                    local ap, as = modal.AbsolutePosition, modal.AbsoluteSize
                    local inside = pos.X >= ap.X and pos.X <= ap.X + as.X and pos.Y >= ap.Y and pos.Y <= ap.Y + as.Y
                    if not inside then
                        for _, hit in p.PlayerGui:GetGuiObjectsAtPosition(pos.X, pos.Y) do
                            if hit == modal or hit:IsDescendantOf(modal) or hit:IsA("GuiButton") then
                                inside = true
                                break
                            end
                        end
                    end
                    if not inside then
                        closeOpenModal(false)
                    end
                end
                return
            end
            if not pad() or gui.MenuIsOpen then
                return
            end
            if key.KeyCode == Enum.KeyCode.ButtonB then
                if not closeOpenModal(true) then
                    gui.SelectedObject = nil
                end
                return
            end
            local obj = gui.SelectedObject
            if obj and not obj:IsDescendantOf(screen) then
                return
            end
            local w = window()
            if key.KeyCode == Enum.KeyCode.ButtonA and w == menu and (not obj or obj == play) and not used then
                accept = key
            elseif key.KeyCode == Enum.KeyCode.DPadUp and not w and not obj and visible(shop) then
                gui.SelectedObject = shop
            end
        end)
        local function arrange()
            local gap = hint.Visible and 0 or -0.105
            shop.Position = u(0.904, 0.579 + gap)
            prizes.Position = u(0.904, 0.683 + gap)
            local tags = hud:FindFirstChild("Tags")
            if tags then
                tags.Position = u(0.904, 0.787 + gap)
                prizes.NextSelectionDown = tags
                tags.NextSelectionUp = prizes
            else
                prizes.NextSelectionDown = nil
            end
            prompt.Position = u(0.828, 0.746 + gap)
            shop.NextSelectionUp = hint.Visible and hint or nil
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
        { house = "Casa 3", title = "03 • LA PUERTA ROJA", tip = "Encontrá 3 llaves y escapá del Cosechador" },
        { house = "Casa 2", title = "02 • JUEGOS DE CEREDY", tip = "Superá los minijuegos en la arena violeta" },
        {
            house = "Casa 7",
            title = "07 • CIUDAD • APAGÓN",
            tip = "Elegí rol, encendé 4 luces y escapá de El Vigía",
        },
    }
    local PLAZA_SHOPS = {
        {
            name = "RULETA",
            title = "RULETA GRATIS",
            tip = "Tocá [E] para girar la ruleta y ganar skins",
        },
        {
            name = "DISFRACES",
            title = "TIENDA DE DISFRACES",
            tip = "Tocá [E] para comprar skins con monedas",
        },
        {
            name = "HUEVOS Y COFRES",
            title = "HUEVOS Y COFRES",
            tip = "Tocá [E] para abrir mascotas y alas",
        },
        {
            name = "PASE DE BATALLA",
            title = "PASE DE BATALLA",
            tip = "Tocá [E] para ver tus premios y XP",
        },
    }
    -- Retention UI: REGALOS button with red badge + modal (Playtime / Quests+Daily / Codes).
    local regalosHud = new("TextButton", hud, {
        Name = "RegalosPlaza",
        Text = "",
        Position = u(0.018, 0.432),
        Size = u(0.136, 0.064),
        BackgroundColor3 = rgb("2b2350"),
        AutoButtonColor = false,
        BorderSizePixel = 0,
    })
    round(regalosHud, 999)
    new("UIStroke", regalosHud, { Color = rgb(gold), Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
    local regalosBadge = round(frame(regalosHud, 0.05, 0.12, 0.28, 0.76, "ff62a5"), 999)
    new("UIAspectRatioConstraint", regalosBadge, { AspectRatio = 1 })
    local regalosIcon = label(regalosBadge, "🎁", 0.08, 0.06, 0.84, 0.88, white, Enum.Font.GothamBlack)
    regalosIcon.TextScaled = true
    local regalosLbl = left(label(regalosHud, T("REGALOS"), 0.35, 0.16, 0.58, 0.68, white, Enum.Font.GothamBlack))
    regalosLbl.TextScaled = true
    I.bind(regalosLbl, "REGALOS")
    local regalosDot = round(frame(regalosHud, 0.96, 0.04, 0.11, 0.30, "ff3b5c"), 999)
    regalosDot.AnchorPoint = Vector2.new(0.5, 0.5)
    regalosDot.Name = "PuntoRegalos"
    new("UIAspectRatioConstraint", regalosDot, { AspectRatio = 1 })
    new("UIStroke", regalosDot, { Color = rgb(white), Thickness = 1.4 })
    regalosDot.Visible = false

    local regalosModal = new("Frame", auraGui, {
        Name = "RegalosModal",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(0.64, 0.72),
        BackgroundColor3 = rgb(ink),
        BackgroundTransparency = 0.03,
        Visible = false,
        ZIndex = 45,
    })
    styleTiendaShell(regalosModal)
    new("UISizeConstraint", regalosModal, { MaxSize = Vector2.new(740, 490), MinSize = Vector2.new(300, 240) })
    local regalosModalScale = new("UIScale", regalosModal, { Scale = 1 })
    local rgHeader = new("Frame", regalosModal, {
        Position = UDim2.fromScale(0.03, 0.025),
        Size = UDim2.fromScale(0.94, 0.10),
        BackgroundTransparency = 1,
        ZIndex = 46,
    })
    local rgTitle = new("TextLabel", rgHeader, {
        Position = UDim2.fromScale(0, 0.08),
        Size = UDim2.fromScale(0.28, 0.84),
        BackgroundTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.GothamBlack,
        TextScaled = true,
        TextColor3 = rgb(gold),
        Text = "🎁 " .. T("REGALOS"),
        ZIndex = 47,
    })
    local rgClose = new("TextButton", rgHeader, {
        Name = "CerrarRegalos",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.fromScale(1, 0.5),
        Size = UDim2.fromScale(0.075, 0.84),
        Font = Enum.Font.GothamBlack,
        TextSize = 20,
        Text = "×",
        BorderSizePixel = 0,
        ZIndex = 47,
    })
    new("UIAspectRatioConstraint", rgClose, { AspectRatio = 1 })
    styleTiendaClose(rgClose)
    local rgTabs = {}
    local rgTabDots = {}
    local rgPages = {}
    local rgActiveTab = 1
    local rgTabNames = { "TIEMPO", "MISIONES" }
    local rgTabAccents = { "ffbf43", "58e4ff" }
    local rgTabIcons = { "⏱ ", "🎯 " }
    local function setRgTab(idx)
        idx = math.clamp(idx, 1, #rgTabNames)
        rgActiveTab = idx
        for i, b in rgTabs do
            local on = i == idx
            local acc = rgTabAccents[i]
            b.BackgroundColor3 = rgb(on and "332057" or "211939")
            b.TextColor3 = rgb(on and acc or white)
            local st = b:FindFirstChildOfClass("UIStroke")
            if st then
                st.Color = rgb(on and acc or "574474")
                st.Thickness = on and 2.8 or 1.3
            end
            local line = b:FindFirstChild("Line")
            if line then
                line.Visible = on
            end
        end
        for i, pgFrame in rgPages do
            pgFrame.Visible = i == idx
        end
    end
    for i, key in rgTabNames do
        local tb = new("TextButton", rgHeader, {
            Name = "TabRegalos" .. i,
            Position = UDim2.fromScale(0.30 + (i - 1) * 0.28, 0.09),
            Size = UDim2.fromScale(0.265, 0.82),
            BackgroundColor3 = rgb("211939"),
            TextColor3 = rgb(white),
            Font = Enum.Font.GothamBlack,
            TextScaled = true,
            Text = rgTabIcons[i] .. T(key),
            BorderSizePixel = 0,
            ZIndex = 47,
        })
        round(tb, 10)
        new("UIPadding", tb, {
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 3),
            PaddingBottom = UDim.new(0, 10),
        })
        new("UIStroke", tb, { Color = rgb("574474"), Thickness = 1.3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
        local stripe = round(frame(tb, 0.18, 1.0, 0.64, 0.10, rgTabAccents[i]), 4)
        stripe.Name = "Line"
        stripe.ZIndex = 48
        local dot = round(frame(tb, 0.96, 0.12, 0.08, 0.28, "ff3b5c"), 999)
        dot.AnchorPoint = Vector2.new(0.5, 0.5)
        dot.ZIndex = 49
        dot.Visible = false
        new("UIAspectRatioConstraint", dot, { AspectRatio = 1 })
        new("UIStroke", dot, { Color = rgb(white), Thickness = 1.2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
        rgTabDots[i] = dot
        rgTabs[i] = tb
        tb.Activated:Connect(function()
            setRgTab(i)
            playUiSound(1.25)
        end)
        local pgFrame = new("Frame", regalosModal, {
            Name = "PaginaRegalos" .. i,
            Position = UDim2.fromScale(0.03, 0.145),
            Size = UDim2.fromScale(0.94, 0.825),
            BackgroundTransparency = 1,
            Visible = i == 1,
            ZIndex = 46,
        })
        rgPages[i] = pgFrame
    end
    -- Tab 1: Playtime Rewards (2x2 visual medallion cards + live progress bars)
    local PT_TIERS = {
        { secs = 180, label = "3m", monedas = 15, xp = 20, giros = 0 },
        { secs = 480, label = "8m", monedas = 25, xp = 35, giros = 0 },
        { secs = 900, label = "15m", monedas = 40, xp = 0, giros = 1 },
        { secs = 1500, label = "25m", monedas = 65, xp = 0, giros = 1 },
    }
    local function formatPlaytimeRew(def, mult)
        local coins = math.floor(def.monedas * mult)
        local parts = { "+" .. coins .. " ◆" }
        if def.xp > 0 then
            table.insert(parts, "+" .. math.floor(def.xp * mult) .. " XP")
        end
        if def.giros > 0 then
            table.insert(parts, "+" .. def.giros .. " 🎡")
        end
        return table.concat(parts, "  ")
    end
    local ptBanner = new("TextLabel", rgPages[1], {
        Name = "CicloBanner",
        Position = UDim2.fromScale(0, 0),
        Size = UDim2.fromScale(1, 0.105),
        BackgroundColor3 = rgb("211939"),
        TextColor3 = rgb(gold),
        Font = Enum.Font.GothamBlack,
        TextScaled = true,
        Text = T("CICLO %s • 4/4 = ¡RENUEVA + BONUS!", 1),
        BorderSizePixel = 0,
        ZIndex = 46,
    })
    round(ptBanner, 999)
    new("UIPadding", ptBanner, {
        PaddingLeft = UDim.new(0, 14),
        PaddingRight = UDim.new(0, 14),
        PaddingTop = UDim.new(0, 4),
        PaddingBottom = UDim.new(0, 4),
    })
    new("UIStroke", ptBanner, { Color = rgb("ffbf43"), Thickness = 1.6, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
    local ptGridFrame = new("Frame", rgPages[1], {
        Position = UDim2.fromScale(0, 0.135),
        Size = UDim2.fromScale(1, 0.865),
        BackgroundTransparency = 1,
        ZIndex = 45,
    })
    local ptCards = {}
    local ptAccents = { "ff714c", "8549f8", "278fd9", "0bbba8" }
    local ptIcons = { "🎁", "⚡", "🎡", "👑" }
    new("UIGridLayout", ptGridFrame, {
        CellSize = UDim2.fromScale(0.485, 0.465),
        CellPadding = UDim2.fromScale(0.03, 0.07),
        SortOrder = Enum.SortOrder.LayoutOrder,
    })
    for i, def in PT_TIERS do
        local c = new("Frame", ptGridFrame, {
            LayoutOrder = i,
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
            ZIndex = 46,
        })
        round(c, 14)
        shadeCard(c, ptAccents[i], "211638", 68)
        local cStroke = new(
            "UIStroke",
            c,
            { Color = rgb("b395e3"), Thickness = 2.0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }
        )
        local med = new("Frame", c, {
            Position = UDim2.fromScale(0.055, 0.09),
            Size = UDim2.fromScale(0.21, 0.38),
            BackgroundColor3 = rgb("161029"),
            BorderSizePixel = 0,
            ZIndex = 47,
        })
        new("UIAspectRatioConstraint", med, { AspectRatio = 1 })
        round(med, 999)
        new("UIStroke", med, {
            Color = rgb(ptAccents[i]),
            Thickness = 2.0,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        })
        local ico = label(med, ptIcons[i], 0.1, 0.08, 0.8, 0.84, white, Enum.Font.GothamBlack)
        ico.TextScaled = true
        ico.ZIndex = 48
        local timePill = new("TextLabel", c, {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.fromScale(0.945, 0.075),
            Size = UDim2.fromScale(0.32, 0.20),
            BackgroundColor3 = rgb("141028"),
            BackgroundTransparency = 0.12,
            TextColor3 = rgb(white),
            Font = Enum.Font.GothamBlack,
            TextScaled = true,
            Text = "⏱ " .. def.label,
            BorderSizePixel = 0,
            ZIndex = 47,
        })
        round(timePill, 999)
        new("UIStroke", timePill, {
            Color = rgb(ptAccents[i]),
            Thickness = 1.3,
            Transparency = 0.25,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        })
        local rLbl = left(label(c, formatPlaytimeRew(def, 1), 0.28, 0.31, 0.66, 0.22, gold, Enum.Font.GothamBlack))
        rLbl.TextScaled = true
        rLbl.ZIndex = 47
        local ptBarBg = round(frame(c, 0.06, 0.56, 0.88, 0.085, ink, 0.12), 999)
        ptBarBg.ZIndex = 47
        local ptBarFill = round(frame(ptBarBg, 0, 0, 0, 1, ptAccents[i]), 999)
        ptBarFill.ZIndex = 48
        local btn = new("TextButton", c, {
            Position = UDim2.fromScale(0.06, 0.685),
            Size = UDim2.fromScale(0.88, 0.235),
            BackgroundColor3 = rgb(ink),
            BackgroundTransparency = 0.08,
            TextColor3 = rgb(white),
            Font = Enum.Font.GothamBlack,
            TextScaled = true,
            Text = def.label,
            Selectable = true,
            BorderSizePixel = 0,
            ZIndex = 47,
        })
        round(btn, 999)
        new("UIPadding", btn, {
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 3),
            PaddingBottom = UDim.new(0, 3),
        })
        btn.Activated:Connect(function()
            if retencion then
                retencion:FireServer("playtime", i)
                playUiSound(1.45)
            end
        end)
        ptCards[i] = { stroke = cStroke, btn = btn, rLbl = rLbl, fill = ptBarFill, def = def }
    end
    -- Tab 2: Hero Daily Streak + 3 Visual Quest Cards
    local dailyCard = new("Frame", rgPages[2], {
        Position = UDim2.fromScale(0, 0),
        Size = UDim2.fromScale(1, 0.27),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        ZIndex = 46,
    })
    round(dailyCard, 14)
    shadeCard(dailyCard, "7b3fe4", "211638", 68)
    new(
        "UIStroke",
        dailyCard,
        { Color = rgb("ffcd4d"), Thickness = 2.2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }
    )
    local dailyMed = new("Frame", dailyCard, {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.fromScale(0.025, 0.5),
        Size = UDim2.fromScale(0.11, 0.68),
        BackgroundColor3 = rgb("161029"),
        BorderSizePixel = 0,
        ZIndex = 47,
    })
    new("UIAspectRatioConstraint", dailyMed, { AspectRatio = 1 })
    round(dailyMed, 999)
    new("UIStroke", dailyMed, {
        Color = rgb(gold),
        Thickness = 2.2,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    })
    local dailyIco = label(dailyMed, "🔥", 0.1, 0.08, 0.8, 0.84, white, Enum.Font.GothamBlack)
    dailyIco.TextScaled = true
    dailyIco.ZIndex = 48
    local dailyTitle = left(label(dailyCard, T("RACHA DIARIA"), 0.14, 0.14, 0.29, 0.34, gold, Enum.Font.GothamBlack))
    dailyTitle.TextScaled = true
    dailyTitle.ZIndex = 47
    local dailySub = left(label(dailyCard, T("DÍA %s", 1), 0.14, 0.53, 0.52, 0.30, white, Enum.Font.GothamBold))
    dailySub.TextScaled = true
    dailySub.ZIndex = 47
    local streakMissionsPill = round(frame(dailyCard, 0.44, 0.13, 0.24, 0.34, "ff6a2b", 0.08), 999)
    streakMissionsPill.Name = "RachaMisiones"
    streakMissionsPill.Visible = false
    streakMissionsPill.ZIndex = 47
    new(
        "UIStroke",
        streakMissionsPill,
        { Color = rgb("ffd86b"), Thickness = 1.4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }
    )
    local streakMissionsLbl = label(streakMissionsPill, "", 0.06, 0.08, 0.88, 0.84, white, Enum.Font.GothamBlack)
    streakMissionsLbl.TextScaled = true
    streakMissionsLbl.ZIndex = 48
    local dailyBtn = new("TextButton", dailyCard, {
        Name = "ReclamarDiario",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.fromScale(0.97, 0.5),
        Size = UDim2.fromScale(0.26, 0.56),
        BackgroundColor3 = rgb(mint),
        TextColor3 = rgb(ink),
        Font = Enum.Font.GothamBlack,
        TextScaled = true,
        Text = T("RECLAMAR"),
        Selectable = true,
        BorderSizePixel = 0,
        ZIndex = 47,
    })
    round(dailyBtn, 999)
    new("UIPadding", dailyBtn, {
        PaddingLeft = UDim.new(0, 8),
        PaddingRight = UDim.new(0, 8),
        PaddingTop = UDim.new(0, 4),
        PaddingBottom = UDim.new(0, 4),
    })
    dailyBtn.Activated:Connect(function()
        if retencion then
            retencion:FireServer("daily")
            playUiSound(1.45)
        end
    end)
    local QUEST_TIER_UI = {
        [1] = {
            { key = "Escapa 1 vez", goal = 1, rew = "+25 ◆" },
            { key = "%s esquives, llaves o luces", goal = 4, rew = "+20 ◆" },
            { key = "Gana %s monedas jugando", goal = 60, rew = "+30 ◆ +1 🎡" },
        },
        [2] = {
            { key = "Escapa %s veces", goal = 3, rew = "+50 ◆" },
            { key = "%s esquives, llaves o luces", goal = 10, rew = "+45 ◆" },
            { key = "Gana %s monedas jugando", goal = 160, rew = "+65 ◆ +1 🎡" },
        },
        [3] = {
            { key = "Escapa %s veces", goal = 5, rew = "+90 ◆ +1 🎡" },
            { key = "%s esquives, llaves o luces", goal = 20, rew = "+80 ◆" },
            { key = "Gana %s monedas jugando", goal = 320, rew = "+110 ◆ +2 🎡" },
        },
    }
    local qCards = {}
    local qAccents = { "278fd9", "b12a99", "0bbba8" }
    local qIcons = { "🏃", "⚡", "◆" }
    for i, qd in QUEST_TIER_UI[1] do
        local qc = new("Frame", rgPages[2], {
            Position = UDim2.fromScale(0, 0.305 + (i - 1) * 0.235),
            Size = UDim2.fromScale(1, 0.21),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
            ZIndex = 46,
        })
        round(qc, 14)
        shadeCard(qc, qAccents[i], "211638", 68)
        local qStroke = new(
            "UIStroke",
            qc,
            { Color = rgb("b395e3"), Thickness = 1.8, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }
        )
        local qMed = new("Frame", qc, {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.fromScale(0.025, 0.5),
            Size = UDim2.fromScale(0.09, 0.68),
            BackgroundColor3 = rgb("161029"),
            BorderSizePixel = 0,
            ZIndex = 47,
        })
        new("UIAspectRatioConstraint", qMed, { AspectRatio = 1 })
        round(qMed, 999)
        new("UIStroke", qMed, {
            Color = rgb(qAccents[i]),
            Thickness = 1.9,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        })
        local qIco = label(qMed, qIcons[i], 0.1, 0.08, 0.8, 0.84, white, Enum.Font.GothamBlack)
        qIco.TextScaled = true
        qIco.ZIndex = 48
        local qLbl = left(label(qc, T(qd.key, qd.goal), 0.125, 0.14, 0.56, 0.34, white, Enum.Font.GothamBlack))
        qLbl.TextScaled = true
        qLbl.ZIndex = 47
        local barBg = round(frame(qc, 0.125, 0.58, 0.55, 0.24, ink, 0.14), 999)
        barBg.ZIndex = 47
        local barFill = round(frame(barBg, 0, 0, 0, 1, "63ffec"), 999)
        barFill.ZIndex = 48
        local qRewLbl = label(qc, qd.rew, 0.71, 0.09, 0.26, 0.30, gold, Enum.Font.GothamBlack)
        qRewLbl.TextScaled = true
        qRewLbl.ZIndex = 47
        local qBtn = new("TextButton", qc, {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.fromScale(0.97, 0.43),
            Size = UDim2.fromScale(0.26, 0.44),
            BackgroundColor3 = rgb(ink),
            BackgroundTransparency = 0.08,
            TextColor3 = rgb(white),
            Font = Enum.Font.GothamBlack,
            TextScaled = true,
            Text = "0/" .. qd.goal,
            Selectable = true,
            BorderSizePixel = 0,
            ZIndex = 47,
        })
        round(qBtn, 999)
        new("UIPadding", qBtn, {
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 3),
            PaddingBottom = UDim.new(0, 3),
        })
        qBtn.Activated:Connect(function()
            if retencion then
                retencion:FireServer("quest", i)
                playUiSound(1.45)
            end
        end)
        qCards[i] = { lbl = qLbl, fill = barFill, btn = qBtn, rewLbl = qRewLbl, stroke = qStroke, def = qd }
    end

    local function refreshRetentionUi()
        local ptReady = false
        local msReady = false
        local nowSrv = workspace:GetServerTimeNow()
        local joined = p:GetAttribute("SesionInicio") or nowSrv
        local mask = p:GetAttribute("PlaytimeMask") or 0
        local cycle = math.max(1, p:GetAttribute("PlaytimeCiclo") or 1)
        local cycleMult = math.min(2.0, 1 + (cycle - 1) * 0.25)
        local elapsed = math.max(0, nowSrv - joined)
        ptBanner.Text = T("CICLO %s • 4/4 = ¡RENUEVA + BONUS!", cycle)
        for i, pc in ptCards do
            pc.rLbl.Text = formatPlaytimeRew(pc.def, cycleMult)
            local claimed = bit32.band(mask, bit32.lshift(1, i - 1)) ~= 0
            local rem = math.max(0, math.ceil(pc.def.secs - elapsed))
            pc.fill.Size = UDim2.fromScale(if claimed then 1 else math.clamp(elapsed / pc.def.secs, 0, 1), 1)
            if claimed then
                pc.btn.Text = "✓ " .. T("RECLAMADO")
                pc.btn.BackgroundColor3 = rgb("26243d")
                pc.btn.TextColor3 = rgb("9e9ab8")
                pc.stroke.Color = rgb("39365a")
            elseif rem == 0 then
                ptReady = true
                pc.btn.Text = T("RECLAMAR")
                pc.btn.BackgroundColor3 = rgb(mint)
                pc.btn.TextColor3 = rgb(ink)
                pc.stroke.Color = rgb(mint)
            else
                local mm = math.floor(rem / 60)
                local ss = rem % 60
                pc.btn.Text = string.format("%d:%02d", mm, ss)
                pc.btn.BackgroundColor3 = rgb("343154")
                pc.btn.TextColor3 = rgb(white)
                pc.stroke.Color = rgb("433f73")
            end
        end
        local dailyReady = p:GetAttribute("DiarioDisponible") == true
        local dayNum = math.max(1, (p:GetAttribute("RachaDiaria") or 0) + (dailyReady and 1 or 0))
        if dayNum > 7 then
            dayNum = 1
        end
        local qLvl = math.clamp(p:GetAttribute("MisionesNivel") or 1, 1, 3)
        local remDay = 86400 - (math.floor(nowSrv) % 86400)
        dailyTitle.Text = T("RACHA DIARIA")
        dailySub.Text = T("DÍA %s", dayNum)
            .. "  •  "
            .. T("NIVEL %s/3", qLvl)
            .. string.format("  •  ⏱ %02d:%02d", math.floor(remDay / 3600), math.floor((remDay % 3600) / 60))
        if dailyReady then
            msReady = true
            dailyBtn.Text = T("RECLAMAR")
            dailyBtn.BackgroundColor3 = rgb(mint)
            dailyBtn.TextColor3 = rgb(ink)
        else
            dailyBtn.Text = "✓ " .. T("RECLAMADO")
            dailyBtn.BackgroundColor3 = rgb("26243d")
            dailyBtn.TextColor3 = rgb("9e9ab8")
        end
        local tierDefs = QUEST_TIER_UI[qLvl]
        for i, qc in qCards do
            local qDef = tierDefs[i]
            local cur = p:GetAttribute("Mision" .. i) or 0
            local claimed = p:GetAttribute("Mision" .. i .. "Reclamada") == true
            local pct = math.clamp(cur / qDef.goal, 0, 1)
            qc.lbl.Text = if qDef.goal == 1 then T(qDef.key) else T(qDef.key, qDef.goal)
            qc.rewLbl.Text = qDef.rew
            qc.fill.Size = UDim2.fromScale(pct, 1)
            if claimed then
                qc.btn.Text = "✓ " .. T("RECLAMADO")
                qc.btn.BackgroundColor3 = rgb("26243d")
                qc.btn.TextColor3 = rgb("9e9ab8")
                qc.stroke.Color = rgb("39365a")
            elseif cur >= qDef.goal then
                msReady = true
                qc.btn.Text = T("RECLAMAR")
                qc.btn.BackgroundColor3 = rgb(mint)
                qc.btn.TextColor3 = rgb(ink)
                qc.stroke.Color = rgb(mint)
            else
                qc.btn.Text = cur .. "/" .. qDef.goal
                qc.btn.BackgroundColor3 = rgb("343154")
                qc.btn.TextColor3 = rgb(white)
                qc.stroke.Color = rgb("433f73")
            end
        end
        rgTitle.Text = "🎁 " .. T("REGALOS")
        for i, key in rgTabNames do
            rgTabs[i].Text = rgTabIcons[i] .. T(key)
        end
        rgTabDots[1].Visible = ptReady
        rgTabDots[2].Visible = msReady
        regalosDot.Visible = ptReady or msReady
        local sr = p:GetAttribute("RachaEscapes") or 0
        streakMissionsPill.Visible = sr >= 2
        if sr >= 2 then
            streakMissionsLbl.Text = T("🔥 Racha: %s (+%s% ◆)", tostring(sr), tostring(math.min(sr - 1, 5) * 10))
        end
    end
    regalosHud.Activated:Connect(function()
        regalosModal.Visible = not regalosModal.Visible
        if regalosModal.Visible then
            setRgTab(rgActiveTab)
            refreshRetentionUi()
            playUiSound(1.22)
        end
        focusAuraModal(regalosModal, rgTabs[rgActiveTab])
    end)

    -- Tags & Statuses button (right under PREMIOS) + shop/equip modal with live Minecraft-style 3-line preview.
    local tagsHud, tagsHudText = shortcut(hud, T("TAGS"), "Tags", 0.749)
    tagsHud.Position = u(0.904, 0.787 + (hint.Visible and 0 or -0.105))
    tagsHud.Visible = false
    I.bind(tagsHudText, "TAGS")

    local tagsModal = new("Frame", auraGui, {
        Name = "TagsModal",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(0.68, 0.78),
        BackgroundColor3 = rgb(ink),
        BackgroundTransparency = 0.03,
        Visible = false,
        ZIndex = 46,
    })
    styleTiendaShell(tagsModal)
    new("UISizeConstraint", tagsModal, { MaxSize = Vector2.new(860, 580), MinSize = Vector2.new(310, 240) })
    local tagsModalScale = new("UIScale", tagsModal, { Scale = 1 })
    local allModalScales = { langModalScale, regalosModalScale, tagsModalScale }
    syncModalScales(allModalScales)
    if workspace.CurrentCamera then
        workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
            syncModalScales(allModalScales)
        end)
    end

    -- Integrated header: Title | Tabs (TAGS / ESTADOS) | Test pill | Close
    local tgHeader = new("Frame", tagsModal, {
        Position = UDim2.fromScale(0.025, 0.022),
        Size = UDim2.fromScale(0.95, 0.095),
        BackgroundTransparency = 1,
        ZIndex = 47,
    })
    local tgTitle = new("TextLabel", tgHeader, {
        Position = UDim2.fromScale(0, 0.08),
        Size = UDim2.fromScale(0.22, 0.84),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBlack,
        TextScaled = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = rgb(gold),
        Text = "🏷️ " .. T("TAGS"),
        ZIndex = 48,
    })
    local tgClose = new("TextButton", tgHeader, {
        Name = "CerrarTags",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.fromScale(1, 0.5),
        Size = UDim2.fromOffset(36, 36),
        Font = Enum.Font.GothamBlack,
        TextSize = 21,
        Text = "×",
        AutoButtonColor = true,
        BorderSizePixel = 0,
        ZIndex = 48,
    })
    styleTiendaClose(tgClose)
    local tgDemoPill = new("TextLabel", tgHeader, {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -46, 0.5, 0),
        Size = UDim2.fromScale(0.18, 0.62),
        BackgroundColor3 = rgb("143d32"),
        BackgroundTransparency = 0.08,
        Font = Enum.Font.GothamBlack,
        TextScaled = true,
        TextColor3 = rgb("7effd4"),
        Text = "✨ " .. T("TEST GRATIS"),
        Visible = catalog.simulacion == true,
        ZIndex = 48,
    })
    round(tgDemoPill, 999)
    new("UIPadding", tgDemoPill, {
        PaddingLeft = UDim.new(0, 8),
        PaddingRight = UDim.new(0, 8),
        PaddingTop = UDim.new(0, 3),
        PaddingBottom = UDim.new(0, 3),
    })
    new(
        "UIStroke",
        tgDemoPill,
        { Color = rgb("5bffb0"), Thickness = 1.4, Transparency = 0.2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }
    )

    local tgActiveTab = 1
    local tgTabBtns = {}

    -- Hero live preview stage with avatar headshot + 3-line Minecraft stack + star-burst equip FX
    local tgPreview = new("Frame", tagsModal, {
        Position = UDim2.fromScale(0.025, 0.135),
        Size = UDim2.fromScale(0.95, 0.215),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 47,
    })
    round(tgPreview, 14)
    shadeCard(tgPreview, "2b1a52", "120f29", 75)
    new(
        "UIStroke",
        tgPreview,
        { Color = rgb("bc88ff"), Thickness = 1.8, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }
    )
    local tgPrevGlow = new("Frame", tgPreview, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(0.7, 1.3),
        BackgroundColor3 = rgb("8c52ff"),
        BackgroundTransparency = 0.88,
        BorderSizePixel = 0,
        ZIndex = 47,
    })
    round(tgPrevGlow, 999)
    local tgAvatarRing = new("Frame", tgPreview, {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.fromScale(0.045, 0.5),
        Size = UDim2.fromScale(0.14, 0.78),
        BackgroundColor3 = rgb("141129"),
        BorderSizePixel = 0,
        ZIndex = 48,
    })
    new("UIAspectRatioConstraint", tgAvatarRing, { AspectRatio = 1 })
    round(tgAvatarRing, 999)
    local tgAvatarStroke = new(
        "UIStroke",
        tgAvatarRing,
        { Color = rgb("5ceeff"), Thickness = 2.4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }
    )
    local tgAvatarImg = new("ImageLabel", tgAvatarRing, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(0.92, 0.92),
        BackgroundTransparency = 1,
        Image = "",
        ZIndex = 49,
    })
    round(tgAvatarImg, 999)
    task.spawn(function()
        local ok, url = pcall(function()
            return game:GetService("Players")
                :GetUserThumbnailAsync(p.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
        end)
        if ok and url and tgAvatarImg.Parent then
            tgAvatarImg.Image = url
        end
    end)

    local tgPrevTagCap = new("TextLabel", tgPreview, {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.fromScale(0.975, 0.08),
        Size = UDim2.fromScale(0.16, 0.20),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBlack,
        TextScaled = true,
        TextXAlignment = Enum.TextXAlignment.Right,
        TextColor3 = rgb("b8a8e8"),
        Text = T("Vista previa"),
        ZIndex = 48,
    })
    local tgUnequipBtn = new("TextButton", tgPreview, {
        Name = "QuitarActivo",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.fromScale(0.975, 0.58),
        Size = UDim2.fromOffset(32, 32),
        BackgroundColor3 = rgb("3b1d36"),
        TextColor3 = rgb("ff8ba3"),
        Font = Enum.Font.GothamBlack,
        TextSize = 18,
        Text = "×",
        Visible = false,
        BorderSizePixel = 0,
        ZIndex = 50,
    })
    round(tgUnequipBtn, 999)
    new(
        "UIStroke",
        tgUnequipBtn,
        { Color = rgb("ff5c7c"), Thickness = 1.6, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }
    )

    local tgPrevStack = new("Frame", tgPreview, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.51, 0.52),
        Size = UDim2.fromScale(0.66, 0.86),
        BackgroundTransparency = 1,
        ZIndex = 48,
    })
    local tgPrevScale = new("UIScale", tgPrevStack, { Scale = 1 })
    new("UIListLayout", tgPrevStack, {
        FillDirection = Enum.FillDirection.Vertical,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 4),
        SortOrder = Enum.SortOrder.LayoutOrder,
    })
    local tgPrevLine1 = new("TextLabel", tgPrevStack, {
        LayoutOrder = 1,
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 26),
        BackgroundColor3 = rgb("382a10"),
        BackgroundTransparency = 0.14,
        Font = Enum.Font.GothamBlack,
        TextSize = 14,
        TextColor3 = rgb("ffd452"),
        Text = "",
        ZIndex = 49,
    })
    round(tgPrevLine1, 7)
    new("UIPadding", tgPrevLine1, { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) })
    local tgPrevLine1Stroke = new("UIStroke", tgPrevLine1, {
        Color = rgb("ffd452"),
        Thickness = 1.6,
        Transparency = 0.15,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    })
    local tgPrevLine2 = new("TextLabel", tgPrevStack, {
        LayoutOrder = 2,
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 28),
        BackgroundColor3 = rgb("1b1836"),
        BackgroundTransparency = 0.08,
        Font = Enum.Font.GothamBlack,
        TextSize = 14,
        TextColor3 = rgb("5ceeff"),
        Text = "NV 1 • EXPLORADOR",
        ZIndex = 49,
    })
    round(tgPrevLine2, 999)
    new("UIPadding", tgPrevLine2, { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) })
    new("UIStroke", tgPrevLine2, {
        Color = rgb("5ceeff"),
        Thickness = 1.6,
        Transparency = 0.15,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    })
    local tgPrevLine3 = new("TextLabel", tgPrevStack, {
        LayoutOrder = 3,
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 22),
        BackgroundColor3 = rgb("0c0b18"),
        BackgroundTransparency = 0.25,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextColor3 = rgb("7effd4"),
        Text = "",
        ZIndex = 49,
    })
    round(tgPrevLine3, 6)
    new("UIPadding", tgPrevLine3, { PaddingLeft = UDim.new(0, 11), PaddingRight = UDim.new(0, 11) })
    new("UIStroke", tgPrevLine3, {
        Color = rgb("4a4475"),
        Thickness = 1.2,
        Transparency = 0.25,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    })

    local function burstPreviewStars(colHex)
        for j = 1, 8 do
            local ang = (j / 8) * math.pi * 2
            local star = new("TextLabel", tgPreview, {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.51, 0.50),
                Size = UDim2.fromOffset(22, 22),
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamBlack,
                TextScaled = true,
                TextColor3 = rgb(if j % 2 == 0 then gold else (colHex or mint)),
                Text = "★",
                Rotation = 0,
                ZIndex = 52,
            })
            tween(star, 0.48, {
                Position = UDim2.fromScale(0.51 + math.cos(ang) * 0.26, 0.50 + math.sin(ang) * 0.42),
                TextTransparency = 1,
                Rotation = 160,
            })
            game:GetService("Debris"):AddItem(star, 0.52)
        end
    end

    -- 0-Scroll 4x2 collectible card grid (all 8 items visible at once!)
    local tgGrid = new("Frame", tagsModal, {
        Name = "CuadriculaTags",
        Position = UDim2.fromScale(0.025, 0.375),
        Size = UDim2.fromScale(0.95, 0.595),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 47,
    })
    new("UIGridLayout", tgGrid, {
        CellPadding = UDim2.fromScale(0.018, 0.055),
        CellSize = UDim2.fromScale(0.236, 0.47),
        SortOrder = Enum.SortOrder.LayoutOrder,
        FillDirectionMaxCells = 4,
    })

    local function tierForPrice(price)
        if price >= 140 then
            return { key = "TOP", col = "ffd452" }
        elseif price >= 75 then
            return { key = "MÍTICO", col = "5bffb0" }
        elseif price >= 45 then
            return { key = "ÉPICO", col = "ff6ee7" }
        end
        return { key = "RARO", col = "5ceeff" }
    end

    local function updateTagsPreview(previewItem, previewIsTag)
        local lvl = 1 + math.floor(math.sqrt(math.max(0, p:GetAttribute("XP") or 0) / 25))
        local stats = p:FindFirstChild("leaderstats")
        local escapes = stats and stats:FindFirstChild("Escapes") and stats.Escapes.Value or 0
        local effective =
            math.max(lvl, if escapes >= 7 then 15 elseif escapes >= 3 then 10 elseif escapes >= 1 then 3 else 1)
        local rIcon, rName = "⭐", "NOVATO"
        if effective >= 15 then
            rIcon, rName = "🔥", "LEYENDA 67"
        elseif effective >= 10 then
            rIcon, rName = "👑", "AURA 67"
        elseif effective >= 6 then
            rIcon, rName = "⚡", "CAZADOR"
        elseif effective >= 3 then
            rIcon, rName = "🧭", "EXPLORADOR"
        end
        tgPrevLine2.Text = T("NV %s", tostring(lvl)) .. "  " .. rIcon .. "  " .. T(rName)
        local tagDef = if previewItem and previewIsTag
            then previewItem
            else TagsCatalog.getTag(p:GetAttribute("TagActivo"))
        if tagDef then
            tgPrevLine1.Visible = true
            tgPrevLine1.Text = tagDef.icon .. " " .. T(tagDef.label)
            tgPrevLine1.TextColor3 = rgb(tagDef.color)
            tgPrevLine1.BackgroundColor3 = rgb(tagDef.bg)
            tgPrevLine1Stroke.Color = rgb(tagDef.color)
            tgAvatarStroke.Color = rgb(tagDef.color)
        else
            tgPrevLine1.Visible = true
            tgPrevLine1.Text = T("Sin tag")
            tgPrevLine1.TextColor3 = rgb("8c90ba")
            tgPrevLine1.BackgroundColor3 = rgb("1e1c33")
            tgPrevLine1Stroke.Color = rgb("393463")
            tgAvatarStroke.Color = rgb("5ceeff")
        end
        local stDef = if previewItem and not previewIsTag
            then previewItem
            else TagsCatalog.getStatus(p:GetAttribute("EstadoActivo"))
        if stDef then
            tgPrevLine3.Visible = true
            tgPrevLine3.Text = stDef.icon .. " " .. T(stDef.label)
            tgPrevLine3.TextColor3 = rgb(stDef.color)
        else
            tgPrevLine3.Visible = true
            tgPrevLine3.Text = T("Sin estado")
            tgPrevLine3.TextColor3 = rgb("8c90ba")
        end
        local activeId = p:GetAttribute(if tgActiveTab == 1 then "TagActivo" else "EstadoActivo") or ""
        tgUnequipBtn.Visible = activeId ~= ""
    end

    local function renderTagsGrid()
        tgTitle.Text = "🏷️ " .. T("TAGS")
        tgPrevTagCap.Text = T("Vista previa")
        tgDemoPill.Text = "✨ " .. T("TEST GRATIS")
        tgTabBtns[1].Text = "🏷️ " .. T("TAGS")
        tgTabBtns[2].Text = "💬 " .. T("ESTADOS")
        local tgAccents = { "ffbf43", "58e4ff" }
        for i = 1, 2 do
            local sel = i == tgActiveTab
            local acc = tgAccents[i]
            tgTabBtns[i].BackgroundColor3 = rgb(sel and "332057" or "211939")
            tgTabBtns[i].TextColor3 = rgb(sel and acc or white)
            local st = tgTabBtns[i]:FindFirstChildOfClass("UIStroke")
            if st then
                st.Color = rgb(sel and acc or "574474")
                st.Thickness = sel and 3 or 1.2
            end
            local line = tgTabBtns[i]:FindFirstChild("Line")
            if line then
                line.Visible = sel
            end
        end
        for _, child in tgGrid:GetChildren() do
            if child:IsA("GuiObject") then
                child:Destroy()
            end
        end
        local isTag = tgActiveTab == 1
        local list = if isTag then TagsCatalog.tags else TagsCatalog.statuses
        local ownedRaw = p:GetAttribute(if isTag then "TagsOwned" else "EstadosOwned") or ""
        local activeId = p:GetAttribute(if isTag then "TagActivo" else "EstadoActivo") or ""
        for idx, item in list do
            local owned = TagsCatalog.hasOwned(ownedRaw, item.id)
            local equipped = owned and activeId == item.id
            local tier = tierForPrice(item.price)
            local card = new("TextButton", tgGrid, {
                Name = "Card_" .. item.id,
                LayoutOrder = idx,
                Text = "",
                AutoButtonColor = false,
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel = 0,
                ZIndex = 48,
            })
            round(card, 13)
            shadeCardColor(card, rgb(item.color):Lerp(rgb("251839"), equipped and 0.28 or 0.52), rgb("1b1332"), 75)
            new("UIStroke", card, {
                Color = rgb(
                    equipped and item.color or (item.price >= 140 and tier.col or (owned and "5bffb0" or "b395e3"))
                ),
                Thickness = equipped and 2.6 or (item.price >= 140 and 2.0 or (owned and 1.8 or 1.5)),
                Transparency = 0.04,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            })
            local cardScale = new("UIScale", card, { Scale = 1 })
            -- Subtle top sheen
            local sheen = round(frame(card, 0.10, 0.03, 0.80, 0.045, "ffffff", 0.78), 999)
            sheen.ZIndex = 49
            -- Micro rarity pill (top-left)
            local rar = new("TextLabel", card, {
                Position = UDim2.fromScale(0.06, 0.07),
                Size = UDim2.fromScale(0.42, 0.13),
                BackgroundColor3 = rgb(ink),
                BackgroundTransparency = 0.22,
                Font = Enum.Font.GothamBlack,
                TextSize = 9,
                TextColor3 = rgb(tier.col),
                Text = T(tier.key),
                ZIndex = 49,
            })
            round(rar, 999)
            new("UIStroke", rar, {
                Color = rgb(tier.col),
                Thickness = 1.0,
                Transparency = 0.35,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            })
            -- Owned checkmark (top-right)
            if owned then
                local chk = new("TextLabel", card, {
                    AnchorPoint = Vector2.new(1, 0),
                    Position = UDim2.fromScale(0.94, 0.065),
                    Size = UDim2.fromScale(0.16, 0.145),
                    BackgroundColor3 = rgb("1bc98e"),
                    Font = Enum.Font.GothamBlack,
                    TextScaled = true,
                    TextColor3 = rgb(ink),
                    Text = "✓",
                    ZIndex = 49,
                })
                new("UIAspectRatioConstraint", chk, { AspectRatio = 1 })
                round(chk, 999)
            end
            -- Huge centered medallion icon
            local med = new("Frame", card, {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.35),
                Size = UDim2.fromScale(0.50, 0.40),
                BackgroundColor3 = rgb("141029"),
                BackgroundTransparency = 0.25,
                BorderSizePixel = 0,
                ZIndex = 49,
            })
            new("UIAspectRatioConstraint", med, { AspectRatio = 1 })
            round(med, 999)
            new("UIStroke", med, {
                Color = rgb(item.color),
                Thickness = 2.1,
                Transparency = 0.08,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            })
            local ico = new("TextLabel", med, {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromScale(0.76, 0.76),
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamBlack,
                TextScaled = true,
                TextColor3 = rgb(white),
                Text = item.icon,
                ZIndex = 50,
            })
            ico.Name = "Icono"
            -- Short bold item label
            local nm = new("TextLabel", card, {
                Position = UDim2.fromScale(0.06, 0.555),
                Size = UDim2.fromScale(0.88, 0.165),
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamBlack,
                TextScaled = true,
                TextColor3 = rgb(equipped and item.color or white),
                Text = T(item.label),
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 49,
            })
            nm.Name = "Nombre"
            -- Compact bottom CTA pill
            local cta = new("TextLabel", card, {
                AnchorPoint = Vector2.new(0.5, 1),
                Position = UDim2.fromScale(0.5, 0.94),
                Size = UDim2.fromScale(0.84, 0.19),
                BackgroundColor3 = rgb(if equipped then ink elseif owned then "1bc98e" else ink),
                BackgroundTransparency = if owned and not equipped then 0 else 0.13,
                Font = Enum.Font.GothamBlack,
                TextScaled = true,
                TextColor3 = rgb(if equipped then mint elseif owned then ink else gold),
                Text = if equipped then T("✓ ACTIVO") elseif owned then T("EQUIPAR") else item.price .. " R$",
                ZIndex = 49,
            })
            round(cta, 999)
            new("UIPadding", cta, {
                PaddingLeft = UDim.new(0, 6),
                PaddingRight = UDim.new(0, 6),
                PaddingTop = UDim.new(0, 2),
                PaddingBottom = UDim.new(0, 2),
            })
            if equipped then
                new(
                    "UIStroke",
                    cta,
                    { Color = rgb(mint), Thickness = 1.3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }
                )
            end
            -- Hover-to-preview + dopamine bounce
            card.MouseEnter:Connect(function()
                tween(cardScale, 0.10, { Scale = 1.05 })
                tween(tgPrevScale, 0.10, { Scale = 1.06 })
                updateTagsPreview(item, isTag)
            end)
            card.MouseLeave:Connect(function()
                tween(cardScale, 0.12, { Scale = 1 })
                tween(tgPrevScale, 0.12, { Scale = 1 })
                updateTagsPreview()
            end)
            card.Activated:Connect(function()
                if not retencion then
                    return
                end
                cardScale.Scale = 0.93
                tween(cardScale, 0.16, { Scale = 1.04 })
                burstPreviewStars(item.color)
                if owned then
                    local nextId = if equipped then "" else item.id
                    retencion:FireServer(if isTag then "tag_equip" else "status_equip", nextId)
                else
                    retencion:FireServer(if isTag then "tag_buy" else "status_buy", item.id)
                end
                playUiSound(equipped and 0.92 or 1.32)
            end)
        end
        updateTagsPreview()
    end

    tgUnequipBtn.Activated:Connect(function()
        if not retencion then
            return
        end
        retencion:FireServer(if tgActiveTab == 1 then "tag_equip" else "status_equip", "")
        playUiSound(0.88)
    end)

    local tgAccentsInit = { "ffbf43", "58e4ff" }
    for i = 1, 2 do
        local tb = new("TextButton", tgHeader, {
            Position = UDim2.fromScale(0.24 + (i - 1) * 0.225, 0.08),
            Size = UDim2.fromScale(0.21, 0.84),
            BackgroundColor3 = rgb(i == 1 and "332057" or "211939"),
            Font = Enum.Font.GothamBlack,
            TextScaled = true,
            TextColor3 = rgb(i == 1 and tgAccentsInit[1] or white),
            Text = if i == 1 then "🏷️ " .. T("TAGS") else "💬 " .. T("ESTADOS"),
            AutoButtonColor = false,
            BorderSizePixel = 0,
            ZIndex = 48,
        })
        round(tb, 9)
        new("UIPadding", tb, {
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 4),
            PaddingBottom = UDim.new(0, 9),
        })
        new("UIStroke", tb, {
            Color = rgb(i == 1 and tgAccentsInit[1] or "574474"),
            Thickness = i == 1 and 3 or 1.2,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        })
        local stripe = round(frame(tb, 0.20, 0.90, 0.60, 0.06, tgAccentsInit[i]), 4)
        stripe.Name = "Line"
        stripe.Visible = i == 1
        stripe.ZIndex = 49
        tb.Activated:Connect(function()
            tgActiveTab = i
            renderTagsGrid()
            playUiSound(1.12)
        end)
        tgTabBtns[i] = tb
    end

    tagsHud.Activated:Connect(function()
        tagsModal.Visible = not tagsModal.Visible
        if tagsModal.Visible then
            regalosModal.Visible = false
            local shopPanel = screen:FindFirstChild("Panel")
            if shopPanel then
                shopPanel.Visible = false
            end
            local voicesPanel = hud:FindFirstChild("Sonidos")
            if voicesPanel then
                voicesPanel.Visible = false
            end
            renderTagsGrid()
            playUiSound(1.22)
        end
        focusAuraModal(tagsModal, tgTabBtns[tgActiveTab])
    end)
    tgClose.Activated:Connect(function()
        tagsModal.Visible = false
        focusAuraModal(tagsModal)
    end)
    for _, attr in { "TagsOwned", "EstadosOwned", "TagActivo", "EstadoActivo", "XP" } do
        p:GetAttributeChangedSignal(attr):Connect(function()
            if tagsModal.Visible then
                renderTagsGrid()
            end
        end)
    end
    I.onChanged(function()
        if tagsModal.Visible then
            renderTagsGrid()
        end
    end)
    rgClose.Activated:Connect(function()
        regalosModal.Visible = false
        focusAuraModal(regalosModal)
    end)
    game:GetService("UserInputService").InputBegan:Connect(function(k, used)
        if not regalosModal.Visible and not tagsModal.Visible then
            return
        end
        if
            (
                k.KeyCode == Enum.KeyCode.Escape
                or k.KeyCode == Enum.KeyCode.Backspace
                or k.KeyCode == Enum.KeyCode.ButtonB
            ) and not used
        then
            regalosModal.Visible = false
            tagsModal.Visible = false
            focusAuraModal(regalosModal)
            focusAuraModal(tagsModal)
        elseif k.KeyCode == Enum.KeyCode.ButtonL1 or k.KeyCode == Enum.KeyCode.ButtonR1 then
            local step = k.KeyCode == Enum.KeyCode.ButtonR1 and 1 or -1
            if regalosModal.Visible then
                local nextTab = ((rgActiveTab - 1 + step) % #rgTabNames) + 1
                setRgTab(nextTab)
                focusAuraModal(regalosModal, rgTabs[nextTab])
                playUiSound(1.25)
            elseif tagsModal.Visible then
                tgActiveTab = ((tgActiveTab - 1 + step) % 2) + 1
                renderTagsGrid()
                focusAuraModal(tagsModal, tgTabBtns[tgActiveTab])
                playUiSound(1.12)
            end
        elseif k.UserInputType == Enum.UserInputType.MouseButton1 or k.UserInputType == Enum.UserInputType.Touch then
            local pos = k.Position
            if regalosModal.Visible then
                local ap, as = regalosModal.AbsolutePosition, regalosModal.AbsoluteSize
                local inside = pos.X >= ap.X and pos.X <= ap.X + as.X and pos.Y >= ap.Y and pos.Y <= ap.Y + as.Y
                local bp, bs = regalosHud.AbsolutePosition, regalosHud.AbsoluteSize
                local onBtn = pos.X >= bp.X and pos.X <= bp.X + bs.X and pos.Y >= bp.Y and pos.Y <= bp.Y + bs.Y
                if not inside and not onBtn then
                    regalosModal.Visible = false
                end
            end
            if tagsModal.Visible then
                local ap, as = tagsModal.AbsolutePosition, tagsModal.AbsoluteSize
                local inside = pos.X >= ap.X and pos.X <= ap.X + as.X and pos.Y >= ap.Y and pos.Y <= ap.Y + as.Y
                local bp, bs = tagsHud.AbsolutePosition, tagsHud.AbsoluteSize
                local onBtn = pos.X >= bp.X and pos.X <= bp.X + bs.X and pos.Y >= bp.Y and pos.Y <= bp.Y + bs.Y
                if not inside and not onBtn then
                    tagsModal.Visible = false
                end
            end
        end
    end)
    game:GetService("GuiService").MenuOpened:Connect(function()
        regalosModal.Visible = false
        tagsModal.Visible = false
    end)
    I.onChanged(refreshRetentionUi)
    local lastRetRefresh = 0

    local menuTargetPos = V(0, 15.2, 0)
    p:SetAttribute("MenuPreparado", true)
    Run.RenderStepped:Connect(function(dt)
        local t = os.clock()
        if menu.Visible then
            cam.CameraType = Enum.CameraType.Scriptable
            -- Enfocar al Señor Rojo con paneo sutil hacia la casa elegida en el desplegable.
            pan += ((rules.Visible and 1 or 0) - pan) * (1 - math.exp(-dt * 8))
            local aspect = cam.ViewportSize.X / math.max(cam.ViewportSize.Y, 1)
            local offset = 0.15 + pan * (aspect > 1.75 and 0.091 or 0.068)
            local angle = math.atan(2 * offset * math.tan(math.rad(cam.FieldOfView / 2)) * math.clamp(aspect, 1, 2.5))
            local baseTarget = V(0, 15.2, 0)
            local houses = workspace:FindFirstChild("Pueblo") and workspace.Pueblo:FindFirstChild("Casas")
            local selHouse = houses and houses:FindFirstChild(menuHouseName)
            local selEntry = selHouse and selHouse:FindFirstChild("Entrada")
            local desiredTarget = selEntry and baseTarget:Lerp(selEntry.Position + V(0, 6, 0), 0.25) or baseTarget
            menuTargetPos = menuTargetPos:Lerp(desiredTarget, 1 - math.exp(-dt * 3.5))
            cam.Focus = C(menuTargetPos)
            cam.CFrame = CFrame.lookAt(V(14 + math.cos(t * 0.21) * 2, 14, 34 + pan * 1.35), menuTargetPos)
                * R(0, angle, 0)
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
            local nearShop = nil
            if not nearDoor and rr then
                local feria = workspace:FindFirstChild("Pueblo") and workspace.Pueblo:FindFirstChild("Feria")
                if feria then
                    for _, info in PLAZA_SHOPS do
                        local booth = feria:FindFirstChild(info.name)
                        local entry = booth and booth:FindFirstChild("Entrada")
                        if entry and (rr.Position - entry.Position).Magnitude <= 16 then
                            nearShop = info
                            break
                        end
                    end
                end
            end
            if nearDoor then
                stage = T(nearDoor.title)
                obj = T(nearDoor.tip)
                showPlazaBanner = true
            elseif nearShop then
                stage = T(nearShop.title)
                obj = T(nearShop.tip)
                showPlazaBanner = true
            elseif
                (t - plazaEnteredAt) < 8
                and (not plazaSpawnPos or not rr or (rr.Position - plazaSpawnPos).Magnitude < 18)
            then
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
        local inCity = p:GetAttribute("EnCiudad") == true
        hint.Visible = p:GetAttribute("Pase") == true
            and not victory.Visible
            and not menu.Visible
            and (inCity or ((phase == "Casa" or phase == "Noche") and not p:GetAttribute("Dentro")))
        local radarOn = hint.Visible and t < guideUntil and v ~= nil
        tag.Enabled = radarOn
        if radarOn then
            marker.Position = v + V(0, 4 + math.sin(t * 5) * 0.45, 0)
            local chLocal = p.Character
            local hrp = chLocal and chLocal:FindFirstChild("HumanoidRootPart")
            local dist = 1
            if hrp then
                local orig = hrp:FindFirstChild("RadarOrigen")
                if not orig then
                    orig = new("Attachment", hrp, { Name = "RadarOrigen" })
                end
                guideBeam.Attachment0 = orig
                guideBeam.Enabled = true
                dist = math.max(1, math.floor((v - hrp.Position).Magnitude / 3.5 + 0.5))
            else
                guideBeam.Enabled = false
            end
            local kind = T(p:GetAttribute("GuiaTipo") or "PISTA")
            tipObj.Text = kind .. " • " .. dist .. "m"
            local pv, onscreen = cam:WorldToViewportPoint(marker.Position)
            hint.BackgroundTransparency = 0
            if onscreen then
                hintText.Text = "▼ " .. dist .. "m"
            else
                hintText.Text = pv.X < cam.ViewportSize.X / 2 and ("◀ " .. dist .. "m") or (dist .. "m ▶")
            end
        else
            guideBeam.Enabled = false
            if t < guideCooldownUntil then
                hint.BackgroundTransparency = 0.25
                hintText.Text = T("PISTA") .. " • " .. math.ceil(guideCooldownUntil - t) .. "s"
            else
                hint.BackgroundTransparency = 0
                hintText.Text = T("PISTA")
            end
        end
        local inMini = theme.inMinigame(p)
        top.Visible = not victory.Visible and not inMini and (phase ~= "Plaza" or showPlazaBanner)
        helpHud.Visible = phase == "Plaza" and not inMini and not victory.Visible and not menu.Visible
        regalosHud.Visible = helpHud.Visible
        tagsHud.Visible = helpHud.Visible
        if not helpHud.Visible and regalosModal.Visible then
            regalosModal.Visible = false
        end
        if not helpHud.Visible and tagsModal.Visible then
            tagsModal.Visible = false
        end
        if t - lastRetRefresh >= 0.5 then
            lastRetRefresh = t
            refreshRetentionUi()
        end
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

    -- Bench UX: clean [E] sit/stand text, hide occupied benches from others, instant stand-up on Jump or WASD.
    local UIS = game:GetService("UserInputService")
    local sitStartedAt = 0
    local seatedBench = nil
    local standCooldown = 0
    local function standUpFromBench(seat)
        local char = p.Character
        local h = char and char:FindFirstChildOfClass("Humanoid")
        local r = char and char:FindFirstChild("HumanoidRootPart")
        if not h or not r or not seat then
            return
        end
        if os.clock() < standCooldown then
            return
        end
        standCooldown = os.clock() + 0.35
        h.Sit = false
        local outPos = seat.Position + seat.CFrame.LookVector * 2.1 + V(0, 2.4, 0)
        r.AssemblyLinearVelocity = V(0, 0, 0)
        r.CFrame = C.new(outPos, outPos + seat.CFrame.LookVector)
        h:ChangeState(Enum.HumanoidStateType.GettingUp)
        seatedBench = nil
    end
    UIS.JumpRequest:Connect(function()
        if seatedBench then
            standUpFromBench(seatedBench)
        end
    end)
    local benchCache = {}
    local benchSyncAt = 0
    local function refreshBenchCache()
        table.clear(benchCache)
        local pueblo = workspace:FindFirstChild("Pueblo")
        local fest = pueblo and pueblo:FindFirstChild("Festival")
        if not fest then
            return
        end
        for _, seat in fest:GetChildren() do
            if seat:IsA("Seat") and seat.Name == "Banco" then
                local prompt = seat:FindFirstChild("Sentarse")
                if prompt then
                    table.insert(benchCache, { seat = seat, prompt = prompt })
                end
            end
        end
    end
    Run.Heartbeat:Connect(function()
        local char = p.Character
        local h = char and char:FindFirstChildOfClass("Humanoid")
        local currentSeat = h and h.SeatPart
        if currentSeat and currentSeat:IsA("Seat") and currentSeat.Name == "Banco" then
            if seatedBench ~= currentSeat then
                seatedBench = currentSeat
                sitStartedAt = os.clock()
            elseif os.clock() - sitStartedAt > 0.35 and h.MoveDirection.Magnitude > 0.25 then
                standUpFromBench(currentSeat)
            end
        else
            seatedBench = nil
        end
        local now = os.clock()
        if now < benchSyncAt then
            return
        end
        benchSyncAt = now + 0.15
        if #benchCache == 0 or not benchCache[1].seat.Parent then
            refreshBenchCache()
        end
        local inPlaza = state:GetAttribute("Fase") == "Plaza"
        for _, entry in benchCache do
            local seat = entry.seat
            local prompt = entry.prompt
            if seat.Parent and prompt.Parent then
                local wantEnabled, wantText
                if seat.Occupant and seat.Occupant == h then
                    wantEnabled = inPlaza
                    wantText = T("Levantarse")
                elseif seat.Occupant then
                    wantEnabled = false
                    wantText = nil
                else
                    wantEnabled = inPlaza
                    wantText = T("Sentarse")
                end
                if prompt.Enabled ~= wantEnabled then
                    prompt.Enabled = wantEnabled
                end
                if wantText and prompt.ActionText ~= wantText then
                    prompt.ActionText = wantText
                end
            end
        end
    end)
end

return Interface
