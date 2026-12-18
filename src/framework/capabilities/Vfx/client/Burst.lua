--!strict
-- Burst particle spawner for Vfx client: resolves origin and animates expanding neon spheres.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Presets = require(ReplicatedStorage.Framework.Capability.Vfx.Presets)

export type BurstPlayer = {
    spawn: (spec: Presets.EffectSpec, position: Vector3?) -> (),
    destroy: () -> (),
}

local Burst = {}

local function resolveOrigin(position: Vector3?): Vector3?
    if typeof(position) == "Vector3" then
        return position
    end
    local player = Players.LocalPlayer
    local char = if player then player.Character else nil
    local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
    if root and root:IsA("BasePart") then
        return root.Position
    end
    local cam = Workspace.CurrentCamera
    return if cam then cam.CFrame.Position + cam.CFrame.LookVector * 8 else nil
end

function Burst.new(): BurstPlayer
    local activeParts: { [Part]: boolean } = {}
    local activeTweens: { [Tween]: boolean } = {}

    local function spawn(spec: Presets.EffectSpec, position: Vector3?)
        local origin = resolveOrigin(position)
        if not origin then
            return
        end
        local count = math.max(1, spec.Count)
        local color = Color3.fromRGB(spec.Color[1], spec.Color[2], spec.Color[3])
        local tweenInfo = TweenInfo.new(spec.Duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

        for i = 1, count do
            local angle = (i / count) * math.pi * 2
            local elevation = ((i % 3) - 1) * 0.35
            local dir = Vector3.new(math.cos(angle), 0.4 + elevation, math.sin(angle)).Unit

            local part = Instance.new("Part")
            part.Name = `Vfx_{spec.Name}`
            part.Shape = Enum.PartType.Ball
            part.Anchored = true
            part.CanCollide = false
            part.CastShadow = false
            part.Material = Enum.Material.Neon
            part.Color = color
            part.Size = Vector3.new(0.45, 0.45, 0.45)
            part.Transparency = 0.1
            part.Position = origin
            part.Parent = Workspace
            activeParts[part] = true

            local tween = TweenService:Create(part, tweenInfo, {
                Position = origin + dir * spec.Radius,
                Size = Vector3.new(0.1, 0.1, 0.1),
                Transparency = 1,
            })
            activeTweens[tween] = true
            tween.Completed:Connect(function()
                activeTweens[tween] = nil
                activeParts[part] = nil
                if part.Parent then
                    part:Destroy()
                end
            end)
            tween:Play()
        end
    end

    local function destroy()
        for tween in pairs(activeTweens) do
            tween:Cancel()
        end
        activeTweens = {}
        for part in pairs(activeParts) do
            if part.Parent then
                part:Destroy()
            end
        end
        activeParts = {}
    end

    return { spawn = spawn, destroy = destroy }
end

return Burst
