--!strict
-- Handles click/tap/gamepad meteor hits, floating damage text, and micro-shake.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local HitFeedback = {}
local shakePower = 0

local function showPopup(pos: Vector3, dmg: number)
    local p = Instance.new("Part")
    p.Size = Vector3.new(0.2, 0.2, 0.2)
    p.Position = pos + Vector3.new(0, 2.5, 0)
    p.Anchored = true
    p.CanCollide = false
    p.Transparency = 1
    p.Parent = Workspace
    local bb = Instance.new("BillboardGui")
    bb.Size = UDim2.fromOffset(90, 30)
    bb.AlwaysOnTop = true
    bb.Parent = p
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.fromScale(1, 1)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = Color3.fromRGB(255, 224, 72)
    lbl.Font = Enum.Font.GothamBlack
    lbl.TextScaled = true
    lbl.Text = "-" .. tostring(dmg)
    lbl.Parent = bb
    task.spawn(function()
        for _ = 1, 12 do
            p.Position += Vector3.new(0, 0.22, 0)
            task.wait(0.03)
        end
        p:Destroy()
    end)
end

function HitFeedback.start(remotes: { [string]: RemoteEvent })
    local player = Players.LocalPlayer
    local mouse = player:GetMouse()

    local function tryHit()
        local target = mouse.Target
        if target and target:GetAttribute("IsMeteor") then
            remotes.HitMeteor:FireServer(target)
        end
    end

    mouse.Button1Down:Connect(tryHit)
    UserInputService.InputBegan:Connect(function(input: InputObject, gpe: boolean)
        if not gpe and (input.KeyCode == Enum.KeyCode.ButtonX or input.KeyCode == Enum.KeyCode.ButtonR2) then
            tryHit()
        end
    end)

    local burst = require(script.Parent.MeteorBurst)
    remotes.HitVfx.OnClientEvent:Connect(function(pos: Vector3, dmg: number, id: string, broken: boolean)
        burst(pos, id, broken)
        shakePower = math.min(0.45, shakePower + 0.2)
        showPopup(pos, dmg)
    end)

    RunService.RenderStepped:Connect(function(dt: number)
        if shakePower > 0.01 then
            local cam = Workspace.CurrentCamera
            if cam then
                cam.CFrame *= CFrame.new((math.random() - 0.5) * shakePower, (math.random() - 0.5) * shakePower, 0)
            end
            shakePower = math.max(0, shakePower - dt * 1.8)
        end
    end)
end

return HitFeedback
