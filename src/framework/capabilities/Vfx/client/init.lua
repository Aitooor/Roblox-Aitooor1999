--!strict
-- Vfx (client): plays subtle camera shake via RenderStepped offset or expanding
-- neon particle bursts in Workspace, and cleans up all active effects in Destroy.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Presets = require(ReplicatedStorage.Framework.Capability.Vfx.Presets)

local Vfx = { Id = "Vfx" }
local DEFINITION = { Folder = "Vfx", Events = { "Play" }, Functions = {} }

type ShakeEntry = {
    started: number,
    duration: number,
    intensity: number,
    seed: number,
}

function Vfx.Init(ctx: any): any
    local presets = Presets.normalise(ctx.Config)
    local remotes = ctx.Remotes.client(DEFINITION)
    local playEvent = remotes.Play :: RemoteEvent

    local activeShakes: { ShakeEntry } = {}
    local activeParts: { [Part]: boolean } = {}
    local activeTweens: { [Tween]: boolean } = {}
    local connections: { RBXScriptConnection } = {}
    local running = true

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
        if cam then
            return cam.CFrame.Position + cam.CFrame.LookVector * 8
        end
        return nil
    end

    local function spawnBurst(spec: Presets.EffectSpec, position: Vector3?)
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

    local function play(effectName: any, position: Vector3?)
        if not running or type(effectName) ~= "string" then
            return
        end
        local spec = presets[effectName]
        if not spec then
            return
        end
        if spec.Intensity > 0 then
            table.insert(activeShakes, {
                started = os.clock(),
                duration = spec.Duration,
                intensity = spec.Intensity,
                seed = #activeShakes * 1.7,
            })
        end
        if spec.Kind == "Burst" then
            spawnBurst(spec, position)
        end
    end

    table.insert(
        connections,
        playEvent.OnClientEvent:Connect(function(effectName: any, position: any)
            play(effectName, if typeof(position) == "Vector3" then position else nil)
        end)
    )

    table.insert(
        connections,
        RunService.RenderStepped:Connect(function()
            if not running or #activeShakes == 0 then
                return
            end
            local cam = Workspace.CurrentCamera
            if not cam then
                return
            end
            local now = os.clock()
            local totalX = 0
            local totalY = 0
            local remaining: { ShakeEntry } = {}
            for _, entry in ipairs(activeShakes) do
                local elapsed = now - entry.started
                if elapsed < entry.duration then
                    local ox, oy = Presets.shakeOffset(elapsed, entry.duration, entry.intensity, entry.seed)
                    totalX += ox
                    totalY += oy
                    table.insert(remaining, entry)
                end
            end
            activeShakes = remaining
            if totalX ~= 0 or totalY ~= 0 then
                cam.CFrame = cam.CFrame * CFrame.new(totalX, totalY, 0)
            end
        end)
    )

    return {
        play = play,
        destroy = function()
            running = false
            activeShakes = {}
            for _, conn in ipairs(connections) do
                conn:Disconnect()
            end
            connections = {}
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
        end,
    }
end

function Vfx.Destroy(_ctx: any, api: any)
    if api and type(api.destroy) == "function" then
        api.destroy()
    end
end

return Vfx
