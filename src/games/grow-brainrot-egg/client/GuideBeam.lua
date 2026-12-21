--!strict
-- Kid-friendly animated ground GuideBeam guiding the player step-by-step from spawn.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local GuideBeam = {}
local state: any = {}

function GuideBeam.updateState(s: any)
    state = s or state
end

local function findNearestMeteor(pos: Vector3): BasePart?
    local world = Workspace:FindFirstChild("BrainrotWorld")
    local folder = world and world:FindFirstChild("MeadowMeteors")
    if not folder then
        return nil
    end
    local best, bestD = nil, math.huge
    for _, ch in folder:GetChildren() do
        if ch:IsA("BasePart") then
            local d = (ch.Position - pos).Magnitude
            if d < bestD then
                best, bestD = ch, d
            end
        end
    end
    return best
end

local function pickTarget(pos: Vector3): BasePart?
    local boss = Workspace:FindFirstChild("MegaMeteorBoss")
    if boss and boss:IsA("BasePart") then
        return boss
    end
    local world = Workspace:FindFirstChild("BrainrotWorld")
    local pads = world and world:FindFirstChild("FloorPads")
    local coins = tonumber(state.coins) or 0
    local pets = if type(state.creatures) == "table" then #state.creatures else 0
    local tools = if type(state.ownedTools) == "table" then state.ownedTools else {}
    local toolCount = 0
    for _, owned in pairs(tools) do
        if owned then
            toolCount += 1
        end
    end
    if pets == 0 and coins < 40 then
        return findNearestMeteor(pos)
    elseif pets == 0 and pads then
        return pads:FindFirstChild("Pad_Egg_meteor_egg") :: BasePart?
    elseif toolCount <= 1 and coins >= 100 and pads then
        return pads:FindFirstChild("Pad_UpgradeTool") :: BasePart?
    elseif toolCount <= 1 then
        return findNearestMeteor(pos)
    elseif (tonumber(state.rebirths) or 0) == 0 and pads then
        return pads:FindFirstChild("Pad_Zone_2") :: BasePart?
    end
    return nil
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
    RunService.Heartbeat:Connect(function()
        local hrp = Players.LocalPlayer.Character
            and Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
        if not hrp then
            beam.Enabled = false
            return
        end
        if a0.Parent ~= hrp then
            a0.Parent, a0.Position = hrp, Vector3.new(0, -2.5, 0)
        end
        local target = pickTarget(hrp.Position)
        if target then
            anchor.Position = target.Position + Vector3.new(0, 0.4, 0)
            beam.Enabled = (target.Position - hrp.Position).Magnitude > 6
        else
            beam.Enabled = false
        end
    end)
end

return GuideBeam
