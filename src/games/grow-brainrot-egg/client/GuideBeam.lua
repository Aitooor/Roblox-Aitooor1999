--!strict
-- Kid-friendly animated ground GuideBeam guiding the player step-by-step from spawn.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local GuideBeam = {}
local goal = require(script.Parent.GuideTarget)
local destination: Vector3? = nil

function GuideBeam.updateState(s: any)
    destination = goal(s)
end

function GuideBeam.start()
    local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
    local anchor = Instance.new("Part")
    anchor.Name, anchor.Anchored, anchor.Transparency = "GuideTargetAnchor", true, 1
    anchor.CanCollide, anchor.CanTouch, anchor.CanQuery, anchor.Size = false, false, false, Vector3.one * 0.2
    anchor.Parent, a1.Parent = Workspace, anchor

    local beam = Instance.new("Beam")
    beam.Name, beam.Attachment0, beam.Attachment1 = "KidGuideBeam", a0, a1
    beam.Width0, beam.Width1, beam.FaceCamera = 0.32, 0.55, true
    beam.Color = ColorSequence.new(Color3.fromRGB(255, 224, 68), Color3.fromRGB(82, 232, 255))
    beam.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.55),
        NumberSequenceKeypoint.new(0.5, 0.35),
        NumberSequenceKeypoint.new(1, 0.2),
    })
    beam.LightEmission, beam.Parent = 0.45, anchor
    local elapsed = 0
    RunService.Heartbeat:Connect(function(dt)
        local hrp = Players.LocalPlayer.Character
            and Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
        if not hrp then
            beam.Enabled = false
            return
        end
        if a0.Parent ~= hrp then
            a0.Parent, a0.Position = hrp, Vector3.new(0, -2.5, 0)
        end
        local target = destination
        elapsed += dt
        if elapsed >= 0.5 then
            elapsed = 0
            local distance = if target then math.floor((target - hrp.Position).Magnitude + 0.5) else nil
            Players.LocalPlayer:SetAttribute("JourneyDistance", distance)
        end
        if target then
            anchor.Position = target + Vector3.new(0, 0.4, 0)
            beam.Enabled = (target - hrp.Position).Magnitude > 6
        else
            beam.Enabled = false
        end
    end)
end

return GuideBeam
