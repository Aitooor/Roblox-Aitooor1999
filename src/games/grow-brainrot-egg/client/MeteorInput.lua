--!strict
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
return function(remotes: any, gui: ScreenGui?)
    local mouse = game.Players.LocalPlayer:GetMouse()
    local function findMeteor(inst: Instance?): BasePart?
        local cur: Instance? = inst
        for _ = 1, 5 do
            if not cur then
                return nil
            end
            if cur:IsA("BasePart") and cur:GetAttribute("IsMeteor") then
                return cur
            end
            cur = cur.Parent
        end
        return nil
    end

    local function tryHit()
        local target = findMeteor(mouse.Target)
        if target then
            remotes.HitMeteor:FireServer(target)
        end
    end

    UserInputService.TouchTapInWorld:Connect(function(pos, processed)
        if
            processed or (gui and (gui:FindFirstChild("ActionShield") or gui:FindFirstChild("HatchCinematicOverlay")))
        then
            return
        end
        local cam = Workspace.CurrentCamera
        if not cam then
            return
        end
        local ray = cam:ViewportPointToRay(pos.X, pos.Y)
        local hit = Workspace:Raycast(ray.Origin, ray.Direction * 120)
        local meteor = hit and findMeteor(hit.Instance)
        if meteor then
            remotes.HitMeteor:FireServer(meteor)
        end
    end)
    UserInputService.InputBegan:Connect(function(input: InputObject, gpe: boolean)
        if
            not gpe
            and not (gui and (gui:FindFirstChild("ActionShield") or gui:FindFirstChild("HatchCinematicOverlay")))
            and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.KeyCode == Enum.KeyCode.ButtonR2)
        then
            tryHit()
        end
    end)
end
