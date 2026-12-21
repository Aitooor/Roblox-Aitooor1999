--!strict
local tags = game:GetService("CollectionService")
local run = game:GetService("RunService")
local tag = "EggPlotCreature"
return function()
    local origins: { [Model]: CFrame } = {}
    local function register(model: Instance)
        if model:IsA("Model") and model.PrimaryPart then
            origins[model] = model:GetPivot()
        end
    end
    tags:GetInstanceAddedSignal(tag):Connect(register)
    tags:GetInstanceRemovedSignal(tag):Connect(function(model)
        if model:IsA("Model") then
            origins[model] = nil
        end
    end)
    for _, model in tags:GetTagged(tag) do
        register(model)
    end
    local elapsed = 0
    run.Heartbeat:Connect(function(dt)
        elapsed += dt
        local camera = workspace.CurrentCamera
        if elapsed < 1 / 24 or not camera then
            return
        end
        elapsed = 0
        local now = os.clock()
        for model, origin in origins do
            local pos = origin.Position
            if (camera.CFrame.Position - pos).Magnitude > 85 then
                continue
            end
            local _, visible = camera:WorldToViewportPoint(pos)
            if not visible then
                continue
            end
            local phase = (now * 0.72 + pos.X * 0.13 + pos.Z * 0.21) % 1
            local t = math.min(phase * 2, 1)
            local hop = 4 * t * (1 - t)
            model:PivotTo(origin * CFrame.new(0, 0.48 * hop, 0) * CFrame.Angles(0, 0, 0.12 * math.sin(t * math.pi * 2)))
        end
    end)
end
