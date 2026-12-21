--!strict
-- Quick-action sidebar buttons for GrowBrainrotEgg HUD (mobile-safe spacing).

local UiTheme = require(script.Parent.UiTheme)

local HudBar = {}

function HudBar.build(gui: ScreenGui, t: (string) -> string, onOpen: (string) -> ())
    local bar = Instance.new("Frame")
    bar.Name = "EggTabs"
    bar.Size = UDim2.fromOffset(98, 322)
    bar.AnchorPoint = Vector2.new(0, 0.5)
    bar.Position = UDim2.new(0, 14, 0.5, 0)
    bar.BackgroundTransparency = 1
    bar.Parent = gui

    local tabs = {
        { id = "tools", label = t("tools"), color = Color3.fromRGB(58, 128, 214) },
        { id = "eggs", label = t("eggs"), color = Color3.fromRGB(58, 186, 128) },
        { id = "fuse", label = t("fuse"), color = Color3.fromRGB(236, 98, 255) },
        { id = "book", label = t("collection"), color = Color3.fromRGB(168, 92, 232) },
        { id = "rebirth", label = t("rebirth"), color = Color3.fromRGB(224, 138, 42) },
        { id = "avatars", label = t("avatars"), color = Color3.fromRGB(224, 72, 168) },
        { id = "store", label = t("store"), color = Color3.fromRGB(238, 182, 42) },
        { id = "rewards", label = t("rewards"), color = Color3.fromRGB(72, 206, 224) },
        { id = "trade", label = t("trade"), color = Color3.fromRGB(98, 198, 92) },
    }
    local buttons: { TextButton } = {}
    local badges: { [string]: Frame } = {}
    for i, item in ipairs(tabs) do
        local pos = UDim2.fromOffset(0, (i - 1) * 36)
        local btn = UiTheme.pillButton(bar, item.label, item.color, pos, UDim2.fromOffset(98, 32))
        btn.Name, btn.LayoutOrder = item.id, i
        btn.Activated:Connect(function()
            onOpen(item.id)
        end)
        local dot = Instance.new("Frame")
        dot.Size, dot.AnchorPoint = UDim2.fromOffset(10, 10), Vector2.new(1, 0)
        dot.Position, dot.BackgroundColor3 = UDim2.new(1, -2, 0, -2), UiTheme.GOLD
        dot.BorderSizePixel, dot.Visible, dot.Parent = 0, false, btn
        UiTheme.corner(dot, 99)
        badges[item.id] = dot
        table.insert(buttons, btn)
    end

    local barScale = Instance.new("UIScale")
    barScale.Parent = bar

    local function applyLayout()
        local cam = workspace.CurrentCamera
        local vpY = if cam then cam.ViewportSize.Y else 720
        local compact = vpY <= 420
        local btnH = if compact then 26 else 32
        local step = if compact then 29 else 36
        local totalH = (#buttons - 1) * step + btnH
        bar.Size = UDim2.fromOffset(98, totalH)
        bar.Position = UDim2.new(0, if compact then 8 else 14, 0.5, 0)
        barScale.Scale = if compact then math.clamp((vpY - 36) / totalH, 0.72, 0.96) else 1
        for i, btn in ipairs(buttons) do
            btn.Position = UDim2.fromOffset(0, (i - 1) * step)
            btn.Size = UDim2.fromOffset(98, btnH)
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
