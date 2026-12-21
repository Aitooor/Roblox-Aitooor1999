--!strict
-- Pet Sim 99 style compact vertical left rail with 4 glossy arcade square buttons.

local TweenService = game:GetService("TweenService")
local UiIcons = require(script.Parent.UiIcons)
local UiTheme = require(script.Parent.UiTheme)

local HudBar = {}
local SPRING = TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

local function makeTile(parent: Instance, id: string, caption: string, color: Color3, order: number)
    local btn = Instance.new("TextButton")
    btn.Name, btn.LayoutOrder, btn.Text, btn.AutoButtonColor = id, order, "", false
    btn.Size, btn.BackgroundColor3, btn.ClipsDescendants, btn.Parent = UDim2.fromOffset(66, 66), color, true, parent
    UiTheme.corner(btn, 14)
    UiTheme.stroke(btn, Color3.new(1, 1, 1), 2.5)
    UiTheme.gloss(btn, color)
    UiIcons.tileIcon(btn, id, UDim2.fromOffset(38, 38), UDim2.new(0.5, -19, 0, 5))
    local lbl = Instance.new("TextLabel")
    lbl.Size, lbl.Position = UDim2.new(1, -6, 0, 16), UDim2.new(0, 3, 1, -18)
    lbl.BackgroundTransparency, lbl.Font, lbl.TextScaled = 1, Enum.Font.GothamBlack, true
    lbl.TextColor3, lbl.TextStrokeTransparency, lbl.ZIndex = UiTheme.TEXT, 0.2, 3
    lbl.TextStrokeColor3, lbl.Text, lbl.Parent = Color3.fromRGB(16, 18, 34), string.upper(caption), btn
    local capLimit = Instance.new("UITextSizeConstraint")
    capLimit.MaxTextSize, capLimit.Parent = 11, lbl
    local dot = Instance.new("Frame")
    dot.Size, dot.AnchorPoint = UDim2.fromOffset(13, 13), Vector2.new(1, 0)
    dot.Position, dot.BackgroundColor3 = UDim2.new(1, -4, 0, 4), UiTheme.GOLD
    dot.BorderSizePixel, dot.Visible, dot.ZIndex, dot.Parent = 0, false, 4, btn
    UiTheme.corner(dot, 99)
    UiTheme.stroke(dot, Color3.fromRGB(24, 16, 48), 1.5)
    local scale = Instance.new("UIScale")
    scale.Parent = btn
    btn.MouseEnter:Connect(function()
        TweenService:Create(scale, SPRING, { Scale = 1.08 }):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(scale, SPRING, { Scale = 1 }):Play()
    end)
    return btn, dot
end

function HudBar.build(gui: ScreenGui, t: (string) -> string, onOpen: (string) -> ())
    local rail = Instance.new("Frame")
    rail.Name, rail.AnchorPoint = "EggTabs", Vector2.new(0, 0.5)
    rail.Position, rail.BackgroundTransparency, rail.Parent = UDim2.new(0, 14, 0.44, 0), 1, gui
    local rgb = Color3.fromRGB
    local tabs = {
        { id = "pets", label = "PETS", color = rgb(52, 168, 255) },
        { id = "avatars", label = t("avatars"), color = rgb(232, 72, 164) },
        { id = "book", label = t("collection"), color = rgb(138, 78, 228) },
        { id = "store", label = t("store"), color = rgb(242, 178, 34) },
    }
    local layout = Instance.new("UIListLayout")
    layout.FillDirection, layout.Padding = Enum.FillDirection.Vertical, UDim.new(0, 10)
    layout.HorizontalAlignment, layout.VerticalAlignment =
        Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center
    layout.Parent = rail

    local badges = {}
    for i, item in ipairs(tabs) do
        local btn, dot = makeTile(rail, item.id, item.label, item.color, i)
        btn.Activated:Connect(function()
            onOpen(item.id)
        end)
        badges[item.id] = dot
    end
    rail.Size = UDim2.fromOffset(72, 4 * 66 + 3 * 10 + 8)
    return {
        setBadges = function(flags: { [string]: boolean })
            for id, dot in pairs(badges) do
                dot.Visible = flags[id] == true
            end
        end,
    }
end

return HudBar
