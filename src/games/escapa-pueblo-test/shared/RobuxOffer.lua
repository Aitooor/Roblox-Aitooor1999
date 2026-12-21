-- Popup reutilizable para ofrecer desbloqueo directo con Robux cuando faltan monedas.
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local M = {}
local activeOverlay = nil
local currentKey = nil
local currentRemote = nil
local currentPlayer = nil
local refs = nil
local escBound = false

local function rgb(hex)
    return Color3.fromHex(hex)
end

local function makeCorner(parent, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r)
    c.Parent = parent
    return c
end

local function makeStroke(parent, hex, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = rgb(hex)
    s.Thickness = thickness or 2
    s.Transparency = transparency or 0
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = parent
    return s
end

local function ensureUi(screen)
    if activeOverlay and activeOverlay.Parent == screen and refs then
        return activeOverlay, refs
    end
    local existing = screen:FindFirstChild("OfertaRobuxOverlay")
    if existing then
        existing:Destroy()
    end

    local folder = ReplicatedStorage:WaitForChild("Games"):WaitForChild("EscapaPuebloTest")
    local Desbloqueos = require(folder:WaitForChild("Desbloqueos"))
    local catalog = require(folder:WaitForChild("Catalogo"))

    local overlay = Instance.new("TextButton")
    overlay.Name = "OfertaRobuxOverlay"
    overlay.Text = ""
    overlay.AutoButtonColor = false
    overlay.BackgroundColor3 = rgb("0a0818")
    overlay.BackgroundTransparency = 0.42
    overlay.BorderSizePixel = 0
    overlay.Size = UDim2.fromScale(1, 1)
    overlay.Position = UDim2.fromScale(0, 0)
    overlay.Visible = false
    overlay.ZIndex = 70
    overlay.Parent = screen

    local card = Instance.new("Frame")
    card.Name = "OfertaRobux"
    card.AnchorPoint = Vector2.new(0.5, 0.5)
    card.Position = UDim2.fromScale(0.5, 0.5)
    card.Size = UDim2.fromScale(0.42, 0.44)
    card.BackgroundColor3 = Color3.new(1, 1, 1)
    card.BorderSizePixel = 0
    card.Active = true
    card.ZIndex = 71
    card.Parent = overlay
    makeCorner(card, 17)
    makeStroke(card, "bc88ff", 3)
    local grad = Instance.new("UIGradient")
    grad.Color = ColorSequence.new(rgb("45277a"), rgb("111331"))
    grad.Rotation = 62
    grad.Parent = card

    local sz = Instance.new("UISizeConstraint")
    sz.MinSize = Vector2.new(280, 220)
    sz.MaxSize = Vector2.new(460, 315)
    sz.Parent = card

    local demoPill = Instance.new("TextLabel")
    demoPill.Name = "DemoPill"
    demoPill.Position = UDim2.fromOffset(16, 13)
    demoPill.Size = UDim2.fromOffset(108, 22)
    demoPill.BackgroundColor3 = rgb("143d32")
    demoPill.BackgroundTransparency = 0.08
    demoPill.BorderSizePixel = 0
    demoPill.Font = Enum.Font.GothamBlack
    demoPill.TextSize = 10
    demoPill.TextColor3 = rgb("7effd4")
    demoPill.Visible = catalog.simulacion == true
    demoPill.ZIndex = 72
    demoPill.Parent = card
    makeCorner(demoPill, 999)
    makeStroke(demoPill, "5bffb0", 1.3, 0.2)

    local closeBtn = Instance.new("TextButton")
    closeBtn.Name = "CerrarOferta"
    closeBtn.AnchorPoint = Vector2.new(1, 0)
    closeBtn.Position = UDim2.new(1, -12, 0, 10)
    closeBtn.Size = UDim2.fromOffset(34, 34)
    closeBtn.BackgroundColor3 = rgb("dc355d")
    closeBtn.TextColor3 = rgb("fff5dc")
    closeBtn.Font = Enum.Font.GothamBlack
    closeBtn.TextSize = 20
    closeBtn.Text = "×"
    closeBtn.BorderSizePixel = 0
    closeBtn.ZIndex = 73
    closeBtn.Parent = card
    makeCorner(closeBtn, 9)
    makeStroke(closeBtn, "ff8ba3", 2)

    local iconLbl = Instance.new("TextLabel")
    iconLbl.Name = "Icono"
    iconLbl.AnchorPoint = Vector2.new(0.5, 0)
    iconLbl.Position = UDim2.fromScale(0.5, 0.14)
    iconLbl.Size = UDim2.fromOffset(52, 46)
    iconLbl.BackgroundColor3 = rgb("191432")
    iconLbl.BackgroundTransparency = 0.18
    iconLbl.Font = Enum.Font.GothamBlack
    iconLbl.TextScaled = true
    iconLbl.TextColor3 = rgb("fff5dc")
    iconLbl.Text = "★"
    iconLbl.ZIndex = 72
    iconLbl.Parent = card
    makeCorner(iconLbl, 999)
    makeStroke(iconLbl, "ffcd4d", 2)

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Name = "Titulo"
    titleLbl.Position = UDim2.fromScale(0.06, 0.32)
    titleLbl.Size = UDim2.fromScale(0.88, 0.13)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBlack
    titleLbl.TextScaled = true
    titleLbl.TextColor3 = rgb("ffcd4d")
    titleLbl.Text = ""
    titleLbl.ZIndex = 72
    titleLbl.Parent = card

    local barBg = Instance.new("Frame")
    barBg.Name = "BarraMonedas"
    barBg.Position = UDim2.fromScale(0.08, 0.475)
    barBg.Size = UDim2.fromScale(0.84, 0.105)
    barBg.BackgroundColor3 = rgb("141329")
    barBg.BorderSizePixel = 0
    barBg.ZIndex = 72
    barBg.Parent = card
    makeCorner(barBg, 999)
    makeStroke(barBg, "5c4da8", 1.5)

    local barFill = Instance.new("Frame")
    barFill.Name = "Fill"
    barFill.Size = UDim2.fromScale(0, 1)
    barFill.BackgroundColor3 = rgb("63ffec")
    barFill.BorderSizePixel = 0
    barFill.ZIndex = 73
    barFill.Parent = barBg
    makeCorner(barFill, 999)

    local barTxt = Instance.new("TextLabel")
    barTxt.Name = "Texto"
    barTxt.Size = UDim2.fromScale(1, 1)
    barTxt.BackgroundTransparency = 1
    barTxt.Font = Enum.Font.GothamBlack
    barTxt.TextSize = 12
    barTxt.TextColor3 = rgb("fff5dc")
    barTxt.Text = ""
    barTxt.ZIndex = 74
    barTxt.Parent = barBg

    local missingLbl = Instance.new("TextLabel")
    missingLbl.Name = "Faltan"
    missingLbl.Position = UDim2.fromScale(0.08, 0.59)
    missingLbl.Size = UDim2.fromScale(0.84, 0.08)
    missingLbl.BackgroundTransparency = 1
    missingLbl.Font = Enum.Font.GothamBold
    missingLbl.TextScaled = true
    missingLbl.TextColor3 = rgb("d8ceff")
    missingLbl.Text = ""
    missingLbl.ZIndex = 72
    missingLbl.Parent = card

    local buyBtn = Instance.new("TextButton")
    buyBtn.Name = "DesbloquearYa"
    buyBtn.AnchorPoint = Vector2.new(0.5, 0)
    buyBtn.Position = UDim2.fromScale(0.5, 0.69)
    buyBtn.Size = UDim2.fromScale(0.84, 0.145)
    buyBtn.BackgroundColor3 = Color3.new(1, 1, 1)
    buyBtn.TextColor3 = rgb("141329")
    buyBtn.Font = Enum.Font.GothamBlack
    buyBtn.TextScaled = true
    buyBtn.Text = ""
    buyBtn.BorderSizePixel = 0
    buyBtn.Selectable = true
    buyBtn.ZIndex = 72
    buyBtn.Parent = card
    makeCorner(buyBtn, 11)
    makeStroke(buyBtn, "fff5dc", 1.8)
    local buyGrad = Instance.new("UIGradient")
    buyGrad.Color = ColorSequence.new(rgb("ffbf43"), rgb("e08b1b"))
    buyGrad.Rotation = 85
    buyGrad.Parent = buyBtn
    local buyPad = Instance.new("UIPadding")
    buyPad.PaddingLeft = UDim.new(0, 12)
    buyPad.PaddingRight = UDim.new(0, 12)
    buyPad.PaddingTop = UDim.new(0, 5)
    buyPad.PaddingBottom = UDim.new(0, 5)
    buyPad.Parent = buyBtn

    local laterBtn = Instance.new("TextButton")
    laterBtn.Name = "SeguirJugando"
    laterBtn.AnchorPoint = Vector2.new(0.5, 0)
    laterBtn.Position = UDim2.fromScale(0.5, 0.855)
    laterBtn.Size = UDim2.fromScale(0.54, 0.105)
    laterBtn.BackgroundColor3 = rgb("211939")
    laterBtn.TextColor3 = rgb("d8ceff")
    laterBtn.Font = Enum.Font.GothamBlack
    laterBtn.TextScaled = true
    laterBtn.Text = ""
    laterBtn.BorderSizePixel = 0
    laterBtn.Selectable = true
    laterBtn.ZIndex = 72
    laterBtn.Parent = card
    makeCorner(laterBtn, 999)
    makeStroke(laterBtn, "6e5b96", 1.3)
    local laterPad = Instance.new("UIPadding")
    laterPad.PaddingLeft = UDim.new(0, 10)
    laterPad.PaddingRight = UDim.new(0, 10)
    laterPad.PaddingTop = UDim.new(0, 3)
    laterPad.PaddingBottom = UDim.new(0, 3)
    laterPad.Parent = laterBtn

    local function hide()
        local gs = game:GetService("GuiService")
        if gs.SelectedObject and gs.SelectedObject:IsDescendantOf(overlay) then
            gs.SelectedObject = nil
        end
        overlay.Visible = false
    end

    closeBtn.Activated:Connect(hide)
    laterBtn.Activated:Connect(hide)
    overlay.Activated:Connect(hide)
    buyBtn.Activated:Connect(function()
        local def = currentKey and Desbloqueos[currentKey]
        if not def or not currentPlayer then
            hide()
            return
        end
        if catalog.simulacion then
            if currentRemote then
                currentRemote:FireServer("DesbloquearPrueba", currentKey)
            end
            hide()
        elseif catalog.ventas and def.id > 0 then
            MarketplaceService:PromptProductPurchase(currentPlayer, def.id)
            hide()
        else
            hide()
        end
    end)

    if not escBound then
        escBound = true
        UserInputService.InputBegan:Connect(function(input, processed)
            if processed then
                return
            end
            if
                (input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.ButtonB)
                and activeOverlay
                and activeOverlay.Visible
            then
                activeOverlay.Visible = false
            end
        end)
    end

    activeOverlay = overlay
    refs = {
        demoPill = demoPill,
        iconLbl = iconLbl,
        titleLbl = titleLbl,
        barFill = barFill,
        barTxt = barTxt,
        missingLbl = missingLbl,
        buyBtn = buyBtn,
        laterBtn = laterBtn,
        Desbloqueos = Desbloqueos,
        catalog = catalog,
    }
    return overlay, refs
end

function M.show(screen, p, tiendaRemote, I, unlockKey, displayName, coinCost, icon)
    local overlay, r = ensureUi(screen)
    local def = r.Desbloqueos[unlockKey]
    if not def then
        return false
    end
    local T = I and I.t
        or function(s, ...)
            return if select("#", ...) > 0 then string.format(s, ...) else s
        end
    currentKey = unlockKey
    currentRemote = tiendaRemote
    currentPlayer = p

    local have = math.max(0, p:GetAttribute("Monedas") or 0)
    local cost = math.max(1, math.floor(coinCost or def.coins or 1))
    local missing = math.max(0, cost - have)
    local pct = math.clamp(have / cost, 0, 1)

    r.demoPill.Visible = r.catalog.simulacion == true
    r.demoPill.Text = "✨ " .. T("TEST GRATIS")
    r.iconLbl.Text = icon or def.icon or "★"
    r.titleLbl.Text = T(displayName or def.nombre)
    r.barFill.Size = UDim2.fromScale(pct, 1)
    r.barTxt.Text = "◆ " .. have .. " / " .. cost
    r.missingLbl.Text = T("Te faltan %s ◆", tostring(missing))
    r.buyBtn.Text = "⚡ " .. T("DESBLOQUEAR YA • %s R$", tostring(def.precio))
    r.laterBtn.Text = T("SEGUIR JUGANDO")

    overlay.Visible = true
    local gs = game:GetService("GuiService")
    if gs:IsTenFootInterface() or UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
        gs.SelectedObject = r.buyBtn
    end
    return true
end

return M
