--!strict
local tags = game:GetService("CollectionService")
local run = game:GetService("RunService")

return function(gui: ScreenGui)
    local originals: { [BasePart]: CFrame } = {}
    local function add(instance: Instance)
        if instance:IsA("BasePart") then
            originals[instance] = instance.CFrame
        end
    end
    for _, instance in tags:GetTagged("BrainrotZoneFloat") do
        add(instance)
    end
    tags:GetInstanceAddedSignal("BrainrotZoneFloat"):Connect(add)
    tags:GetInstanceRemovedSignal("BrainrotZoneFloat"):Connect(function(instance)
        originals[instance :: BasePart] = nil
    end)
    local elapsed = 0
    run.Heartbeat:Connect(function(dt)
        elapsed += dt
        if elapsed < 0.1 or gui:GetAttribute("ReducedEffects") then
            return
        end
        local now = workspace:GetServerTimeNow()
        elapsed = 0
        for object, base in originals do
            if object.Parent then
                local phase = now * 1.5 + (object:GetAttribute("Phase") or 0)
                object.CFrame = base
                    * CFrame.new(0, math.sin(phase) * 0.35, 0)
                    * CFrame.Angles(0, math.sin(phase) * 0.2, 0)
            else
                originals[object] = nil
            end
        end
    end)
end
