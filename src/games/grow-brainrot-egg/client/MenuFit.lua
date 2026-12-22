--!strict
return function(gui: ScreenGui, shell: Frame)
    local scale = Instance.new("UIScale")
    scale.Parent = shell
    local inherited = gui:FindFirstChildWhichIsA("UIScale")
    local function layout()
        local bounds = gui.AbsoluteSize
        local factor = if inherited then inherited.Scale else 1
        local width, height = shell.Size.X.Offset * factor, shell.Size.Y.Offset * factor
        scale.Scale = math.clamp(math.min((bounds.X - 12) / width, (bounds.Y - 12) / height), 0.1, 1)
    end
    gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
    if inherited then
        inherited:GetPropertyChangedSignal("Scale"):Connect(layout)
    end
    layout()
end
