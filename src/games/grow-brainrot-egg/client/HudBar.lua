--!strict
-- Glossy 2-column arcade sidebar with clean vector badge icons (zero OS emojis) and spring hover.

local TweenService = game:GetService("TweenService")
local UiIcons = require(script.Parent.UiIcons)
local UiTheme = require(script.Parent.UiTheme)

local HudBar = {}
local SPRING = TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

local function makeTile(parent: Instance, id: string, caption: string, color: Color3, order: number)
    local btn = Instance.new("TextButton")
    btn.Name, btn.LayoutOrder, btn.Text, btn.AutoButtonColor = id, order, "", false
    btn.BackgroundColor3, btn.ClipsDescendants, btn.Parent = color, true, parent
    UiTheme.corner(btn, 12)
    UiTheme.stroke(btn, color:Lerp(Color3.new(1, 1, 1), 0.5), 2)
    UiTheme.gloss(btn, color)
    UiIcons.tileIcon(btn, id, UDim2.fromOffset(32, 32), UDim2.new(0.5, -16, 0, 3))
    local lbl = Instance.new("TextLabel")
    lbl.Size, lbl.Position = UDim2.new(1, -6, 0, 17), UDim2.new(0, 3, 1, -20)
    lbl.BackgroundTransparency, lbl.Font, lbl.TextScaled = 1, Enum.Font.GothamBlack, true
    lbl.TextColor3, lbl.TextStrokeTransparency, lbl.ZIndex = UiTheme.TEXT, 0.25, 3
    lbl.TextStrokeColor3, lbl.Text, lbl.Parent = Color3.fromRGB(16, 10, 34), string.upper(caption), btn
    local capLimit = Instance.new("UITextSizeConstraint")
    capLimit.MaxTextSize, capLimit.Parent = 11, lbl
    local dot = Instance.new("Frame")
    dot.Size, dot.AnchorPoint = UDim2.fromOffset(11, 11), Vector2.new(1, 0)
    dot.Position, dot.BackgroundColor3 = UDim2.new(1, -3, 0, 3), UiTheme.GOLD
    dot.BorderSizePixel, dot.Visible, dot.ZIndex, dot.Parent = 0, false, 4, btn
    UiTheme.corner(dot, 99)
    UiTheme.stroke(dot, Color3.fromRGB(24, 16, 48), 1.5)
    local scale = Instance.new("UIScale")
    scale.Parent = btn
    btn.MouseEnter:Connect(function()
        TweenService:Create(scale, SPRING, { Scale = 1.06 }):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(scale, SPRING, { Scale = 1 }):Play()
    end)
    return btn, dot
end

function HudBar.build(gui: ScreenGui, t: (string) -> string, onOpen: (string) -> ())
    local bar = Instance.new("Frame")
    bar.Name, bar.AnchorPoint = "EggTabs", Vector2.new(0, 0.5)
    bar.Position, bar.BackgroundTransparency, bar.Parent = UDim2.new(0, 12, 0.5, 0), 1, gui
    local rgb = Color3.fromRGB
    local tabs = {
        { id = "tools", label = t("tools"), color = rgb(58, 128, 224) },
        { id = "eggs", label = t("eggs"), color = rgb(52, 198, 132) },
        { id = "fuse", label = t("fuse"), color = rgb(218, 86, 255) },
        { id = "book", label = t("collection"), color = rgb(154, 86, 238) },
        { id = "rebirth", label = t("rebirth"), color = rgb(238, 142, 42) },
        { id = "avatars", label = t("avatars"), color = rgb(232, 72, 174) },
        { id = "store", label = t("store"), color = rgb(242, 184, 38) },
        { id = "rewards", label = t("rewards"), color = rgb(64, 206, 232) },
        { id = "trade", label = t("trade"), color = rgb(92, 208, 92) },
    }
    local buttons, badges = {}, {}
    for i, item in ipairs(tabs) do
        local btn, dot = makeTile(bar, item.id, item.label, item.color, i)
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
        local w, h, gap = if compact then 56 else 68, if compact then 48 else 58, 6
        local rows = math.ceil(#buttons / 2)
        local totalH = rows * h + (rows - 1) * gap
        bar.Size = UDim2.fromOffset(w * 2 + gap, totalH)
        bar.Position = UDim2.new(0, if compact then 8 else 12, 0.5, 0)
        barScale.Scale = if compact then math.clamp((vpY - 36) / totalH, 0.72, 0.96) else 1
        for i, btn in ipairs(buttons) do
            btn.Size = UDim2.fromOffset(w, h)
            btn.Position = UDim2.fromOffset(((i - 1) % 2) * (w + gap), math.floor((i - 1) / 2) * (h + gap))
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
