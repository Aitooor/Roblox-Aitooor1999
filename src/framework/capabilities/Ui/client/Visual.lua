--!strict
-- Shared visual primitives for game HUDs and framework panels.
local TweenService = game:GetService("TweenService")
local Visual = {}

function Visual.corner(parent: Instance, radius: number)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius)
    corner.Parent = parent
end

function Visual.stroke(parent: Instance, color: Color3, thickness: number, mode: Enum.ApplyStrokeMode?)
    local stroke = Instance.new("UIStroke")
    stroke.ApplyStrokeMode = mode or Enum.ApplyStrokeMode.Contextual
    stroke.Color, stroke.Thickness, stroke.Parent = color, thickness, parent
end

function Visual.gloss(parent: GuiObject, color: Color3)
    local gradient = Instance.new("UIGradient")
    gradient.Color = ColorSequence.new(color:Lerp(Color3.new(1, 1, 1), 0.22), color:Lerp(Color3.new(), 0.22))
    gradient.Rotation, gradient.Parent = 90, parent
    local sheen = Instance.new("Frame")
    sheen.Name, sheen.Size, sheen.Position = "GlossSheen", UDim2.new(1, -8, 0.32, 0), UDim2.fromOffset(4, 2)
    sheen.BackgroundColor3, sheen.BackgroundTransparency = Color3.new(1, 1, 1), 0.82
    sheen.BorderSizePixel, sheen.ZIndex, sheen.Parent = 0, parent.ZIndex + 1, parent
    Visual.corner(sheen, 8)
end

function Visual.feedback(button: GuiButton, reduced: boolean?)
    local scale = Instance.new("UIScale")
    scale.Parent = button
    local tween: Tween? = nil
    local function move(value: number)
        if tween then
            tween:Cancel()
        end
        local screen = button:FindFirstAncestorOfClass("ScreenGui")
        if reduced or (screen and screen:GetAttribute("ReducedEffects") == true) then
            scale.Scale = 1
        else
            tween = TweenService:Create(scale, TweenInfo.new(0.13, Enum.EasingStyle.Quad), { Scale = value })
            tween:Play()
        end
    end
    button.MouseEnter:Connect(function()
        move(1.035)
    end)
    button.MouseLeave:Connect(function()
        move(1)
    end)
    button.SelectionGained:Connect(function()
        move(1.035)
    end)
    button.SelectionLost:Connect(function()
        move(1)
    end)
    button.MouseButton1Down:Connect(function()
        move(0.96)
    end)
    button.MouseButton1Up:Connect(function()
        move(1)
    end)
    button.Destroying:Connect(function()
        if tween then
            tween:Cancel()
        end
    end)
end

return Visual
