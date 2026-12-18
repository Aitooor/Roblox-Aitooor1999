--!strict
-- RigBuilder (server): constructs anchored stylized NPC rigs with ProximityPrompts.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Dialog = require(ReplicatedStorage.Framework.Capability.Npc.Dialog)
local Nameplate = require(script.Parent.Nameplate)

local RigBuilder = {}

local function makePart(
    name: string,
    size: Vector3,
    cframe: CFrame,
    color: Color3,
    parent: Instance,
    canCollide: boolean
): Part
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.CFrame = cframe
    part.Color = color
    part.Material = Enum.Material.SmoothPlastic
    part.Anchored = true
    part.CanCollide = canCollide
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Parent = parent
    return part
end

function RigBuilder.spawn(npc: Dialog.NpcSpec, parent: Instance): (Model, ProximityPrompt)
    local model = Instance.new("Model")
    model.Name = npc.Id

    local basePos = Vector3.new(npc.Position[1], npc.Position[2], npc.Position[3])
    local rootCf = CFrame.new(basePos)

    local torsoColor = Color3.fromRGB(54, 110, 200)
    local limbColor = Color3.fromRGB(36, 48, 76)
    local skinColor = Color3.fromRGB(238, 200, 170)
    local accentColor = Color3.fromRGB(255, 200, 80)

    local torso = makePart("Torso", Vector3.new(2, 2, 1), rootCf, torsoColor, model, true)
    local head = makePart("Head", Vector3.new(1.3, 1.3, 1.3), rootCf * CFrame.new(0, 1.75, 0), skinColor, model, false)
    makePart("Hat", Vector3.new(1.5, 0.35, 1.5), rootCf * CFrame.new(0, 2.55, 0), accentColor, model, false)
    makePart("LeftArm", Vector3.new(0.8, 1.9, 0.8), rootCf * CFrame.new(-1.5, 0, 0), torsoColor, model, false)
    makePart("RightArm", Vector3.new(0.8, 1.9, 0.8), rootCf * CFrame.new(1.5, 0, 0), torsoColor, model, false)
    makePart("LeftLeg", Vector3.new(0.9, 2, 0.9), rootCf * CFrame.new(-0.5, -2, 0), limbColor, model, true)
    makePart("RightLeg", Vector3.new(0.9, 2, 0.9), rootCf * CFrame.new(0.5, -2, 0), limbColor, model, true)

    model.PrimaryPart = torso
    Nameplate.attach(head, npc)

    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = "TalkPrompt"
    prompt.ActionText = "Talk"
    prompt.ObjectText = npc.Name
    prompt.HoldDuration = 0
    prompt.MaxActivationDistance = 12
    prompt.RequiresLineOfSight = false
    prompt.Parent = torso

    model.Parent = parent
    return model, prompt
end

return RigBuilder
