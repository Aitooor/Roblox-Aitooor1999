--!strict
-- Glossy 2-column arcade icon tile sidebar for GrowBrainrotEgg HUD (mobile-safe spacing).

local UiTheme = require(script.Parent.UiTheme)

local HudBar = {}

local function makeTile(parent: Instance, id: string, icon: string, caption: string, color: Color3, order: number)
    local btn = Instance.new("TextButton")
    btn.Name, btn.LayoutOrder, btn.Text, btn.AutoButtonColor = id, order, "", false
    btn.BackgroundColor3, btn.ClipsDescendants, btn.Parent = color, true, parent
    UiTheme.corner(btn, 12)
    UiTheme.stroke(btn, color:Lerp(Color3.new(1, 1, 1), 0.48), 2)
    UiTheme.gloss(btn, color)

    local ico = Instance.new("TextLabel")
    ico.Size, ico.Position = UDim2.fromScale(1, 0.58), UDim2.fromOffset(0, 2)
    ico.BackgroundTransparency, ico.Font, ico.TextScaled = 1, Enum.Font.GothamBlack, true
    ico.Text, ico.ZIndex, ico.Parent = icon, 3, btn

    local lbl = Instance.new("TextLabel")
    lbl.Size, lbl.Position = UDim2.new(1, -6, 0.36, 0), UDim2.new(0, 3, 0.61, 0)
    lbl.BackgroundTransparency, lbl.Font, lbl.TextScaled = 1, Enum.Font.GothamBlack, true
    lbl.TextColor3, lbl.TextStrokeTransparency = UiTheme.TEXT, 0.25
    lbl.TextStrokeColor3, lbl.ZIndex = Color3.fromRGB(16, 10, 34), 3
    lbl.Text, lbl.Parent = string.upper(caption), btn

    local dot = Instance.new("Frame")
    dot.Size, dot.AnchorPoint = UDim2.fromOffset(11, 11), Vector2.new(1, 0)
    dot.Position, dot.BackgroundColor3 = UDim2.new(1, -3, 0, 3), UiTheme.GOLD
    dot.BorderSizePixel, dot.Visible, dot.ZIndex, dot.Parent = 0, false, 4, btn
    UiTheme.corner(dot, 99)
    UiTheme.stroke(dot, Color3.fromRGB(24, 16, 48), 1.5)
    return btn, dot
end

function HudBar.build(gui: ScreenGui, t: (string) -> string, onOpen: (string) -> ())
    local bar = Instance.new("Frame")
    bar.Name, bar.AnchorPoint = "EggTabs", Vector2.new(0, 0.5)
    bar.Position, bar.BackgroundTransparency, bar.Parent = UDim2.new(0, 12, 0.5, 0), 1, gui

    local tabs = {
        { id = "tools", icon = "⛏️", label = t("tools"), color = Color3.fromRGB(58, 128, 224) },
        { id = "eggs", icon = "🥚", label = t("eggs"), color = Color3.fromRGB(52, 198, 132) },
        { id = "fuse", icon = "⚡", label = t("fuse"), color = Color3.fromRGB(218, 86, 255) },
        { id = "book", icon = "📖", label = t("collection"), color = Color3.fromRGB(154, 86, 238) },
        { id = "rebirth", icon = "🔄", label = t("rebirth"), color = Color3.fromRGB(238, 142, 42) },
        { id = "avatars", icon = "🎭", label = t("avatars"), color = Color3.fromRGB(232, 72, 174) },
        { id = "store", icon = "🛒", label = t("store"), color = Color3.fromRGB(242, 184, 38) },
        { id = "rewards", icon = "🎁", label = t("rewards"), color = Color3.fromRGB(64, 206, 232) },
        { id = "trade", icon = "🤝", label = t("trade"), color = Color3.fromRGB(92, 208, 92) },
    }
    local buttons: { TextButton } = {}
    local badges: { [string]: Frame } = {}
    for i, item in ipairs(tabs) do
        local btn, dot = makeTile(bar, item.id, item.icon, item.label, item.color, i)
        btn.Activated:Connect(function()
            onOpen(item.id)
        end)
        badges[item.id] = dot
        table.insert(buttons, btn)
    end

    local barScale = Instance.new("UIScale")
    barScale.Parent = bar

    local function applyLayout()
        local cam = workspace.CurrentCamera
        local vpY = if cam then cam.ViewportSize.Y else 720
        local compact = vpY <= 420
        local tileW, tileH, gap = if compact then 54 else 64, if compact then 46 else 56, 6
        local rows = math.ceil(#buttons / 2)
        local totalH = rows * tileH + (rows - 1) * gap
        bar.Size = UDim2.fromOffset(tileW * 2 + gap, totalH)
        bar.Position = UDim2.new(0, if compact then 8 else 12, 0.5, 0)
        barScale.Scale = if compact then math.clamp((vpY - 36) / totalH, 0.72, 0.96) else 1
        for i, btn in ipairs(buttons) do
            local col, row = (i - 1) % 2, math.floor((i - 1) / 2)
            btn.Size = UDim2.fromOffset(tileW, tileH)
            btn.Position = UDim2.fromOffset(col * (tileW + gap), row * (tileH + gap))
        end
    end

    applyLayout()
    if workspace.CurrentCamera then
        workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(applyLayout)
    end
    return {
        setBadges = function(flags: { [string]: boolean })
            for id, dot in pairs(badges) do
                dot.Visible = flags[id] == true
            end
        end,
    }
end

return HudBar
