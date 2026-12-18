--!strict
-- Part, beam, and radial burst particle builders for ChestFx.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local ChestFxParts = {}

function ChestFxParts.resolveOrigin(): Vector3?
    local player = Players.LocalPlayer
    local char = if player then player.Character else nil
    local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
    if root and root:IsA("BasePart") then
        return root.Position + root.CFrame.LookVector * 6 + Vector3.new(0, -1, 0)
    end
    local cam = Workspace.CurrentCamera
    return if cam then cam.CFrame.Position + cam.CFrame.LookVector * 9 else nil
end

function ChestFxParts.tween(inst: Instance, dur: number, goal: { [string]: any })
    TweenService:Create(inst, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal):Play()
end

function ChestFxParts.makePart(
    active: { [Instance]: boolean },
    name: string,
    size: Vector3,
    color: Color3,
    mat: Enum.Material,
    ttl: number
): Part
    local part = Instance.new("Part")
    part.Name, part.Size, part.Color, part.Material = name, size, color, mat
    part.Anchored, part.CanCollide, part.CastShadow = true, false, false
    part.Parent = Workspace
    active[part] = true
    task.delay(ttl, function()
        active[part] = nil
        if part.Parent then
            part:Destroy()
        end
    end)
    return part
end

function ChestFxParts.spawnBeamAndBurst(active: { [Instance]: boolean }, origin: Vector3, color: Color3, height: number)
    local beam =
        ChestFxParts.makePart(active, "TreasureChestBeam", Vector3.new(1.4, 1, 1.4), color, Enum.Material.Neon, 1.1)
    beam.Transparency, beam.Position = 0.2, origin + Vector3.new(0, 0.5, 0)
    ChestFxParts.tween(beam, 0.9, {
        Size = Vector3.new(2.4, height, 2.4),
        Position = origin + Vector3.new(0, height * 0.5, 0),
        Transparency = 1,
    })

    for i = 1, 12 do
        local angle = (i / 12) * math.pi * 2
        local dir = Vector3.new(math.cos(angle), 0.55 + (i % 3) * 0.2, math.sin(angle)).Unit
        local orb = ChestFxParts.makePart(
            active,
            "TreasureChestOrb",
            Vector3.new(0.55, 0.55, 0.55),
            color,
            Enum.Material.Neon,
            0.85
        )
        orb.Shape, orb.Position = Enum.PartType.Ball, origin + Vector3.new(0, 1, 0)
        ChestFxParts.tween(orb, 0.75, {
            Position = origin + dir * 7,
            Size = Vector3.new(0.08, 0.08, 0.08),
            Transparency = 1,
        })
    end
end

return ChestFxParts
