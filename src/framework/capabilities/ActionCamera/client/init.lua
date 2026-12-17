--!strict
-- ActionCamera (client): smooth angled top-down camera and ground aim ring.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local CameraSpec = require(ReplicatedStorage.Framework.Capability.ActionCamera.CameraSpec)

local ActionCamera = { Id = "ActionCamera" }

local function makeAimRing(radius: number): Part
    local ring = Instance.new("Part")
    ring.Name = "ActionAimRing"
    ring.Shape = Enum.PartType.Cylinder
    ring.Anchored = true
    ring.CanCollide = false
    ring.CastShadow = false
    ring.Material = Enum.Material.Neon
    ring.Color = Color3.fromRGB(255, 196, 72)
    ring.Transparency = 0.65
    ring.Size = Vector3.new(0.12, radius * 2, radius * 2)
    ring.Parent = Workspace
    return ring
end

function ActionCamera.Init(ctx: any): any
    local spec = CameraSpec.resolve(ctx.Config)
    local ring = if spec.ShowAimRing then makeAimRing(spec.RingRadius) else nil
    return {
        spec = spec,
        ring = ring,
        connection = nil :: RBXScriptConnection?,
        running = true,
    }
end

function ActionCamera.Start(_ctx: any, api: any)
    local spec: CameraSpec.Spec = api.spec
    local player = Players.LocalPlayer
    local camera = Workspace.CurrentCamera
    if camera then
        camera.FieldOfView = spec.Fov
    end

    api.connection = RunService.RenderStepped:Connect(function(dt: number)
        if not api.running then
            return
        end
        local cam = Workspace.CurrentCamera
        local char = player.Character
        local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
        if not cam or not root or not root:IsA("BasePart") then
            return
        end

        cam.CameraType = Enum.CameraType.Scriptable
        cam.FieldOfView = spec.Fov
        local focusPos = root.Position + Vector3.new(0, 1.5, 0)
        local desiredPos = focusPos + Vector3.new(0, spec.Height, spec.BackOffset)
        local desiredCFrame = CFrame.lookAt(desiredPos, focusPos)
        local alpha = math.clamp(dt * spec.Smoothness, 0, 1)
        cam.CFrame = cam.CFrame:Lerp(desiredCFrame, alpha)

        if api.ring then
            api.ring.CFrame = CFrame.new(root.Position.X, root.Position.Y - 2.9, root.Position.Z)
                * CFrame.Angles(0, 0, math.rad(90))
        end
    end)
end

function ActionCamera.Destroy(_ctx: any, api: any)
    api.running = false
    if api.connection then
        api.connection:Disconnect()
    end
    if api.ring then
        api.ring:Destroy()
    end
    local cam = Workspace.CurrentCamera
    if cam then
        cam.CameraType = Enum.CameraType.Custom
    end
end

return ActionCamera
