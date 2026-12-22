--!strict
local TweenService = game:GetService("TweenService")
local Visual = require(script.Parent.Parent.Ui.Visual)

local Look = {
    ink = Color3.fromRGB(15, 17, 42),
    night = Color3.fromRGB(26, 29, 66),
    white = Color3.fromRGB(250, 249, 255),
    muted = Color3.fromRGB(195, 205, 239),
    cyan = Color3.fromRGB(94, 233, 255),
    violet = Color3.fromRGB(177, 123, 255),
    yellow = Color3.fromRGB(255, 215, 91),
}

function Look.tint(rgb: { number }): Color3
    return Color3.fromRGB(rgb[1], rgb[2], rgb[3])
end

function Look.text(parent: Instance, line: string, size: number, pos: UDim2, bounds: UDim2, z: number): TextLabel
    local label = Instance.new("TextLabel")
    label.Text, label.Font, label.TextSize = line, Enum.Font.GothamBlack, size
    label.TextColor3, label.BackgroundTransparency = Look.white, 1
    label.TextTruncate, label.Position, label.Size, label.ZIndex = Enum.TextTruncate.AtEnd, pos, bounds, z
    label.Parent = parent
    return label
end

function Look.plate(parent: GuiObject, radius: number, color: Color3, thickness: number): (UIStroke, UIGradient)
    Visual.corner(parent, radius)
    local border = Instance.new("UIStroke")
    border.ApplyStrokeMode, border.Color, border.Thickness = Enum.ApplyStrokeMode.Border, color, thickness
    border.Parent = parent
    local gradient = Instance.new("UIGradient")
    gradient.Rotation, gradient.Parent = 90, parent
    return border, gradient
end

function Look.color(gradient: UIGradient, top: Color3, bottom: Color3)
    gradient.Color = ColorSequence.new(top, bottom)
end

function Look.focus(button: GuiButton)
    local invisible = Instance.new("Frame")
    invisible.BackgroundTransparency, invisible.Size = 1, UDim2.fromScale(1, 1)
    invisible.Parent = button
    button.SelectionImageObject = invisible
end

function Look.appear(panel: GuiObject, gui: ScreenGui, backdrop: GuiObject)
    local scale = Instance.new("UIScale")
    scale.Parent = panel
    local tween: Tween? = nil
    local root = gui:FindFirstChildWhichIsA("UIScale")
    local function fit(): number
        local available = gui.AbsoluteSize
        local inherited = if root then root.Scale else 1
        return math.min(1, math.min(available.X - 12, available.Y - 12) / (428 * inherited))
    end
    local function update()
        if tween then
            tween:Cancel()
        end
        scale.Scale = math.max(0.1, fit())
    end
    local conn = gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
    local inherited = if root then root:GetPropertyChangedSignal("Scale"):Connect(update) else nil
    panel.Destroying:Once(function()
        conn:Disconnect()
        if inherited then
            inherited:Disconnect()
        end
    end)
    backdrop:GetPropertyChangedSignal("Visible"):Connect(function()
        update()
        if backdrop.Visible and not gui:GetAttribute("ReducedEffects") then
            local target = scale.Scale
            scale.Scale = target * 0.94
            tween = TweenService:Create(scale, TweenInfo.new(0.18, Enum.EasingStyle.Quart), { Scale = target })
            tween:Play()
        end
    end)
    update()
end

return Look
