--!strict
-- Attaches 1-click E (x1) and R (x3) ProximityPrompts to an egg pedestal pad.

return function(pad: BasePart, eggId: string, cost: number, onHatch: (Player, number) -> ())
    for _, ch in ipairs(pad:GetChildren()) do
        if ch:IsA("ProximityPrompt") then
            ch:Destroy()
        end
    end
    local p1 = Instance.new("ProximityPrompt")
    p1.Name, p1.ActionText, p1.ObjectText = "PromptX1", "Abrir x1 • " .. tostring(cost), eggId
    p1.KeyboardKeyCode, p1.GamepadKeyCode = Enum.KeyCode.E, Enum.KeyCode.ButtonX
    p1.MaxActivationDistance, p1.HoldDuration, p1.Parent = 6, 0, pad
    p1.RequiresLineOfSight = false
    p1.Triggered:Connect(function(p)
        onHatch(p, 1)
    end)
    local p3 = Instance.new("ProximityPrompt")
    p3.Name, p3.ActionText, p3.ObjectText = "PromptX3", "Abrir x3 • " .. tostring(cost * 3), eggId
    p3.KeyboardKeyCode, p3.GamepadKeyCode = Enum.KeyCode.R, Enum.KeyCode.ButtonY
    p3.UIOffset, p3.MaxActivationDistance, p3.HoldDuration, p3.Parent = Vector2.new(0, 58), 6, 0, pad
    p3.RequiresLineOfSight = false
    p3.Triggered:Connect(function(p)
        onHatch(p, 3)
    end)
end
