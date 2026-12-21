--!strict
-- Handles click/tap/gamepad meteor hits, floating damage text, combo counter, and micro-shake.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local ComboMeter = require(script.Parent.ComboMeter)
local NumberFormat = require(script.Parent.NumberFormat)

local HitFeedback = {}
local shakePower = 0

local function showPopup(pos: Vector3, dmg: number, isCrit: boolean?)
    local p = Instance.new("Part")
    p.Size = Vector3.new(0.2, 0.2, 0.2)
    p.Position = pos + Vector3.new(0, 2.5, 0)
    p.Anchored, p.CanCollide, p.Transparency = true, false, 1
    p.Parent = Workspace
    local bb = Instance.new("BillboardGui")
    bb.Size, bb.AlwaysOnTop, bb.Parent =
        UDim2.fromOffset(if isCrit then 148 else 96, if isCrit then 44 else 32), true, p
    local lbl = Instance.new("TextLabel")
    lbl.Size, lbl.BackgroundTransparency = UDim2.fromScale(1, 1), 1
    lbl.TextColor3 = if isCrit then Color3.fromRGB(255, 118, 224) else Color3.fromRGB(255, 224, 72)
    lbl.Font, lbl.TextScaled, lbl.TextStrokeTransparency = Enum.Font.GothamBlack, true, 0.2
    lbl.Text = (if isCrit then "CRIT x3! -" else "-") .. NumberFormat.compact(dmg)
    lbl.Parent = bb
    task.spawn(function()
        for _ = 1, 12 do
            p.Position += Vector3.new(0, 0.22, 0)
            task.wait(0.03)
        end
        p:Destroy()
    end)
end

function HitFeedback.start(remotes: { [string]: RemoteEvent }, gui: ScreenGui?)
    local player = Players.LocalPlayer
    local mouse = player:GetMouse()
    local bumpCombo = if gui then ComboMeter.build(gui) else nil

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

    mouse.Button1Down:Connect(tryHit)
    UserInputService.InputBegan:Connect(function(input: InputObject, gpe: boolean)
        if not gpe and (input.KeyCode == Enum.KeyCode.ButtonX or input.KeyCode == Enum.KeyCode.ButtonR2) then
            tryHit()
        end
    end)

    local burst = require(script.Parent.MeteorBurst)
    remotes.HitVfx.OnClientEvent:Connect(
        function(pos: Vector3, dmg: number, id: string, broken: boolean, isCrit: boolean?)
            burst(pos, id, broken)
            shakePower = math.min(0.65, shakePower + (if isCrit then 0.35 else 0.2))
            showPopup(pos, dmg, isCrit)
            if bumpCombo then
                bumpCombo()
            end
        end
    )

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
