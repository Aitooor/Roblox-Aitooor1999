local MaterialService = game:GetService("MaterialService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TagsCatalog =
    require(ReplicatedStorage:WaitForChild("Games"):WaitForChild("EscapaPuebloTest"):WaitForChild("TagsCatalog"))
local A = require(
    game:GetService("ServerScriptService")
        :WaitForChild("Games")
        :WaitForChild("EscapaPuebloTest")
        :WaitForChild("Modules").Arte
        :Clone()
)
local C, R = CFrame.new, CFrame.Angles
local pi = math.pi
local ink, gold, bone = "180f27", "ffc45c", "fff0cd"
local colors = {
    { "8e1032", "f53640", "ffb537" },
    { "472670", "ab5cf6", "8dfaff" },
    { "175469", "58cee5", "abfff0" },
    { "5c3225", "fc7516", "ffcc44" },
    { "101a41", "4663bf", "65ffeb" },
    { "12192e", "24d8ff", "ff38b8" },
    { "1a0e29", "ff9e2c", "b94dff" },
}
local pbrTable = {
    {
        coat = "Fabric",
        coatVar = "TerciopeloCarmesi",
        trim = "Foil",
        belt = "Leather",
        sparkA = "ff3b5c",
        sparkB = "ffd369",
    },
    { coat = "Fabric", coatVar = "TelaArcana", trim = "Foil", belt = "Leather", sparkA = "c06bff", sparkB = "8dfaff" },
    { coat = "Glacier", coatVar = "HieloReal", trim = "Foil", belt = "Ice", sparkA = "7ef4ff", sparkB = "ffffff" },
    {
        coat = "WoodPlanks",
        coatVar = "CortezaCalabaza",
        trim = "Leather",
        belt = "Slate",
        sparkA = "ff8b2c",
        sparkB = "ffe066",
    },
    { coat = "Glacier", coatVar = "HieloReal", trim = "Foil", belt = "Ice", sparkA = "72fff0", sparkB = "ffd369" },
    {
        coat = "DiamondPlate",
        coatVar = "FibraCiber",
        trim = "ForceField",
        belt = "DiamondPlate",
        sparkA = "24d8ff",
        sparkB = "ff38b8",
    },
    {
        coat = "Basalt",
        coatVar = "ObsidianaVacio",
        trim = "CrackedLava",
        belt = "Basalt",
        sparkA = "b94dff",
        sparkB = "ffbf3f",
    },
}
local function applyVariant(part, name)
    if name and MaterialService:FindFirstChild(name) then
        part.MaterialVariant = name
    end
end
local partida = ReplicatedStorage:FindFirstChild("Partida")
local function levelFromXp(xp)
    return 1 + math.floor(math.sqrt(math.max(0, xp or 0) / 25))
end
local function rankInfo(level, escapes)
    local effective = math.max(
        level,
        if (escapes or 0) >= 7 then 15 elseif (escapes or 0) >= 3 then 10 elseif (escapes or 0) >= 1 then 3 else 1
    )
    if effective >= 15 then
        return "🔥", "LEYENDA 67", Color3.fromRGB(255, 110, 231)
    elseif effective >= 10 then
        return "👑", "AURA 67", Color3.fromRGB(255, 210, 87)
    elseif effective >= 6 then
        return "⚡", "CAZADOR", Color3.fromRGB(91, 255, 176)
    elseif effective >= 3 then
        return "🧭", "EXPLORADOR", Color3.fromRGB(92, 238, 255)
    end
    return "⭐", "NOVATO", Color3.fromRGB(230, 236, 255)
end
local function computeTitleOffset(p, ch, head)
    local baseTop = head.Size.Y * 0.5
    local headScale = math.clamp(math.max(head.Size.Y * 0.92, math.min(head.Size.X, head.Size.Z) * 0.86), 0.55, 1.75)
    local topY = baseTop
    local isR15Morph = ch:GetAttribute("SkinR15Id") ~= nil
    if not isR15Morph then
        local suit = p:GetAttribute("TrajeActivo") or 0
        local suitTop = ({
            [1] = 2.55,
            [2] = 2.65,
            [3] = 2.25,
            [4] = 1.95,
            [5] = 3.15,
            [6] = 2.35,
            [7] = 2.85,
            [8] = 2.75,
            [9] = 2.65,
        })[suit]
        if suitTop then
            topY = math.max(topY, suitTop * headScale)
        end
    end
    local cabeza = p:GetAttribute("Cabeza")
    if type(cabeza) == "string" and cabeza ~= "" then
        local crownScale = math.clamp(math.max(head.Size.Y, math.min(head.Size.X, head.Size.Z)) / 1.15, 0.62, 1.50)
        topY = math.max(topY, baseTop + 1.45 * crownScale)
    end
    for _, item in ch:GetChildren() do
        if item:IsA("Accessory") then
            local handle = item:FindFirstChild("Handle")
            if handle and handle:IsA("BasePart") and handle.Transparency < 0.95 then
                local rel = handle.Position.Y + handle.Size.Y * 0.5 - head.Position.Y
                if rel > baseTop and rel < 4.5 then
                    topY = math.max(topY, rel)
                end
            end
        end
    end
    return isR15Morph and math.max(1.85, topY + 1.15) or math.max(2.35, topY + 1.45)
end
local function updateTitle(p)
    local ch = p.Character
    local head = ch and ch:FindFirstChild("Head")
    if not head then
        return
    end
    local gui = head:FindFirstChild("TituloAura")
    if not gui or not gui:FindFirstChild("Stack") then
        if gui then
            gui:Destroy()
        end
        gui = Instance.new("BillboardGui")
        gui.Name = "TituloAura"
        gui.Size = UDim2.fromOffset(260, 74)
        gui.StudsOffset = Vector3.zero
        gui.MaxDistance = 42
        gui.AlwaysOnTop = false
        gui.LightInfluence = 0
        gui.Adornee = head

        local stack = Instance.new("Frame")
        stack.Name = "Stack"
        stack.AutomaticSize = Enum.AutomaticSize.XY
        stack.Size = UDim2.fromOffset(0, 0)
        stack.AnchorPoint = Vector2.new(0.5, 1)
        stack.Position = UDim2.fromScale(0.5, 1)
        stack.BackgroundTransparency = 1
        stack.BorderSizePixel = 0
        stack.Parent = gui

        local vLayout = Instance.new("UIListLayout")
        vLayout.FillDirection = Enum.FillDirection.Vertical
        vLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
        vLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
        vLayout.Padding = UDim.new(0, 3)
        vLayout.SortOrder = Enum.SortOrder.LayoutOrder
        vLayout.Parent = stack

        -- Line 1: Minecraft-style custom Robux Tag
        local tagLine = Instance.new("Frame")
        tagLine.Name = "LineaTag"
        tagLine.LayoutOrder = 1
        tagLine.AutomaticSize = Enum.AutomaticSize.X
        tagLine.Size = UDim2.fromOffset(0, 20)
        tagLine.BackgroundColor3 = Color3.fromRGB(36, 28, 16)
        tagLine.BackgroundTransparency = 0.2
        tagLine.BorderSizePixel = 0
        tagLine.Visible = false
        tagLine.Parent = stack
        Instance.new("UICorner", tagLine).CornerRadius = UDim.new(0, 6)
        local tagStroke = Instance.new("UIStroke")
        tagStroke.Name = "BordeTag"
        tagStroke.Thickness = 1.3
        tagStroke.Transparency = 0.12
        tagStroke.Parent = tagLine
        local tagPad = Instance.new("UIPadding")
        tagPad.PaddingLeft = UDim.new(0, 7)
        tagPad.PaddingRight = UDim.new(0, 7)
        tagPad.Parent = tagLine
        local tagH = Instance.new("UIListLayout")
        tagH.FillDirection = Enum.FillDirection.Horizontal
        tagH.VerticalAlignment = Enum.VerticalAlignment.Center
        tagH.HorizontalAlignment = Enum.HorizontalAlignment.Center
        tagH.Padding = UDim.new(0, 4)
        tagH.SortOrder = Enum.SortOrder.LayoutOrder
        tagH.Parent = tagLine
        local tagIcon = Instance.new("TextLabel")
        tagIcon.Name = "IconoTag"
        tagIcon.LayoutOrder = 1
        tagIcon.BackgroundTransparency = 1
        tagIcon.Size = UDim2.fromOffset(14, 16)
        tagIcon.Font = Enum.Font.GothamBold
        tagIcon.TextSize = 11
        tagIcon:SetAttribute("NoAutoI18n", true)
        tagIcon.Parent = tagLine
        local tagText = Instance.new("TextLabel")
        tagText.Name = "TextoTag"
        tagText.LayoutOrder = 2
        tagText.BackgroundTransparency = 1
        tagText.AutomaticSize = Enum.AutomaticSize.X
        tagText.Size = UDim2.fromOffset(0, 16)
        tagText.Font = Enum.Font.GothamBlack
        tagText.TextSize = 11
        tagText.TextStrokeTransparency = 0.35
        tagText.TextStrokeColor3 = Color3.fromRGB(10, 8, 22)
        tagText.Parent = tagLine

        -- Line 2: Compact [NV X] + Icono + Rango + Extra
        local pill = Instance.new("Frame")
        pill.Name = "Placa"
        pill.LayoutOrder = 2
        pill.AutomaticSize = Enum.AutomaticSize.X
        pill.Size = UDim2.fromOffset(0, 24)
        pill.BackgroundColor3 = Color3.fromRGB(18, 16, 36)
        pill.BackgroundTransparency = 0.16
        pill.BorderSizePixel = 0
        pill.Parent = stack

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(1, 0)
        corner.Parent = pill

        local stroke = Instance.new("UIStroke")
        stroke.Name = "Borde"
        stroke.Thickness = 1.5
        stroke.Transparency = 0.15
        stroke.Parent = pill

        local pad = Instance.new("UIPadding")
        pad.PaddingLeft = UDim.new(0, 7)
        pad.PaddingRight = UDim.new(0, 7)
        pad.PaddingTop = UDim.new(0, 2)
        pad.PaddingBottom = UDim.new(0, 2)
        pad.Parent = pill

        local layout = Instance.new("UIListLayout")
        layout.FillDirection = Enum.FillDirection.Horizontal
        layout.VerticalAlignment = Enum.VerticalAlignment.Center
        layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
        layout.Padding = UDim.new(0, 5)
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Parent = pill

        local levelLabel = Instance.new("TextLabel")
        levelLabel.Name = "Nivel"
        levelLabel.LayoutOrder = 1
        levelLabel.AutomaticSize = Enum.AutomaticSize.X
        levelLabel.Size = UDim2.fromOffset(0, 18)
        levelLabel.BackgroundColor3 = Color3.fromRGB(36, 32, 66)
        levelLabel.BackgroundTransparency = 0.1
        levelLabel.BorderSizePixel = 0
        levelLabel.Font = Enum.Font.GothamBlack
        levelLabel.TextSize = 10
        levelLabel.TextColor3 = Color3.fromRGB(255, 245, 220)
        levelLabel.Parent = pill
        Instance.new("UICorner", levelLabel).CornerRadius = UDim.new(1, 0)
        local levelPad = Instance.new("UIPadding")
        levelPad.PaddingLeft = UDim.new(0, 5)
        levelPad.PaddingRight = UDim.new(0, 5)
        levelPad.Parent = levelLabel

        local iconLabel = Instance.new("TextLabel")
        iconLabel.Name = "Icono"
        iconLabel.LayoutOrder = 2
        iconLabel.BackgroundTransparency = 1
        iconLabel.Size = UDim2.fromOffset(15, 18)
        iconLabel.Font = Enum.Font.GothamBold
        iconLabel.TextSize = 12
        iconLabel:SetAttribute("NoAutoI18n", true)
        iconLabel.Parent = pill

        local rankLabel = Instance.new("TextLabel")
        rankLabel.Name = "Rango"
        rankLabel.LayoutOrder = 3
        rankLabel.BackgroundTransparency = 1
        rankLabel.AutomaticSize = Enum.AutomaticSize.X
        rankLabel.Size = UDim2.fromOffset(0, 18)
        rankLabel.Font = Enum.Font.GothamBlack
        rankLabel.TextSize = 12
        rankLabel.TextStrokeTransparency = 0.35
        rankLabel.TextStrokeColor3 = Color3.fromRGB(10, 8, 22)
        rankLabel.Parent = pill

        local extraLabel = Instance.new("TextLabel")
        extraLabel.Name = "Extra"
        extraLabel.LayoutOrder = 4
        extraLabel.AutomaticSize = Enum.AutomaticSize.X
        extraLabel.Size = UDim2.fromOffset(0, 18)
        extraLabel.BackgroundColor3 = Color3.fromRGB(48, 28, 22)
        extraLabel.BackgroundTransparency = 0.15
        extraLabel.BorderSizePixel = 0
        extraLabel.Font = Enum.Font.GothamBlack
        extraLabel.TextSize = 10
        extraLabel:SetAttribute("NoAutoI18n", true)
        extraLabel.Parent = pill
        Instance.new("UICorner", extraLabel).CornerRadius = UDim.new(1, 0)
        local extraPad = Instance.new("UIPadding")
        extraPad.PaddingLeft = UDim.new(0, 5)
        extraPad.PaddingRight = UDim.new(0, 5)
        extraPad.Parent = extraLabel

        -- Line 3: Minecraft-style slim Status subtitle
        local statusLine = Instance.new("Frame")
        statusLine.Name = "LineaEstado"
        statusLine.LayoutOrder = 3
        statusLine.AutomaticSize = Enum.AutomaticSize.X
        statusLine.Size = UDim2.fromOffset(0, 18)
        statusLine.BackgroundColor3 = Color3.fromRGB(12, 11, 24)
        statusLine.BackgroundTransparency = 0.34
        statusLine.BorderSizePixel = 0
        statusLine.Visible = false
        statusLine.Parent = stack
        Instance.new("UICorner", statusLine).CornerRadius = UDim.new(0, 5)
        local statusPad = Instance.new("UIPadding")
        statusPad.PaddingLeft = UDim.new(0, 7)
        statusPad.PaddingRight = UDim.new(0, 7)
        statusPad.Parent = statusLine
        local statusH = Instance.new("UIListLayout")
        statusH.FillDirection = Enum.FillDirection.Horizontal
        statusH.VerticalAlignment = Enum.VerticalAlignment.Center
        statusH.HorizontalAlignment = Enum.HorizontalAlignment.Center
        statusH.Padding = UDim.new(0, 4)
        statusH.SortOrder = Enum.SortOrder.LayoutOrder
        statusH.Parent = statusLine
        local statusIcon = Instance.new("TextLabel")
        statusIcon.Name = "IconoEstado"
        statusIcon.LayoutOrder = 1
        statusIcon.BackgroundTransparency = 1
        statusIcon.Size = UDim2.fromOffset(14, 15)
        statusIcon.Font = Enum.Font.GothamBold
        statusIcon.TextSize = 11
        statusIcon:SetAttribute("NoAutoI18n", true)
        statusIcon.Parent = statusLine
        local statusText = Instance.new("TextLabel")
        statusText.Name = "TextoEstado"
        statusText.LayoutOrder = 2
        statusText.BackgroundTransparency = 1
        statusText.AutomaticSize = Enum.AutomaticSize.X
        statusText.Size = UDim2.fromOffset(0, 15)
        statusText.Font = Enum.Font.GothamBold
        statusText.TextSize = 11
        statusText.TextStrokeTransparency = 0.45
        statusText.TextStrokeColor3 = Color3.fromRGB(8, 6, 18)
        statusText.Parent = statusLine

        gui.Parent = head
    end
    local stats = p:FindFirstChild("leaderstats")
    local escapesVal = stats and stats:FindFirstChild("Escapes")
    local escapes = escapesVal and escapesVal.Value or 0
    local streak = p:GetAttribute("RachaEscapes") or 0
    local lvl = levelFromXp(p:GetAttribute("XP") or 0)
    local icon, title, color = rankInfo(lvl, escapes)

    local stack = gui:FindFirstChild("Stack")
    if stack then
        local tagLine = stack:FindFirstChild("LineaTag")
        local tagDef = TagsCatalog.getTag(p:GetAttribute("TagActivo"))
        if tagLine then
            if tagDef then
                tagLine.Visible = true
                tagLine.BackgroundColor3 = Color3.fromHex(tagDef.bg)
                local b = tagLine:FindFirstChild("BordeTag")
                if b then
                    b.Color = Color3.fromHex(tagDef.color)
                end
                local ti = tagLine:FindFirstChild("IconoTag")
                if ti then
                    ti.Text = tagDef.icon
                end
                local tt = tagLine:FindFirstChild("TextoTag")
                if tt then
                    tt.Text = tagDef.label
                    tt.TextColor3 = Color3.fromHex(tagDef.color)
                end
            else
                tagLine.Visible = false
            end
        end

        local pill = stack:FindFirstChild("Placa")
        if pill then
            local stroke = pill:FindFirstChild("Borde")
            if stroke then
                stroke.Color = color
            end
            local levelLabel = pill:FindFirstChild("Nivel")
            if levelLabel then
                levelLabel.Text = "NV " .. tostring(lvl)
            end
            local iconLabel = pill:FindFirstChild("Icono")
            if iconLabel then
                iconLabel.Text = icon
            end
            local rankLabel = pill:FindFirstChild("Rango")
            if rankLabel then
                rankLabel.Text = title
                rankLabel.TextColor3 = color
            end
            local extraLabel = pill:FindFirstChild("Extra")
            if extraLabel then
                if streak >= 2 then
                    extraLabel.Visible = true
                    extraLabel.Text = "🔥×" .. streak
                    extraLabel.TextColor3 = Color3.fromRGB(255, 178, 78)
                    extraLabel.BackgroundColor3 = Color3.fromRGB(58, 30, 18)
                elseif escapes >= 1 then
                    extraLabel.Visible = true
                    extraLabel.Text = "🏆 " .. escapes
                    extraLabel.TextColor3 = Color3.fromRGB(255, 224, 118)
                    extraLabel.BackgroundColor3 = Color3.fromRGB(44, 36, 20)
                else
                    extraLabel.Visible = false
                end
            end
        end

        local statusLine = stack:FindFirstChild("LineaEstado")
        local statusDef = TagsCatalog.getStatus(p:GetAttribute("EstadoActivo"))
        if statusLine then
            if statusDef then
                statusLine.Visible = true
                local si = statusLine:FindFirstChild("IconoEstado")
                if si then
                    si.Text = statusDef.icon
                end
                local st = statusLine:FindFirstChild("TextoEstado")
                if st then
                    st.Text = statusDef.label
                    st.TextColor3 = Color3.fromHex(statusDef.color)
                end
            else
                statusLine.Visible = false
            end
        end
    end
    gui.StudsOffset = Vector3.zero
    gui.StudsOffsetWorldSpace = Vector3.new(0, computeTitleOffset(p, ch, head), 0)
    local inPlaza = partida ~= nil and partida:GetAttribute("Fase") == "Plaza"
    local hidden = p:GetAttribute("EnCiudad") == true
        or p:GetAttribute("EnCeredy") == true
        or p:GetAttribute("Oculto") == true
    gui.Enabled = inPlaza and not hidden
end
local function watchPlayer(p)
    local function bindCharacter(ch)
        if not ch or ch:GetAttribute("_TituloBound") then
            return
        end
        ch:SetAttribute("_TituloBound", true)
        ch.ChildAdded:Connect(function(child)
            if child:IsA("Accessory") or child.Name == "Disfraz" then
                task.defer(updateTitle, p)
            end
        end)
        ch.ChildRemoved:Connect(function(child)
            if child:IsA("Accessory") or child.Name == "Disfraz" then
                task.defer(updateTitle, p)
            end
        end)
        if ch:FindFirstChild("Head") or ch:WaitForChild("Head", 5) then
            updateTitle(p)
        end
    end
    p.CharacterAdded:Connect(function(ch)
        task.spawn(bindCharacter, ch)
    end)
    for _, attr in
        { "XP", "RachaEscapes", "EnCiudad", "EnCeredy", "Oculto", "TagActivo", "EstadoActivo", "Cabeza", "TrajeActivo" }
    do
        p:GetAttributeChangedSignal(attr):Connect(function()
            updateTitle(p)
        end)
    end
    task.spawn(function()
        local stats = p:WaitForChild("leaderstats", 15)
        local escapes = stats and stats:WaitForChild("Escapes", 15)
        if escapes then
            escapes.Changed:Connect(function()
                updateTitle(p)
            end)
            updateTitle(p)
        end
    end)
    if p.Character then
        task.spawn(bindCharacter, p.Character)
    end
end
for _, p in Players:GetPlayers() do
    watchPlayer(p)
end
Players.PlayerAdded:Connect(watchPlayer)
task.spawn(function()
    local state = partida or ReplicatedStorage:WaitForChild("Partida", 30)
    if not state then
        return
    end
    partida = state
    local function refreshAll()
        for _, p in Players:GetPlayers() do
            updateTitle(p)
        end
    end
    state:GetAttributeChangedSignal("Fase"):Connect(refreshAll)
    refreshAll()
end)
return function(ch, id, preview)
    local old = ch:FindFirstChild("Disfraz")
    if old then
        old:Destroy()
    end
    for _, item in ch:GetChildren() do
        if item:IsA("Accessory") and item:GetAttribute("Disfraz3D") == true then
            item:Destroy()
        end
    end
    local origShirt = ch:GetAttribute("OrigShirtTemplate")
    local origPants = ch:GetAttribute("OrigPantsTemplate")
    if origShirt ~= nil then
        local s = ch:FindFirstChildOfClass("Shirt")
        if origShirt == "" then
            if s and s:GetAttribute("Disfraz3D") == true then
                s:Destroy()
            end
        elseif s then
            s.ShirtTemplate = origShirt
        end
        ch:SetAttribute("OrigShirtTemplate", nil)
    end
    if origPants ~= nil then
        local pt = ch:FindFirstChildOfClass("Pants")
        if origPants == "" then
            if pt and pt:GetAttribute("Disfraz3D") == true then
                pt:Destroy()
            end
        elseif pt then
            pt.PantsTemplate = origPants
        end
        ch:SetAttribute("OrigPantsTemplate", nil)
    end
    local head = ch:FindFirstChild("Head")
    local body = ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso")
    if not head or not body then
        return
    end
    local oldAuraAtt = body:FindFirstChild("AuraTrajeAtt")
    if oldAuraAtt then
        oldAuraAtt:Destroy()
    end
    for _, item in ch:GetChildren() do
        if item:IsA("Accessory") and item:FindFirstChild("Handle") then
            local part = item.Handle
            local prev = part:GetAttribute("Antes")
            if id == 0 and prev then
                part.Transparency = prev
                part:SetAttribute("Antes", nil)
            elseif id ~= 0 and (part.Position - head.Position).Magnitude < 2.6 and not prev then
                part:SetAttribute("Antes", part.Transparency)
                part.Transparency = 1
            end
        end
    end
    if id == 0 or not head or not body then
        return
    end
    local headScale = math.clamp(math.max(head.Size.Y * 0.92, math.min(head.Size.X, head.Size.Z) * 0.86), 0.55, 1.75)
    local refH = body.Name == "UpperTorso" and 1.65 or 2.0
    local bodyScale = math.clamp(math.max(body.Size.X / 2.0, body.Size.Y / refH, body.Size.Z / 1.05), 0.55, 1.75)
    local trajes3D = ReplicatedStorage:FindFirstChild("Trajes3D")
    local suitFolder = trajes3D and trajes3D:FindFirstChild(tostring(id))
    if suitFolder then
        local hum = ch:FindFirstChildOfClass("Humanoid")
        local ropa = suitFolder:FindFirstChild("Ropa")
        if ropa then
            for _, item in ropa:GetChildren() do
                if item:IsA("Accessory") then
                    local clone = item:Clone()
                    clone:SetAttribute("Disfraz3D", true)
                    if not preview and hum then
                        hum:AddAccessory(clone)
                    else
                        clone.Parent = ch
                    end
                elseif item:IsA("Shirt") then
                    local cur = ch:FindFirstChildOfClass("Shirt")
                    if cur then
                        ch:SetAttribute("OrigShirtTemplate", cur.ShirtTemplate)
                        cur.ShirtTemplate = item.ShirtTemplate
                    else
                        ch:SetAttribute("OrigShirtTemplate", "")
                        local clone = item:Clone()
                        clone:SetAttribute("Disfraz3D", true)
                        clone.Parent = ch
                    end
                elseif item:IsA("Pants") then
                    local cur = ch:FindFirstChildOfClass("Pants")
                    if cur then
                        ch:SetAttribute("OrigPantsTemplate", cur.PantsTemplate)
                        cur.PantsTemplate = item.PantsTemplate
                    else
                        ch:SetAttribute("OrigPantsTemplate", "")
                        local clone = item:Clone()
                        clone:SetAttribute("Disfraz3D", true)
                        clone.Parent = ch
                    end
                end
            end
        end
        local model3D = A.model(ch, "Disfraz")
        local accesorios = suitFolder:FindFirstChild("Accesorios")
        if accesorios then
            for _, item in accesorios:GetChildren() do
                local attachTo = item:GetAttribute("AttachTo")
                if type(attachTo) ~= "string" or attachTo == "" then
                    attachTo = "Head"
                end
                local base = if attachTo == "Head"
                    then head
                    elseif attachTo == "UpperTorso" or attachTo == "Torso" then body
                    else ch:FindFirstChild(attachTo)
                if base and base:IsA("BasePart") then
                    local clone = item:Clone()
                    local offset = item:GetAttribute("Offset")
                    if typeof(offset) ~= "CFrame" then
                        offset = CFrame.new()
                    end
                    local scale = if attachTo == "Head" then headScale else bodyScale
                    local targetHeight = item:GetAttribute("TargetHeight")
                    local scaleFactor = scale
                    if clone:IsA("Model") then
                        local _, boxSize = clone:GetBoundingBox()
                        if type(targetHeight) == "number" and boxSize.Y > 0.01 then
                            scaleFactor = (targetHeight / boxSize.Y) * scale
                        end
                        clone:ScaleTo(clone:GetScale() * scaleFactor)
                        clone:PivotTo(base.CFrame * offset)
                    elseif clone:IsA("BasePart") then
                        if type(targetHeight) == "number" and clone.Size.Y > 0.01 then
                            scaleFactor = (targetHeight / clone.Size.Y) * scale
                        end
                        clone.Size *= scaleFactor
                        clone.CFrame = base.CFrame * offset
                    end
                    clone.Parent = model3D
                    local parts = {}
                    if clone:IsA("BasePart") then
                        table.insert(parts, clone)
                    else
                        for _, desc in clone:GetDescendants() do
                            if desc:IsA("BasePart") then
                                table.insert(parts, desc)
                            end
                        end
                    end
                    for _, part in parts do
                        part.CanCollide = false
                        part.Massless = true
                        part.Anchored = preview == true
                        if not preview then
                            local joint = Instance.new("WeldConstraint")
                            joint.Part0 = base
                            joint.Part1 = part
                            joint.Parent = part
                        end
                    end
                end
            end
        end
        if not preview then
            local aura = Instance.new("ParticleEmitter")
            aura.Name = "AuraTraje"
            aura.Rate = 4
            aura.Lifetime = NumberRange.new(0.8, 1.4)
            aura.Speed = NumberRange.new(0.4, 1.1)
            aura.Size = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.22),
                NumberSequenceKeypoint.new(0.5, 0.36),
                NumberSequenceKeypoint.new(1, 0),
            })
            aura.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.35),
                NumberSequenceKeypoint.new(1, 1),
            })
            aura.LightEmission = 0.85
            aura.Color = ColorSequence.new(Color3.fromHex("ff385c"), Color3.fromHex("ffd369"))
            local att = Instance.new("Attachment")
            att.Name = "AuraTrajeAtt"
            att.Parent = body
            aura.Parent = att
        end
        model3D.WorldPivot = body.CFrame
        return model3D
    end
    local model = A.model(ch, "Disfraz")
    local coat, trim, jewel = table.unpack(colors[id])
    local pbr = pbrTable[id] or pbrTable[1]
    local function tailor(base, scale)
        local raw = A.kit(model, base.CFrame * C(0, 0, 0) * R(0, pi, 0), scale)
        return function(...)
            local part = raw(...)
            if part.Material == Enum.Material[pbr.coat] then
                applyVariant(part, pbr.coatVar)
            end
            if not preview then
                part.Anchored = false
                part.Massless = true
                local joint = Instance.new("WeldConstraint")
                joint.Parent = part
                joint.Part0 = base
                joint.Part1 = part
            end
            return part
        end
    end
    local b = tailor(head, headScale)
    local q = tailor(body, bodyScale)
    local function gem(base, x, y, z, size, color)
        return base("Gema", x, y, z, size, size, 0.12, color, "Neon", R(0, 0, pi / 4))
    end
    local function orb(base, x, y, z, w, h, d, c, mat)
        return base("Óvalo", x, y, z, w, h, d, c, mat, nil, false, "Ball")
    end
    local function cap(y, r, h, c, x)
        return A.disc(b, "Sombrero", x or 0, y, 0, r, h, c, "Fabric")
    end
    -- Pechera, cuello, hombreras, abrigo y puños articulados con materiales PBR.
    local chest = q("Casaca", 0, -0.21, 0, 2.13, 1.83, 1.31, coat, pbr.coat)
    applyVariant(chest, pbr.coatVar)
    q("Faja", 0, -0.91, 0, 2.17, 0.32, 1.37, ink, pbr.belt)
    q("Broche", 0, -0.92, 0.73, 0.51, 0.33, 0.13, gold, "Foil")
    q("Paño", 0, 0.42, -0.48, 2.28, 0.71, 0.57, trim, pbr.trim, R(-0.39, 0, 0))
    for _, s in { -1, 1 } do
        q("Solapa", s * 0.41, 0.1, 0.72, 0.56, 1.39, 0.13, trim, pbr.trim, R(0, 0, -s * 0.52))
        q("Bordado", s * 0.59, 0.07, 0.81, 0.072, 1.42, 0.08, jewel, "Foil", R(0, 0, -s * 0.52))
        local pad = q("Hombrera", s * 1.19, 0.51, 0.03, 0.74, 0.45, 1.28, coat, pbr.coat, R(0, 0, -s * 0.19))
        applyVariant(pad, pbr.coatVar)
        q("Charretera", s * 1.24, 0.56, 0.63, 0.61, 0.15, 0.16, jewel, pbr.trim, R(0, 0, -s * 0.19))
        local side = s > 0 and "Left" or "Right"
        local arm = ch:FindFirstChild(side .. "LowerArm") or ch:FindFirstChild(side .. " Arm")
        if arm then
            local sleeve = tailor(arm, math.clamp(math.max(arm.Size.X, arm.Size.Z), 0.45, 1.65))
            local cuff = sleeve("Brazal", 0, -0.13, 0, 1.05, 0.54, 1.11, coat, pbr.coat)
            applyVariant(cuff, pbr.coatVar)
            sleeve("Ribete", 0, -0.37, 0, 1.1, 0.13, 1.15, jewel, "Foil")
        end
    end
    for k = -2, 2 do
        local h = 2.47 + math.abs(k) * 0.14
        local x = k * 0.51
        local flap = q(
            "Faldón",
            x,
            -0.83,
            -0.89,
            0.57,
            h,
            0.19,
            k % 2 == 0 and coat or trim,
            k % 2 == 0 and pbr.coat or pbr.trim,
            R(0.18, 0, 0.09 * k)
        )
        if k % 2 == 0 then
            applyVariant(flap, pbr.coatVar)
        end
        q("Banda", x + 0.057 * k, -0.81 - h * 0.44, -1.13, 0.54, 0.13, 0.14, jewel, "Foil", R(0.18, 0, 0.09 * k))
    end
    local chestGem = gem(q, 0, 0.37, 0.89, 0.39, jewel)
    if not preview then
        local sp = Instance.new("ParticleEmitter")
        sp.Name = "AuraTraje"
        sp.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromHex(pbr.sparkA)),
            ColorSequenceKeypoint.new(1, Color3.fromHex(pbr.sparkB)),
        })
        sp.LightEmission = 0.85
        sp.Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.13),
            NumberSequenceKeypoint.new(0.6, 0.08),
            NumberSequenceKeypoint.new(1, 0),
        })
        sp.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.2),
            NumberSequenceKeypoint.new(1, 1),
        })
        sp.Lifetime = NumberRange.new(0.65, 1.05)
        sp.Rate = 5
        sp.Speed = NumberRange.new(0.5, 1.2)
        sp.SpreadAngle = Vector2.new(140, 140)
        sp.Drag = 2.0
        sp.Parent = chestGem
    end
    if id == 1 then
        -- Antifaz de cuervo con pico de oro y galera.
        orb(b, 0, 0.04, 0, 2.19, 1.89, 2.12, ink, "Fabric")
        cap(0.72, 1.54, 0.17, ink)
        cap(1.27, 0.95, 1.02, coat)
        cap(1.81, 1.03, 0.14, trim)
        cap(0.98, 0.99, 0.28, trim)
        gem(b, 0, 0.99, 1.02, 0.29, gold)
        for _, s in { -1, 1 } do
            A.face(b, "Monóculo", s * 0.47, 0.19, 0.95, 0.415, 0.14, gold, "Metal")
            A.face(b, "Cristal", s * 0.47, 0.19, 1.07, 0.336, 0.12, "53152c")
            orb(b, s * 0.47, 0.19, 1.17, 0.12, 0.34, 0.09, "ff492f", "Neon")
            b("Ceja", s * 0.52, 0.57, 1.17, 0.91, 0.115, 0.17, gold, "Metal", R(0, 0, s * 0.22))
            q("Cuello", s * 0.95, 0.94, -0.49, 0.49, 1.47, 0.32, coat, "Fabric", R(0, 0, -s * 0.36))
        end
        for j = 1, 4 do
            b(
                "Pico",
                0,
                -0.038 - 0.094 * j,
                1.03 + 0.14 * j,
                0.65 - j * 0.117,
                0.44 - j * 0.057,
                0.27,
                "ef9f43",
                "Metal",
                R(0.34, 0, 0)
            )
            b(
                "Pluma",
                -0.71 - j * 0.09,
                1.31 + j * 0.15,
                0.47,
                0.19,
                0.79,
                0.16,
                j % 2 == 0 and trim or "eeaf59",
                "Fabric",
                R(0, 0, 0.61)
            )
        end
    elseif id == 2 then
        -- Sombrero torcido con media luna, trenzas y frascos.
        orb(b, 0, 0.06, 0, 2.21, 1.82, 2.09, "251938", "Fabric")
        cap(0.69, 1.63, 0.15, coat)
        cap(0.77, 1.68, 0.06, trim)
        for k = 0, 5 do
            cap(0.88 + k * 0.224, 1.03 - k * 0.15, 0.29, coat, -0.022 * k * k)
        end
        cap(0.99, 1.04, 0.23, trim)
        A.face(b, "Luna", 0, 1.27, 1.04, 0.34, 0.075, gold, "Neon")
        A.face(b, "Sombra", 0.13, 1.36, 1.086, 0.29, 0.07, coat)
        for _, s in { -1, 1 } do
            orb(b, 0.41 * s, 0.11, 0.974, 0.26, 0.41, 0.14, jewel, "Neon")
            for k = 1, 4 do
                orb(
                    b,
                    s * (0.91 + 0.07 * (k % 2)),
                    0.55 - k * 0.31,
                    0.54,
                    0.49,
                    0.51,
                    0.54,
                    k % 2 == 0 and "9459cf" or "613490",
                    "Fabric"
                )
            end
            gem(b, s * 0.96, -0.85, 0.59, 0.24, gold)
            orb(q, 0.77 * s, -0.76, 0.81, 0.31, 0.36, 0.29, jewel, "Neon")
            q("Tapón", 0.77 * s, -0.55, 0.81, 0.19, 0.13, 0.19, gold, "Wood")
        end
        b("Sonrisa", 0, -0.36, 0.996, 0.35, 0.049, 0.064, trim)
    elseif id == 3 then
        -- Corona de hielo, máscara de calavera de mármol y bufanda.
        orb(b, 0, 0.14, -0.09, 2.39, 2.23, 2.21, coat, "Glacier")
        orb(b, 0, 0.04, 0.55, 1.95, 1.72, 1.29, bone, "Marble")
        for _, s in { -1, 1 } do
            orb(b, 0.408 * s, 0.16, 1.11, 0.64, 0.61, 0.22, ink, "Slate")
            gem(b, s * 0.408, 0.155, 1.25, 0.195, jewel)
            for k = 1, 3 do
                q(
                    "Cristal",
                    s * (1.07 + k * 0.159),
                    0.66 + 0.12 * k,
                    -0.41,
                    0.27,
                    1.41,
                    0.35,
                    k == 2 and jewel or trim,
                    "Ice",
                    R(0, 0, -s * (0.14 + 0.17 * k))
                )
            end
        end
        for k = -2, 2 do
            b("Corona", k * 0.41, 1.12 - 0.085 * math.abs(k), 0.61, 0.28, 0.74, 0.29, trim, "Ice")
            gem(b, k * 0.41, 1.53 - 0.085 * math.abs(k), 0.67, 0.24, jewel)
            b("Dientes", k * 0.201, -0.51, 1.08, 0.153, 0.34, 0.19, bone, "Marble")
        end
        cap(0.89, 1.09, 0.25, gold)
        gem(b, 0, 1.09, 1.14, 0.3, ink)
        A.disc(q, "Gola", 0, 0.73, 0, 1.17, 0.28, trim, "Ice")
    elseif id == 5 then
        -- Ciervo de Medianoche. Cornamenta de hielo y máscara con filigrana dorada.
        orb(b, 0, 0.09, 0, 2.21, 2.02, 2.05, coat, "Fabric")
        orb(b, 0, -0.27, 0.91, 1.38, 0.96, 0.79, "d9eaff")
        orb(b, 0, -0.13, 1.29, 0.48, 0.32, 0.23, "ff4a74", "Neon")
        gem(b, 0, 0.63, 0.99, 0.38, gold)
        for _, s in { -1, 1 } do
            b("Oreja", 1.06 * s, 0.57, 0, 0.47, 0.98, 0.39, trim, "Fabric", R(0, 0, -s * 0.96))
            b("Interior", 1.06 * s, 0.57, 0.2, 0.29, 0.64, 0.09, "dbcbff", nil, R(0, 0, -s * 0.96))
            b("Órbita", 0.52 * s, 0.19, 0.97, 0.68, 0.47, 0.16, gold, "Metal", R(0, 0, s * 0.27))
            b("Máscara", 0.52 * s, 0.19, 1.09, 0.55, 0.38, 0.12, ink, nil, R(0, 0, s * 0.27))
            b("Luz", 0.52 * s, 0.2, 1.17, 0.35, 0.13, 0.08, jewel, "Neon", R(0, 0, s * 0.27))
            b("Asta", 0.92 * s, 1.31, -0.09, 0.22, 1.92, 0.26, "ceeaff", "Metal", R(0, 0, -s * 0.61))
            for j = 1, 3 do
                local x = s * (0.61 + 0.31 * j)
                local y = 1.31 + 0.28 * j
                b("Hielo", x, y, 0, 0.16, 0.79, 0.21, "d7f5ff", "Ice", R(0, 0, 0.16 * s))
                gem(b, x, y + 0.4, 0.1, 0.17, jewel)
            end
            for k = 1, 3 do
                orb(q, s * (0.81 + 0.29 * k), 0.72 - 0.07 * k, 0.02, 0.64, 0.59, 1.35, "d5ecff", "Glacier")
            end
            orb(q, s * 0.81, -0.74, 0.78, 0.27, 0.27, 0.27, gold, "Foil")
        end
        A.disc(q, "Bufanda", 0, 0.73, 0, 1.21, 0.33, "de294c", "Leather")
    elseif id == 6 then
        -- Sombra Neón: casco cyberpunk de carbono con visor angular cian/magenta y reactor.
        local helm = orb(b, 0, 0.08, 0, 2.26, 2.12, 2.20, coat, "DiamondPlate")
        applyVariant(helm, pbr.coatVar)
        b("VisorBase", 0, 0.16, 0.94, 1.72, 0.66, 0.46, "0b1020", "Metal")
        b("Visor", 0, 0.16, 1.15, 1.56, 0.38, 0.16, trim, "Neon")
        b("VisorLinea", 0, 0.16, 1.24, 1.28, 0.09, 0.06, jewel, "Neon")
        b("Cresta", 0, 1.12, -0.05, 0.24, 0.54, 1.92, trim, "Neon")
        for _, s in { -1, 1 } do
            b("CuernoCiber", s * 0.86, 1.18, 0.10, 0.22, 1.05, 0.26, coat, "DiamondPlate", R(-0.22, 0, -s * 0.38))
            b("CuernoLuz", s * 0.96, 1.46, 0.20, 0.12, 0.58, 0.16, jewel, "Neon", R(-0.22, 0, -s * 0.38))
            b("Audifono", s * 1.12, 0.14, 0, 0.26, 0.74, 0.74, trim, "Foil")
            b("AudifonoLuz", s * 1.24, 0.14, 0, 0.08, 0.48, 0.48, jewel, "Neon")
            q("EscudoNeon", s * 1.32, 0.62, 0.04, 0.22, 0.78, 1.38, trim, "ForceField", R(0, 0, -s * 0.28))
        end
        q("ReactorMarco", 0, 0.36, 0.76, 0.82, 0.82, 0.16, "0b1020", "Metal", R(0, 0, pi / 4))
        q("ReactorNucleo", 0, 0.36, 0.84, 0.50, 0.50, 0.14, trim, "Neon", R(0, 0, pi / 4))
        A.disc(q, "CuelloCiber", 0, 0.76, 0, 1.18, 0.28, trim, "ForceField")
    elseif id == 7 then
        -- Señor del Vacío: yelmo de obsidiana, cuernos curvos, ojos amatista y halo dorado flotante.
        local helm = orb(b, 0, 0.10, 0, 2.34, 2.18, 2.24, coat, "Basalt")
        applyVariant(helm, pbr.coatVar)
        b("GrietaFrente", 0, 0.56, 1.02, 0.22, 0.72, 0.14, trim, "CrackedLava")
        for _, s in { -1, 1 } do
            b("OjoVacio", s * 0.44, 0.18, 1.08, 0.54, 0.22, 0.14, jewel, "Neon", R(0, 0, s * 0.26))
            b("CuernoObs1", s * 0.92, 0.96, -0.05, 0.34, 1.02, 0.34, coat, "Basalt", R(-0.18, 0, -s * 0.55))
            b("CuernoObs2", s * 1.24, 1.62, 0.08, 0.24, 0.96, 0.24, trim, "CrackedLava", R(0.12, 0, -s * 0.22))
            gem(b, s * 1.32, 2.08, 0.12, 0.24, jewel)
            q("PuntaCuello", s * 1.02, 1.04, -0.44, 0.46, 1.56, 0.28, coat, "Basalt", R(0.12, 0, -s * 0.32))
            q("VetaHombro", s * 1.28, 0.58, 0.06, 0.62, 0.16, 1.30, trim, "CrackedLava", R(0, 0, -s * 0.20))
        end
        -- Corona-halo dorada flotante
        A.disc(b, "HaloOro", 0, 1.72, 0, 1.22, 0.14, gold, "Foil")
        A.disc(b, "HaloCentro", 0, 1.72, 0, 0.88, 0.16, jewel, "Neon")
        for k = 0, 5 do
            local ang = k * pi / 3
            gem(b, 1.16 * math.cos(ang), 1.88, 1.16 * math.sin(ang), 0.22, gold)
        end
        A.disc(q, "GolaVacio", 0, 0.74, 0, 1.24, 0.30, trim, "CrackedLava")
    else
        -- Calabaza acanalada con sonrisa tallada y espigas.
        for j = 1, 10 do
            local a = j * pi / 5
            orb(
                b,
                0.69 * math.cos(a),
                0.08,
                0.69 * math.sin(a),
                1.01,
                2.09,
                1.01,
                j % 2 == 0 and "df5314" or trim,
                j % 2 == 0 and "CrackedLava" or "WoodPlanks"
            )
        end
        b("Tallo", 0.1, 1.24, 0, 0.34, 0.74, 0.37, "517136", "WoodPlanks", R(0, 0, -0.32))
        orb(b, -0.37, 1.16, 0.1, 0.91, 0.25, 0.56, "84ad48", "LeafyGrass")
        for _, s in { -1, 1 } do
            b("Ojo", s * 0.465, 0.24, 1.13, 0.62, 0.34, 0.17, ink, "Slate", R(0, 0, s * 0.33))
            b("Ascua", s * 0.465, 0.22, 1.237, 0.43, 0.19, 0.075, jewel, "Neon", R(0, 0, s * 0.33))
            for k = 1, 4 do
                q(
                    "Paja",
                    s * (1.02 + 0.141 * k),
                    0.74 + 0.058 * k,
                    -0.24,
                    0.125,
                    0.97,
                    0.18,
                    k % 2 == 0 and "edbf63" or "c78938",
                    "WoodPlanks",
                    R(0, 0, -s * 0.19 * k)
                )
            end
        end
        for j = -3, 3 do
            b(
                "Boca",
                j * 0.213,
                -0.51 + j * j * 0.029,
                1.13 - j * j * 0.018,
                0.236,
                j % 2 == 0 and 0.19 or 0.29,
                0.125,
                ink,
                "Slate"
            )
            if j % 2 == 0 then
                b("Diente", j * 0.213, -0.51 + j * j * 0.029, 1.22 - j * j * 0.018, 0.115, 0.144, 0.076, jewel, "Neon")
            end
        end
        A.disc(q, "Bufanda", 0, 0.7, 0, 1.12, 0.36, "557433", "Leather")
    end
    model.WorldPivot = body.CFrame
    return model
end
