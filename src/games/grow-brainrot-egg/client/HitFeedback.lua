--!strict
-- Handles click/tap/gamepad meteor hits, floating damage text, combo counter, and micro-shake.

local RunService = game:GetService("RunService")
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
    require(script.Parent.MeteorInput)(remotes, gui)
    local bumpCombo = if gui then ComboMeter.build(gui) else nil

    local burst = require(script.Parent.MeteorBurst)
    remotes.HitVfx.OnClientEvent:Connect(
        function(pos: Vector3, dmg: number, id: string, broken: boolean, isCrit: boolean?)
            local reduced = gui and gui:GetAttribute("ReducedEffects") == true
            if not reduced then
                burst(pos, id, broken)
                shakePower = math.min(0.65, shakePower + (if isCrit then 0.35 else 0.2))
            end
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
