--!strict
-- Ultra-clean 3-button kids HUD docked at bottom-center with live 3D ViewportFrame icons.

local TweenService = game:GetService("TweenService")
local UiIcons = require(script.Parent.UiIcons)
local UiTheme = require(script.Parent.UiTheme)

local HudBar = {}
local SPRING = TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

local function makeTile(parent: Instance, id: string, caption: string, color: Color3, order: number)
    local btn = Instance.new("TextButton")
    btn.Name, btn.LayoutOrder, btn.Text, btn.AutoButtonColor = id, order, "", false
    btn.BackgroundColor3, btn.ClipsDescendants, btn.Parent = color, true, parent
    UiTheme.corner(btn, 16)
    UiTheme.stroke(btn, Color3.new(1, 1, 1), 2.5)
    UiTheme.gloss(btn, color)
    UiIcons.tileIcon(btn, id, UDim2.fromOffset(44, 44), UDim2.new(0.5, -22, 0, 5))
    local lbl = Instance.new("TextLabel")
    lbl.Size, lbl.Position = UDim2.new(1, -8, 0, 20), UDim2.new(0, 4, 1, -24)
    lbl.BackgroundTransparency, lbl.Font, lbl.TextScaled = 1, Enum.Font.GothamBlack, true
    lbl.TextColor3, lbl.TextStrokeTransparency, lbl.ZIndex = UiTheme.TEXT, 0.2, 3
    lbl.TextStrokeColor3, lbl.Text, lbl.Parent = Color3.fromRGB(16, 18, 34), string.upper(caption), btn
    local capLimit = Instance.new("UITextSizeConstraint")
    capLimit.MaxTextSize, capLimit.Parent = 14, lbl
    local dot = Instance.new("Frame")
    dot.Size, dot.AnchorPoint = UDim2.fromOffset(14, 14), Vector2.new(1, 0)
    dot.Position, dot.BackgroundColor3 = UDim2.new(1, -5, 0, 5), UiTheme.GOLD
    dot.BorderSizePixel, dot.Visible, dot.ZIndex, dot.Parent = 0, false, 4, btn
    UiTheme.corner(dot, 99)
    UiTheme.stroke(dot, Color3.fromRGB(24, 16, 48), 1.5)
    local scale = Instance.new("UIScale")
    scale.Parent = btn
    btn.MouseEnter:Connect(function()
        TweenService:Create(scale, SPRING, { Scale = 1.07 }):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(scale, SPRING, { Scale = 1 }):Play()
    end)
    return btn, dot
end

function HudBar.build(gui: ScreenGui, t: (string) -> string, onOpen: (string) -> ())
    local bar = Instance.new("Frame")
    bar.Name, bar.AnchorPoint = "EggTabs", Vector2.new(0.5, 1)
    bar.Position, bar.BackgroundTransparency, bar.Parent = UDim2.new(0.5, 0, 1, -18), 1, gui
    local rgb = Color3.fromRGB
    local tabs = {
        { id = "book", label = t("collection"), color = rgb(138, 78, 228) },
        { id = "avatars", label = t("avatars"), color = rgb(232, 72, 164) },
        { id = "store", label = t("store"), color = rgb(242, 178, 34) },
    }
    local layout = Instance.new("UIListLayout")
    layout.FillDirection, layout.Padding = Enum.FillDirection.Horizontal, UDim.new(0, 14)
    layout.HorizontalAlignment, layout.VerticalAlignment =
        Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center
    layout.Parent = bar

    local badges = {}
    for i, item in ipairs(tabs) do
        local btn, dot = makeTile(bar, item.id, item.label, item.color, i)
        btn.Size = UDim2.fromOffset(108, 74)
        btn.Activated:Connect(function()
            onOpen(item.id)
        end)
        badges[item.id] = dot
    end
    bar.Size = UDim2.fromOffset(3 * 108 + 2 * 14, 78)
    return {
        setBadges = function(flags: { [string]: boolean })
            for id, dot in pairs(badges) do
                dot.Visible = flags[id] == true
            end
        end,
    }
end

return HudBar
