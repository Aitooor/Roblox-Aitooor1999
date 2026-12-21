--!strict
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Avatars = require(RS.Games.GrowBrainrotEgg.Avatars)
local tabs = { TOOLS = "tools", EGGS = "eggs", WHEEL = "rewards", AVATARS = "avatars" }

return function(open: (string) -> ())
    local world = workspace:WaitForChild("BrainrotWorld")
    for stall, tab in tabs do
        task.spawn(function()
            local base = world:WaitForChild(stall .. "Stall")
            local mount = Instance.new("Attachment")
            mount.Position = Vector3.new(0, 2.5, 0)
            mount.Parent = base
            local prompt = Instance.new("ProximityPrompt")
            prompt.ActionText = stall
            prompt.RequiresLineOfSight = false
            prompt.MaxActivationDistance = 11
            prompt.Parent = mount
            prompt.Triggered:Connect(function()
                open(tab)
            end)
        end)
    end
    local templates = RS:WaitForChild("SkinsR15")
    local base = world:WaitForChild("AVATARSStall") :: BasePart
    local disc = Instance.new("Part")
    disc.Name = "Showcase"
    disc.Shape = Enum.PartType.Cylinder
    disc.Anchored, disc.CanCollide, disc.CanQuery, disc.CanTouch = true, false, false, false
    disc.Material = Enum.Material.Neon
    disc.Size = Vector3.new(0.25, 5, 5)
    disc.CFrame = base.CFrame * CFrame.new(0, 0.73, 0) * CFrame.Angles(0, 0, math.pi / 2)
    disc.Parent = base
    local nextIndex = 0
    local current: Model? = nil
    local offset = CFrame.identity
    local elapsed = 6
    local connection
    connection = RunService.Heartbeat:Connect(function(dt)
        if not base.Parent then
            connection:Disconnect()
            return
        end
        elapsed += dt
        if elapsed >= 6 then
            elapsed = 0
            local items = Avatars.list()
            for _ = 1, #items do
                nextIndex = nextIndex % #items + 1
                local spec = items[nextIndex]
                local source = templates:FindFirstChild(tostring(spec.id))
                if source and source:IsA("Model") then
                    if current then
                        current:Destroy()
                    end
                    local rig = source:Clone()
                    for _, part in rig:GetDescendants() do
                        if part:IsA("BasePart") then
                            part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = true, false, false, false
                        elseif part:IsA("Humanoid") then
                            part.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
                        end
                    end
                    rig:ScaleTo(rig:GetScale() * 4.65 / rig:GetExtentsSize().Y)
                    local box, size = rig:GetBoundingBox()
                    offset = CFrame.new(0, size.Y / 2 + 0.9, 0) * box:ToObjectSpace(rig:GetPivot())
                    disc.Color = Color3.fromRGB(spec.aura[1], spec.aura[2], spec.aura[3])
                    rig.Name, rig.Parent = spec.name, disc
                    current = rig
                    break
                end
            end
        end
        if current then
            current:PivotTo(base.CFrame * CFrame.Angles(0, elapsed * math.pi / 3, 0) * offset)
        end
    end)
end
