--!strict
-- Per-mode player/camera defaults.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local CameraSpec = require(ReplicatedStorage.Framework.Capability.ActionCamera.CameraSpec)

local ModeDefaults = {}

function ModeDefaults.isScriptableMode(mode: CameraSpec.CameraMode): boolean
    return mode == "TopDown" or mode == "Isometric"
end

function ModeDefaults.apply(player: Player, mode: CameraSpec.CameraMode, spec: CameraSpec.Spec)
    local preset = CameraSpec.PRESETS[mode]
    local cam = Workspace.CurrentCamera
    local fov = if mode == spec.Mode then spec.Fov else preset.Fov
    local minZoom = if mode == spec.Mode then spec.MinZoom else preset.MinZoom
    local maxZoom = if mode == spec.Mode then spec.MaxZoom else preset.MaxZoom

    if cam then
        cam.FieldOfView = fov
        if ModeDefaults.isScriptableMode(mode) then
            cam.CameraType = Enum.CameraType.Scriptable
        else
            cam.CameraType = Enum.CameraType.Custom
        end
    end

    if mode == "FirstPerson" or mode == "FirstPersonBob" then
        player.CameraMode = Enum.CameraMode.LockFirstPerson
    else
        player.CameraMode = Enum.CameraMode.Classic
        player.CameraMinZoomDistance = minZoom
        player.CameraMaxZoomDistance = maxZoom
    end

    local char = player.Character
    local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
    if hum then
        if mode == "OverShoulder" then
            hum.CameraOffset = Vector3.new(2.2, 1.5, 0)
        else
            hum.CameraOffset = Vector3.zero
        end
    end
end

return ModeDefaults
