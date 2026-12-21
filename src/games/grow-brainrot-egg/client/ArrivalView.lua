--!strict
local player = game.Players.LocalPlayer
local prompts = game:GetService("ProximityPromptService")
return function(gui: ScreenGui)
    local function filter(item: Instance)
        if
            item.Name == "NestRing"
            and item:GetAttribute("NestOwner")
            and item:GetAttribute("NestOwner") ~= player.UserId
        then
            local prompt = item:FindFirstChildOfClass("ProximityPrompt")
            if prompt then
                prompt.Enabled = false
            end
        end
        if item:IsA("BillboardGui") and item.Parent and item.Parent.Name:find("^Pad_") then
            item.MaxDistance = 10
            item.Size = UDim2.fromOffset(118, 26)
        end
    end
    local world = workspace:WaitForChild("BrainrotWorld", 10)
    if world then
        for _, item in world:GetDescendants() do
            filter(item)
        end
        world.DescendantAdded:Connect(function(v)
            task.defer(filter, v)
        end)
    end
    local shown: { [Instance]: boolean } = {}
    local function toggle(p: ProximityPrompt, state: boolean)
        if p.Name ~= "PromptX3" then
            return
        end
        shown[p] = if state then true else nil
        gui:SetAttribute("TriplePrompt", next(shown) ~= nil)
    end
    prompts.PromptShown:Connect(function(p)
        toggle(p, true)
    end)
    prompts.PromptHidden:Connect(function(p)
        toggle(p, false)
    end)
    for _ = 1, 40 do
        local pos = player:GetAttribute("NestPosition")
        local char = player.Character
        local camera = workspace.CurrentCamera
        if pos and char and char.PrimaryPart and camera then
            if player:GetAttribute("StarterEgg") and not game:GetService("VRService").VREnabled then
                local root = char.PrimaryPart.Position
                local delta = Vector3.new(pos.X - root.X, 0, pos.Z - root.Z)
                if delta.Magnitude > 1 then
                    camera.CFrame =
                        CFrame.lookAt(root - delta.Unit * 13 + Vector3.new(0, 6, 0), root + Vector3.new(0, 2, 0))
                end
            end
            break
        end
        task.wait(0.1)
    end
end
