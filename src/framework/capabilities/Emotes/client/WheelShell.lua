--!strict
-- Backdrop, hub, center stop/menu button, and catalog CTA for the radial emote wheel.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Theme = require(ReplicatedStorage.Framework.Capability.Ui.SimulatorTheme)
local Visual = require(script.Parent.Parent.Ui.Visual)

local function rgb(t: { number }): Color3
    return Color3.fromRGB(t[1], t[2], t[3])
end

return function(gui: ScreenGui)
    local backdrop = Instance.new("TextButton")
    backdrop.Name, backdrop.Text, backdrop.AutoButtonColor = "EmotesWheelBackdrop", "", false
    backdrop.Size, backdrop.BackgroundColor3 = UDim2.fromScale(1, 1), Color3.fromRGB(8, 12, 26)
    backdrop.BackgroundTransparency, backdrop.Visible, backdrop.ZIndex, backdrop.Parent = 0.45, false, 10, gui

    local hub = Instance.new("Frame")
    hub.Name, hub.AnchorPoint, hub.BackgroundTransparency = "EmotesWheel", Vector2.new(0.5, 0.5), 1
    hub.Position, hub.Size, hub.ZIndex, hub.Parent =
        UDim2.fromScale(0.5, 0.48), UDim2.fromOffset(330, 330), 11, backdrop

    local center = Instance.new("TextButton")
    center.Name, center.AnchorPoint, center.Position = "CenterButton", Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
    center.Size, center.BackgroundColor3 = UDim2.fromOffset(92, 92), rgb(Theme.Surface)
    center.Font, center.TextSize, center.TextColor3, center.ZIndex = Enum.Font.GothamBlack, 15, Color3.new(1, 1, 1), 13
    center.Text, center.AutoButtonColor, center.Parent = "\u{2630} MEN\u{00DA}", false, hub
    Visual.corner(center, 99)
    Visual.stroke(center, rgb(Theme.Accent), 3, Enum.ApplyStrokeMode.Border)
    Visual.gloss(center, rgb(Theme.Surface))
    Visual.feedback(center)

    local menuBtn = Instance.new("TextButton")
    menuBtn.Name, menuBtn.AnchorPoint = "OpenCatalog", Vector2.new(0.5, 0)
    menuBtn.Position, menuBtn.Size = UDim2.new(0.5, 0, 1, 14), UDim2.fromOffset(220, 40)
    menuBtn.BackgroundColor3, menuBtn.Font, menuBtn.TextSize = Color3.fromRGB(168, 72, 232), Enum.Font.GothamBlack, 14
    menuBtn.TextColor3, menuBtn.Text, menuBtn.ZIndex = Color3.new(1, 1, 1), "\u{2630} CAT\u{00C1}LOGO Y EQUIPAR", 13
    menuBtn.AutoButtonColor, menuBtn.Parent = false, hub
    Visual.corner(menuBtn, 12)
    Visual.stroke(menuBtn, Color3.new(1, 1, 1), 2, Enum.ApplyStrokeMode.Border)
    Visual.feedback(menuBtn)

    return backdrop, hub, center, menuBtn
end
