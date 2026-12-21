--!strict
local Tween = game:GetService("TweenService")
return function(center: Vector3)
    local shadow = Instance.new("Part")
    shadow.Name, shadow.Shape = "ImpactShadow", Enum.PartType.Cylinder
    shadow.Anchored, shadow.CanCollide, shadow.CanTouch, shadow.CanQuery = true, false, false, false
    shadow.Size = Vector3.new(0.1, 2, 2)
    shadow.CFrame = CFrame.new(center + Vector3.new(0, 0.16, 0)) * CFrame.Angles(0, 0, math.pi / 2)
    shadow.Color, shadow.Transparency = Color3.fromRGB(54, 16, 75), 0.18
    shadow.Parent = workspace
    Tween:Create(shadow, TweenInfo.new(2.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
        Size = Vector3.new(0.1, 27, 27),
        Color = Color3.fromRGB(238, 51, 96),
    }):Play()
    game:GetService("Debris"):AddItem(shadow, 3.1)
end
