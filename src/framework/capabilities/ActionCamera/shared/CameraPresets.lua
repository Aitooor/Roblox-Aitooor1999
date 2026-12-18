--!strict
-- Per-mode default camera presets for ActionCamera.

local CameraTypes = require("./CameraTypes")

type CameraMode = CameraTypes.CameraMode
type Preset = CameraTypes.Preset

local PRESETS: { [CameraMode]: Preset } = {
    TopDown = {
        Height = 34,
        BackOffset = 24,
        SideOffset = 0,
        Fov = 55,
        MinZoom = 8,
        MaxZoom = 28,
        BobIntensity = 0.14,
        ShowAimRing = true,
    },
    Isometric = {
        Height = 32,
        BackOffset = 24,
        SideOffset = 24,
        Fov = 50,
        MinZoom = 8,
        MaxZoom = 28,
        BobIntensity = 0.14,
        ShowAimRing = true,
    },
    ThirdPerson = {
        Height = 34,
        BackOffset = 24,
        SideOffset = 0,
        Fov = 70,
        MinZoom = 6,
        MaxZoom = 24,
        BobIntensity = 0.14,
        ShowAimRing = false,
    },
    OverShoulder = {
        Height = 34,
        BackOffset = 24,
        SideOffset = 2.2,
        Fov = 65,
        MinZoom = 5,
        MaxZoom = 14,
        BobIntensity = 0.14,
        ShowAimRing = false,
    },
    ThirdPersonWide = {
        Height = 34,
        BackOffset = 24,
        SideOffset = 0,
        Fov = 82,
        MinZoom = 12,
        MaxZoom = 36,
        BobIntensity = 0.14,
        ShowAimRing = false,
    },
    FirstPerson = {
        Height = 34,
        BackOffset = 24,
        SideOffset = 0,
        Fov = 75,
        MinZoom = 0.5,
        MaxZoom = 0.5,
        BobIntensity = 0,
        ShowAimRing = false,
    },
    FirstPersonBob = {
        Height = 34,
        BackOffset = 24,
        SideOffset = 0,
        Fov = 75,
        MinZoom = 0.5,
        MaxZoom = 0.5,
        BobIntensity = 0.18,
        ShowAimRing = false,
    },
}

return PRESETS
