--!strict
-- Weather (client): spawns a lightweight invisible emitter part following the camera/player.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Cycle = require(ReplicatedStorage.Framework.Capability.Weather.Cycle)

local Weather = { Id = "Weather" }
local DEFINITION = { Folder = "Weather", Events = { "Changed" }, Functions = {} }
local EMITTER_HEIGHT = 22

local function applyConfig(emitter: ParticleEmitter, mode: string)
    local cfg = Cycle.configOf(mode)
    emitter.Enabled = cfg.Enabled
    emitter.Rate = cfg.Rate
    emitter.Speed = NumberRange.new(cfg.Speed * 0.85, cfg.Speed * 1.15)
    emitter.Lifetime = NumberRange.new(cfg.Lifetime * 0.85, cfg.Lifetime * 1.15)
    emitter.Size = NumberSequence.new(cfg.Size)
    emitter.Color = ColorSequence.new(Color3.fromRGB(cfg.Color[1], cfg.Color[2], cfg.Color[3]))
    emitter.Acceleration = Vector3.new(cfg.Acceleration[1], cfg.Acceleration[2], cfg.Acceleration[3])
    emitter.LightEmission = cfg.LightEmission
end

local function followOrigin(): Vector3?
    if Workspace.CurrentCamera then
        return Workspace.CurrentCamera.CFrame.Position
    end
    local player = Players.LocalPlayer
    local root = if player and player.Character then player.Character:FindFirstChild("HumanoidRootPart") else nil
    return if root and root:IsA("BasePart") then root.Position else nil
end

function Weather.Init(ctx: any): any
    local remotes = ctx.Remotes.client(DEFINITION)
    local changedEvent = remotes.Changed :: RemoteEvent

    local part = Instance.new("Part")
    part.Name, part.Size, part.Anchored = "WeatherEmitter", Vector3.new(44, 1, 44), true
    part.CanCollide, part.CanQuery, part.CanTouch = false, false, false
    part.Transparency, part.Parent = 1, Workspace

    local emitter = Instance.new("ParticleEmitter")
    emitter.Name = "WeatherParticles"
    emitter.EmissionDirection = Enum.NormalId.Bottom
    emitter.Parent = part
    applyConfig(emitter, "Clear")

    local connections: { RBXScriptConnection } = {
        changedEvent.OnClientEvent:Connect(function(mode: any)
            if type(mode) == "string" then
                applyConfig(emitter, mode)
            end
        end),
        RunService.RenderStepped:Connect(function()
            local origin = followOrigin()
            if origin then
                part.CFrame = CFrame.new(origin + Vector3.new(0, EMITTER_HEIGHT, 0))
            end
        end),
    }
    return { part = part, connections = connections }
end

function Weather.Destroy(_ctx: any, api: any)
    if type(api) ~= "table" then
        return
    end
    for _, conn in ipairs(api.connections or {}) do
        conn:Disconnect()
    end
    api.connections = {}
    if api.part then
        api.part:Destroy()
        api.part = nil
    end
end

return Weather
