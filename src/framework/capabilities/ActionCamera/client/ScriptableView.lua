--!strict
-- Top-down / isometric follow camera and aim ring placement.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CameraSpec = require(ReplicatedStorage.Framework.Capability.ActionCamera.CameraSpec)

local ScriptableView = {}

function ScriptableView.step(api: any, cam: Camera, root: BasePart, mode: CameraSpec.CameraMode, dt: number)
    local spec: CameraSpec.Spec = api.spec
    local preset = CameraSpec.PRESETS[mode]
    cam.CameraType = Enum.CameraType.Scriptable
    cam.FieldOfView = if mode == spec.Mode then spec.Fov else preset.Fov

    local height = if mode == spec.Mode then spec.Height else preset.Height
    local backOffset = if mode == spec.Mode then spec.BackOffset else preset.BackOffset
    local sideOffset = if mode == spec.Mode then spec.SideOffset else preset.SideOffset
    if mode == "Isometric" and sideOffset == 0 then
        sideOffset = backOffset
    end

    local focusPos = root.Position + Vector3.new(0, 1.5, 0)
    local desiredPos = focusPos + Vector3.new(sideOffset, height, backOffset)
    local desiredCFrame = CFrame.lookAt(desiredPos, focusPos)
    local alpha = math.clamp(dt * spec.Smoothness, 0, 1)
    cam.CFrame = cam.CFrame:Lerp(desiredCFrame, alpha)

    if api.ring then
        api.ring.Transparency = 0.65
        api.ring.CFrame = CFrame.new(root.Position.X, root.Position.Y - 2.9, root.Position.Z)
            * CFrame.Angles(0, 0, math.rad(90))
    end
end

return ScriptableView
