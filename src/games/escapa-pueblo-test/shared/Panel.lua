return function(ui, screen, hud, p, state, I)
    local frame, round, button, label, new = ui.frame, ui.round, ui.button, ui.label, ui.new
    local T = I.t
    local ink, white, gold, mint = "141329", "fff5dc", "ffcd4d", "65ffda"
    local shop, shopText = ui.shortcut(hud, "", "Tienda", 0.541)
    local function edge(obj, c, w)
        new(
            "UIStroke",
            obj,
            { Color = Color3.fromHex(c), Thickness = w or 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }
        )
    end
    local function shade(obj, a, b, rot)
        obj.BackgroundColor3 = Color3.new(1, 1, 1)
        new(
            "UIGradient",
            obj,
            { Color = ColorSequence.new(Color3.fromHex(a), Color3.fromHex(b)), Rotation = rot or 75 }
        )
    end
    local panel = round(frame(screen, 0.174, 0.119, 0.652, 0.765, ink, 0.016), 17)
    panel.Visible = false
    panel.Name = "Panel"
    shade(panel, "45277a", "111331", 62)
    edge(panel, "bc88ff", 3)
    panel:GetPropertyChangedSignal("Visible"):Connect(function()
        pcall(function()
            game.StarterGui:SetCoreGuiEnabled(
                Enum.CoreGuiType.Chat,
                not panel.Visible and p:GetAttribute("Activo") == true
            )
        end)
    end)
    local close = button(panel, "×", 0.9, 0.046, 0.075, 0.089, "dc355d", white)
    edge(close, "ff8ba3", 2)
    close.Name = "CerrarTienda"
    local tabs, btns = {}, {}
    local armed = nil
    local accents = { "ffbf43", "ff678b", "58e4ff", "71f3bd", "c5a1ff" }
    local function icon(parent, j)
        local wrap = frame(parent, 0.5, 0.305, 0.8, 0.485, ink, 1)
        wrap.AnchorPoint = Vector2.new(0.5, 0.5)
        new("UIAspectRatioConstraint", wrap, { AspectRatio = 1 })
        local col = accents[j]
        local function block(x, y, w, h, c, angle, r)
            local f = frame(wrap, x, y, w, h, c)
            f.Rotation = angle or 0
            if r then
                round(f, r)
            end
            return f
        end
        if j == 1 then
            block(0.055, 0.055, 0.89, 0.89, ink, 0, 90)
            for k = 1, 8 do
                local t = k * math.pi / 4
                block(
                    0.402 + 0.304 * math.sin(t),
                    0.402 + 0.304 * math.cos(t),
                    0.196,
                    0.196,
                    k % 2 == 0 and col or white,
                    0,
                    80
                )
            end
            block(0.38, 0.38, 0.24, 0.24, "f93576", 45, 3)
        elseif j == 2 then
            block(0.14, 0.33, 0.72, 0.61, ink, 0, 5)
            block(0.25, 0.07, 0.5, 0.46, col, -7, 3)
            block(0.25, 0.38, 0.52, 0.1, ink, -7)
            block(0.035, 0.45, 0.93, 0.14, col, -7, 3)
            for _, x in { 0.22, 0.58 } do
                block(x, 0.647, 0.207, 0.153, white, x < 0.4 and 14 or -14, 4)
            end
        elseif j == 3 then
            block(0.13, 0.29, 0.66, 0.58, ink, 45, 5)
            block(0.04, 0.105, 0.88, 0.52, ink, 0, 3)
            block(0.19, 0.20, 0.58, 0.42, col, 0, 3)
            block(0.336, 0.367, 0.32, 0.32, white, 45)
        elseif j == 4 then
            block(0.1, 0.3, 0.8, 0.64, ink, 0, 4)
            block(0.04, 0.23, 0.92, 0.26, col, 0, 3)
            block(0.427, 0.26, 0.146, 0.68, white)
            block(0.223, 0.065, 0.25, 0.25, col, 45, 3)
            block(0.526, 0.065, 0.25, 0.25, col, 45, 3)
        else
            block(0.056, 0.535, 0.888, 0.37, ink, 0, 3)
            for k = 0, 2 do
                block(0.078 + k * 0.297, k == 1 and 0.123 or 0.286, 0.255, 0.49, col, 0, 4)
            end
            block(0.407, 0.56, 0.19, 0.19, white, 45)
        end
    end
    local currentTab = 1
    local function selectTab(idx)
        if state:GetAttribute("Fase") ~= "Plaza" then
            idx = 3
        end
        currentTab = idx
        armed = nil
        for i, f in tabs do
            local active = i == idx
            f.Visible = active
            local b = btns[i]
            b.BackgroundColor3 = Color3.fromHex(active and "332057" or "211939")
            b.UIStroke.Color = Color3.fromHex(active and accents[i] or "574474")
            b.UIStroke.Thickness = active and 3 or 1
            b.TextLabel.TextColor3 = Color3.fromHex(active and accents[i] or white)
            b.Line.Visible = active
        end
    end
    local uis = game:GetService("UserInputService")
    local gs = game:GetService("GuiService")
    uis.InputBegan:Connect(function(k, used)
        if used or not panel.Visible or state:GetAttribute("Fase") ~= "Plaza" then
            return
        end
        if k.KeyCode == Enum.KeyCode.ButtonL1 or k.KeyCode == Enum.KeyCode.ButtonR1 then
            local step = k.KeyCode == Enum.KeyCode.ButtonR1 and 1 or -1
            local nextIdx = ((currentTab - 1 + step) % #btns) + 1
            selectTab(nextIdx)
            if gs:IsTenFootInterface() or uis.PreferredInput == Enum.PreferredInput.Gamepad then
                gs.SelectedObject = btns[nextIdx]
            end
        end
    end)
    for j, name in { "RULETA", "DISFRACES", "EQUIPO", "PREMIOS", "PASE" } do
        local b = button(panel, name, 0.021 + (j - 1) * 0.175, 0.026, 0.16, 0.14, ink, white)
        btns[j] = b
        b.Name = "Tab" .. j
        edge(b, accents[j], 1)
        b.TextLabel.Size = UDim2.fromScale(0.956, 0.276)
        b.TextLabel.Position = UDim2.fromScale(0.022, 0.612)
        local stripe = round(frame(b, 0.21, 0.957, 0.58, 0.046, accents[j]), 4)
        stripe.Name = "Line"
        icon(b, j)
        tabs[j] = frame(panel, 0.04, 0.201, 0.92, 0.742, ink, 1)
        b.Activated:Connect(function()
            selectTab(j)
        end)
    end
    selectTab(1)
    shop.Activated:Connect(function()
        selectTab(state:GetAttribute("Fase") == "Plaza" and 1 or 3)
        panel.Visible = true
    end)
    close.Activated:Connect(function()
        panel.Visible = false
    end)
    local remote = state:WaitForChild("Tienda")
    local catalog =
        require(game:GetService("ReplicatedStorage"):WaitForChild("Games"):WaitForChild("EscapaPuebloTest").Catalogo)
    local RobuxOffer =
        require(game:GetService("ReplicatedStorage"):WaitForChild("Games"):WaitForChild("EscapaPuebloTest").RobuxOffer)
    local names = {
        [1] = "El Conde Carmesí",
        [2] = "Bruja del Eclipse",
        [3] = "Rey de la Niebla",
        [4] = "Guardián del Maíz",
        [6] = "Sombra Neón",
        [7] = "Señor del Vacío",
        [8] = "Oni Samurái Neón",
        [9] = "Rey Sigma Dorado",
    }
    local shopSuits = { 1, 2, 3, 4, 6, 7, 8, 9 }
    local display = game.ReplicatedStorage:WaitForChild("Maniquies")
    local function portrait(parent, j, x, y, w, h)
        local vp = new("ViewportFrame", parent, {
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(x, y),
            Size = UDim2.fromScale(w, h),
            Ambient = Color3.fromRGB(178, 163, 185),
            LightColor = Color3.fromRGB(255, 233, 208),
            LightDirection = Vector3.new(0.48, -0.43, 1),
        })
        local doll = display:WaitForChild(tostring(j)):Clone()
        doll.Parent = vp
        local camera = new("Camera", vp, { FieldOfView = 39 })
        vp.CurrentCamera = camera
        camera.CFrame = CFrame.lookAt(Vector3.new(1.27, 1.77, -6.7), Vector3.new(0, 1.1, 0))
        return doll
    end
    local colors = {
        [1] = "d01c54",
        [2] = "8636ce",
        [3] = "007d99",
        [4] = "d45312",
        [6] = "145c8c",
        [7] = "521c8a",
        [8] = "7a1424",
        [9] = "7a5812",
    }
    local shades = {
        [1] = "ec3257",
        [2] = "a763fc",
        [3] = "15bbc0",
        [4] = "ff961f",
        [6] = "22c1ff",
        [7] = "a244ff",
        [8] = "ff2e4c",
        [9] = "ffd24d",
    }
    local holder = frame(tabs[1], 0.01, 0.025, 0.51, 0.96, ink, 1)
    local wheel = round(frame(holder, 0.5, 0.5, 1, 1, "342059"), 1000)
    edge(wheel, "ffd85a", 5)
    wheel.AnchorPoint = Vector2.new(0.5, 0.5)
    new("UIAspectRatioConstraint", wheel, { AspectRatio = 1 })
    local costumes = {}
    local variantBtns = {}
    local function countVariants(id)
        local folder = game:GetService("ReplicatedStorage"):FindFirstChild("SkinsR15")
        if not folder or not folder:FindFirstChild(tostring(id)) then
            return 0
        end
        local n = 1
        for i = 2, 5 do
            if folder:FindFirstChild(tostring(id) .. "_v" .. tostring(i)) then
                n = i
            else
                break
            end
        end
        return n
    end
    local previewDolls = {}
    local previewItems = {}
    for j = 1, 4 do
        local a = (j - 1) * math.pi / 2
        local bubble =
            round(frame(wheel, 0.5 + 0.265 * math.sin(a), 0.5 - 0.265 * math.cos(a), 0.369, 0.369, colors[j]), 1000)
        edge(bubble, "fff0cd", 2)
        bubble.AnchorPoint = Vector2.new(0.5, 0.5)
        bubble.Rotation = 90 * (j - 1)
        portrait(bubble, j, 0.09, 0, 0.82, 0.66)
        label(bubble, "25%", 0.15, 0.67, 0.7, 0.18, gold)
    end
    for idx, j in shopSuits do
        local name = names[j]
        local col = (idx - 1) % 4
        local row = math.floor((idx - 1) / 4)
        local b = button(tabs[2], name, 0.015 + col * 0.246, 0.105 + row * 0.355, 0.232, 0.335, colors[j], white)
        b.Name = "Traje" .. j
        edge(b, "d6baff", 2)
        shade(b, shades[j], colors[j])
        b.TextLabel.Position = UDim2.fromScale(0.06, 0.62)
        b.TextLabel.Size = UDim2.fromScale(0.88, 0.34)
        b.TextLabel.TextWrapped = true
        local doll = portrait(b, j, 0.06, 0.03, 0.88, 0.58)
        table.insert(previewDolls, { model = doll, index = j })
        local vb = button(b, "⚡ 1/2", 0.58, 0.04, 0.38, 0.19, "1a2540", white)
        vb.Name = "Variante"
        vb.ZIndex = 6
        vb.Visible = false
        vb.TextLabel.ZIndex = 7
        vb.TextLabel:SetAttribute("NoAutoI18n", true)
        edge(vb, "56f0ff", 1.8)
        vb.Activated:Connect(function()
            remote:FireServer("Variante", j)
        end)
        variantBtns[j] = vb
        b.Activated:Connect(function()
            local cost = math.max(1, catalog.trajes[j] - (p:GetAttribute("Vale" .. j) or 0))
            if not p:GetAttribute("Traje" .. j) and (p:GetAttribute("Monedas") or 0) < cost then
                RobuxOffer.show(screen, p, remote, I, "Traje" .. j, names[j], cost, "🎭")
                return
            end
            if not p:GetAttribute("Traje" .. j) and armed ~= j then
                armed = j
                return
            end
            armed = nil
            remote:FireServer("Vestir", j)
            if p:GetAttribute("Traje" .. j) or (p:GetAttribute("Monedas") or 0) >= cost then
                panel.Visible = false
            end
        end)
        costumes[j] = b
    end
    local tip = label(holder, "▼", 0.42, -0.046, 0.16, 0.136, gold)
    new("UIStroke", tip, { Color = Color3.fromHex(ink), Thickness = 2 })
    for i = 1, 24 do
        local a = i * math.pi / 12
        round(
            frame(
                wheel,
                0.486 + 0.462 * math.cos(a),
                0.486 + 0.462 * math.sin(a),
                0.028,
                0.028,
                i % 2 == 0 and "fff5bc" or "fd9140"
            ),
            50
        )
    end
    local hub = round(frame(wheel, 0.42, 0.42, 0.16, 0.16, "ffbf29"), 100)
    edge(hub, "fff7cc", 2)
    label(hub, "★", 0.03, 0.04, 0.94, 0.9, "7e3045")
    local suitTitle = label(tabs[2], "Disfraces por monedas", 0.05, 0, 0.9, 0.101, mint)
    local off = button(tabs[2], "Quitar disfraz", 0.20, 0.825, 0.60, 0.125, "45435c", white)
    off.Activated:Connect(function()
        remote:FireServer("Vestir", 0)
        panel.Visible = false
    end)
    local blurb = label(tabs[1], "", 0.544, 0.022, 0.455, 0.34, white, Enum.Font.GothamBold)
    blurb.TextWrapped = true
    local result = label(tabs[1], "", 0.54, 0.382, 0.455, 0.186, mint)
    result.TextWrapped = true
    local spin, spinText = button(tabs[1], "GIRAR GRATIS", 0.555, 0.612, 0.428, 0.19, gold, ink)
    spin.Name = "Girar"
    edge(spin, "ff982a", 3)
    local balance = label(tabs[1], "", 0.543, 0.84, 0.452, 0.109, white)
    local busy, received, refund = false, nil, 0
    spin.Activated:Connect(function()
        if busy or state:GetAttribute("Fase") ~= "Plaza" then
            return
        end
        local used = (p:GetAttribute("Giros") or 0) == 0
        if used and (p:GetAttribute("Monedas") or 0) < catalog.giro then
            RobuxOffer.show(screen, p, remote, I, "GiroExtra", "Giro extra", catalog.giro, "🎡")
            return
        end
        if used and armed ~= "Extra" then
            armed = "Extra"
            return
        end
        armed = nil
        remote:FireServer("Girar", used and "Extra" or "Gratis")
    end)
    remote.OnClientEvent:Connect(function(id, back)
        busy = true
        result.Text = ""
        local stop = math.ceil(wheel.Rotation / 360) * 360 + 1440 - (id - 1) * 90
        local tw = game.TweenService:Create(
            wheel,
            TweenInfo.new(2.55, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
            { Rotation = stop }
        )
        tw:Play()
        tw.Completed:Wait()
        received = id
        refund = back or 0
        busy = false
    end)
    local demo = catalog.simulacion
    local config =
        require(game:GetService("ReplicatedStorage"):WaitForChild("Games"):WaitForChild("EscapaPuebloTest").Productos)
    local ms = game:GetService("MarketplaceService")
    local purchase, uses, prices = {}, {}, {}
    local ownedBadges, lastCounts, selectedQty, qtyBtns = {}, {}, { Luz = 1, Luna = 1 }, {}
    local pendingChain = nil
    local QTY_OPTIONS = { 1, 3, 5 }
    local function updateQtyVisual(key)
        local cur = selectedQty[key] or 1
        local rowBtns = qtyBtns[key]
        if not rowBtns then
            return
        end
        for qty, b in rowBtns do
            local active = qty == cur
            b.BackgroundColor3 = Color3.fromHex(active and gold or ink)
            b.BackgroundTransparency = active and 0 or 0.16
            b.TextLabel.TextColor3 = Color3.fromHex(active and ink or white)
            local st = b:FindFirstChildOfClass("UIStroke")
            if st then
                st.Color = Color3.fromHex(active and white or "8d73bd")
                st.Thickness = active and 2 or 1.2
            end
        end
    end
    ms.PromptProductPurchaseFinished:Connect(function(userId, productId, wasPurchased)
        if not pendingChain or userId ~= p.UserId or productId ~= pendingChain.productId then
            return
        end
        if not wasPurchased then
            pendingChain = nil
            return
        end
        pendingChain.remaining -= 1
        if pendingChain.remaining > 0 then
            local nextProd = pendingChain.productId
            task.defer(function()
                if pendingChain and pendingChain.productId == nextProd and pendingChain.remaining > 0 then
                    ms:PromptProductPurchase(p, nextProd)
                end
            end)
        else
            pendingChain = nil
        end
    end)
    if demo then
        label(tabs[3], "PRUEBA GRATIS • Equipo por sesión", 0.01, 0, 0.98, 0.115, mint)
    end
    for j, key in { "Luz", "Luna" } do
        local item = config[key]
        local row = round(frame(tabs[3], 0.015, 0.152 + (j - 1) * 0.421, 0.97, 0.384, "302e49"))
        shade(row, j == 1 and "713255" or "244180", "251a48")
        edge(row, j == 1 and "ff7093" or "5ec7ff", 2)
        local vp = new("ViewportFrame", row, {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(0.18, 0.9),
            Position = UDim2.fromScale(0.005, 0.045),
            Ambient = Color3.fromRGB(165, 153, 192),
            LightColor = Color3.fromRGB(255, 241, 191),
        })
        local model = game.ReplicatedStorage:WaitForChild("Icono" .. key):Clone()
        model.Parent = vp
        local camera = new("Camera", vp, { FieldOfView = 42 })
        vp.CurrentCamera = camera
        camera.CFrame = CFrame.lookAt(Vector3.new(2.7, 1.5, 4.7), Vector3.zero)
        table.insert(previewItems, model)
        label(row, item.nombre, 0.19, 0.092, 0.31, 0.298, gold)
        local ownPill = round(frame(row, 0.505, 0.10, 0.115, 0.26, ink, 0.12), 999)
        ownPill.Name = "Cantidad" .. key
        local ownStroke = new("UIStroke", ownPill, {
            Color = Color3.fromHex("6e5b96"),
            Thickness = 1.6,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        })
        local ownScale = new("UIScale", ownPill, { Scale = 1 })
        local ownTxt = label(ownPill, "×0", 0.06, 0.08, 0.88, 0.84, white, Enum.Font.GothamBlack)
        ownedBadges[key] = { pill = ownPill, txt = ownTxt, stroke = ownStroke, scale = ownScale }
        lastCounts[key] = p:GetAttribute(key) or 0
        local desc = label(row, item.detalle, 0.185, 0.429, 0.43, 0.478, white, Enum.Font.GothamMedium)
        desc.TextWrapped = true
        qtyBtns[key] = {}
        for qi, qVal in QTY_OPTIONS do
            local qb = button(row, "×" .. qVal, 0.64 + (qi - 1) * 0.114, 0.09, 0.106, 0.24, ink, white)
            qb.Name = "Cant" .. key .. qVal
            qb.TextLabel.TextScaled = true
            edge(qb, "8d73bd", 1.2)
            qtyBtns[key][qVal] = qb
            qb.Activated:Connect(function()
                selectedQty[key] = qVal
                updateQtyVisual(key)
            end)
        end
        updateQtyVisual(key)
        local buy, tx = button(row, "", 0.64, 0.37, 0.334, 0.53, mint, ink)
        buy.Name = "Comprar" .. key
        purchase[key] = tx
        if catalog.ventas and item.id > 0 then
            task.spawn(function()
                local ok, info = pcall(function()
                    return ms:GetProductInfoAsync(item.id, Enum.InfoType.Product)
                end)
                if ok and info.IsForSale then
                    prices[key] = info.PriceInRobux
                end
            end)
        end
        buy.Activated:Connect(function()
            if not catalog.permite(state, key, true) then
                return
            end
            local qty = selectedQty[key] or 1
            if demo then
                remote:FireServer("Prueba", key, qty)
            elseif prices[key] and p:GetAttribute("EquipoListo") then
                local packId = item.packs and item.packs[qty]
                if packId and packId > 0 then
                    pendingChain = nil
                    ms:PromptProductPurchase(p, packId)
                else
                    pendingChain = { productId = item.id, remaining = qty }
                    ms:PromptProductPurchase(p, item.id)
                end
            end
        end)
        local b, l =
            button(hud, "", 0.019, 0.433 + (j - 1) * 0.108, 0.171, 0.094, j == 1 and "dd354b" or "3062ae", white)
        b.Name = "Usar" .. key
        b.Visible = false
        b.Activated:Connect(function()
            remote:FireServer("Usar", key)
        end)
        uses[key] = l
    end
    game:GetService("RunService").RenderStepped:Connect(function()
        if not panel.Visible then
            return
        end
        local t = os.clock()
        if tabs[2].Visible then
            for _, entry in previewDolls do
                entry.model:PivotTo(CFrame.Angles(0, math.sin(t * 1.4 + entry.index) * 0.28, 0))
            end
        elseif tabs[3].Visible then
            local cf = CFrame.Angles(0.04, 0.38 * math.sin(t * 1.8), -0.2)
            for _, model in previewItems do
                model:PivotTo(cf)
            end
        end
    end)
    local fair = require(
        game:GetService("ReplicatedStorage"):WaitForChild("Games"):WaitForChild("EscapaPuebloTest").FeriaUI
    )(ui, screen, hud, p, state, I, tabs, selectTab, panel, remote, edge, shade)
    local function refresh()
        fair()
        local lobby = state:GetAttribute("Fase") == "Plaza"
        local phase = state:GetAttribute("Fase")
        shop.Visible = not p:GetAttribute("EnEspera")
            and (lobby or ((phase == "Casa" or phase == "Noche") and not p:GetAttribute("Gano")))
        shopText.Text = T(lobby and "TIENDA" or "EQUIPO")
        for i, b in btns do
            b.Visible = lobby or i == 3
            if i == 3 then
                b.Position = UDim2.fromScale(lobby and 0.371 or 0.34, 0.026)
                b.Size = UDim2.fromScale(lobby and 0.16 or 0.32, 0.14)
            end
        end
        if not panel.Visible then
            armed = nil
        end
        blurb.Text = T("25% por traje. Descuento de %s. Si ya es tuyo, recibís 50 monedas.", catalog.abono)
        if received and not busy then
            result.Text = refund > 0 and "+ ◆ " .. refund
                or (p:GetAttribute("Traje" .. received) and "✓ " or "−◆ " .. catalog.abono .. "  ")
                    .. T(names[received])
        elseif not busy then
            result.Text = T("1 giro gratis por escape")
        end
        local free = p:GetAttribute("Giros") or 0
        local cash = p:GetAttribute("Monedas") or 0
        balance.Text = "◆ " .. cash .. "   •   " .. T("Giros") .. " ×" .. free
        spinText.Text = busy and "…"
            or (
                free == 0 and ((armed == "Extra" and T("Confirmar") or T("Girar")) .. "  ◆ " .. catalog.giro)
                or T("GIRAR GRATIS")
            )
        spin.BackgroundColor3 = Color3.fromHex(free == 0 and "72ffde" or gold)
        suitTitle.Text = T("Disfraces por monedas") .. "   •   ◆ " .. cash
        for id, b in costumes do
            local owned = p:GetAttribute("Traje" .. id)
            local price = catalog.trajes[id] - (p:GetAttribute("Vale" .. id) or 0)
            local text = T(names[id])
            if not owned then
                if armed == id then
                    text = cash < price and T("Te faltan %s monedas", price - cash)
                        or T("Confirmar") .. "  ◆ " .. price
                else
                    text ..= "\n◆ " .. price
                end
            else
                text ..= p:GetAttribute("TrajeActivo") == id and "  ✓" or "\n" .. T("Equipar")
            end
            b.TextLabel.Text = text
            b.BackgroundTransparency = 0.02
            local vb = variantBtns[id]
            if vb then
                local vCount = countVariants(id)
                vb.Visible = vCount >= 2 and owned == true
                if vb.Visible then
                    local cur = math.clamp(p:GetAttribute("TrajeVariante") or 1, 1, vCount)
                    vb.TextLabel.Text = "⚡ " .. cur .. "/" .. vCount
                    local accent = cur == 1 and "56f0ff" or "ffd15c"
                    local stroke = vb:FindFirstChildOfClass("UIStroke")
                    if stroke then
                        stroke.Color = Color3.fromHex(accent)
                    end
                    vb.TextLabel.TextColor3 = Color3.fromHex(accent)
                end
            end
        end
        for key, tx in purchase do
            local item = config[key]
            local count = p:GetAttribute(key) or 0
            local qty = selectedQty[key] or 1
            local badge = ownedBadges[key]
            if badge then
                badge.txt.Text = "×" .. count
                badge.txt.TextColor3 = Color3.fromHex(count > 0 and mint or "b9add4")
                badge.stroke.Color = Color3.fromHex(count > 0 and mint or "6e5b96")
                if count > (lastCounts[key] or 0) then
                    badge.scale.Scale = 1.28
                    game.TweenService
                        :Create(
                            badge.scale,
                            TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
                            { Scale = 1 }
                        )
                        :Play()
                end
                lastCounts[key] = count
            end
            tx.Parent.Visible = catalog.permite(state, key, true)
            local totalDemo = item.precio * qty
            local totalLive = prices[key] and (prices[key] * qty)
            tx.Text = demo and (T("Probar") .. " ×" .. qty .. " • " .. totalDemo .. " Robux")
                or (
                    p:GetAttribute("EquipoListo")
                        and totalLive
                        and ("×" .. qty .. " • " .. totalLive .. " Robux")
                    or T("No disponible")
                )

            uses[key].Parent.Visible = not p:GetAttribute("EnEspera")
                and count > 0
                and catalog.permite(state, key)
                and not p:GetAttribute("Gano")
            uses[key].Text = T(key == "Luz" and "DISPARAR" or "ESCUDO") .. " ×" .. count
        end
    end
    state:GetAttributeChangedSignal("Fase"):Connect(function()
        panel.Visible = false
        selectTab(1)
        refresh()
    end)
    p:GetAttributeChangedSignal("Gano"):Connect(function()
        panel.Visible = false
    end)
    p:GetAttributeChangedSignal("TrajeVariante"):Connect(refresh)
    task.spawn(function()
        while screen.Parent do
            refresh()
            task.wait(0.18)
        end
    end)
end
