--!strict
-- Player-controlled camera modes (third/first person, over-shoulder, head bob).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CameraSpec = require(ReplicatedStorage.Framework.Capability.ActionCamera.CameraSpec)

local CustomView = {}

local function bob(api: any, root: BasePart, hum: Humanoid, preset: any, dt: number)
    local spec: CameraSpec.Spec = api.spec
    local horizSpeed = Vector3.new(root.AssemblyLinearVelocity.X, 0, root.AssemblyLinearVelocity.Z).Magnitude
    local bobIntensity = if spec.Mode == "FirstPersonBob" then spec.BobIntensity else preset.BobIntensity
    if horizSpeed > 1.0 and bobIntensity > 0 then
        api.bobPhase += dt * math.clamp(horizSpeed * 0.65, 6, 14)
        local bobY = math.sin(api.bobPhase) * bobIntensity
        local bobX = math.cos(api.bobPhase * 0.5) * bobIntensity * 0.5
        hum.CameraOffset = hum.CameraOffset:Lerp(Vector3.new(bobX, bobY, 0), math.clamp(dt * 12, 0, 1))
    else
        hum.CameraOffset = hum.CameraOffset:Lerp(Vector3.zero, math.clamp(dt * 10, 0, 1))
    end
end

function CustomView.step(api: any, cam: Camera, root: BasePart, hum: Humanoid?, mode: CameraSpec.CameraMode, dt: number)
    local spec: CameraSpec.Spec = api.spec
    local preset = CameraSpec.PRESETS[mode]
    if api.ring then
        api.ring.Transparency = 1
    end
    if cam.CameraType ~= Enum.CameraType.Custom then
        cam.CameraType = Enum.CameraType.Custom
    end
    cam.FieldOfView = if mode == spec.Mode then spec.Fov else preset.Fov

    if hum then
        if mode == "OverShoulder" then
            hum.CameraOffset = Vector3.new(2.2, 1.5, 0)
        elseif mode == "FirstPersonBob" then
            bob(api, root, hum, preset, dt)
        else
            hum.CameraOffset = Vector3.zero
        end
    end
end

return CustomView
