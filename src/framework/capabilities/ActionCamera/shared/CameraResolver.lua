--!strict
-- Config validation and resolution for ActionCamera's Spec.

local CameraModes = require("./CameraModes")
local CameraPresets = require("./CameraPresets")
local CameraTypes = require("./CameraTypes")

type CameraMode = CameraTypes.CameraMode
type Spec = CameraTypes.Spec

local DEFAULTS: Spec = {
    Mode = "TopDown",
    Height = 34,
    BackOffset = 24,
    SideOffset = 0,
    Fov = 55,
    Smoothness = 10,
    ShowAimRing = true,
    RingRadius = 4.2,
    MinZoom = 8,
    MaxZoom = 28,
    BobIntensity = 0.14,
    AllowSwitch = true,
    CycleModes = CameraModes.ALL,
}

local function positive(value: any, fallback: number): number
    if type(value) == "number" and value > 0 then
        return value
    end
    return fallback
end

local function nonNegative(value: any, fallback: number): number
    if type(value) == "number" and value >= 0 then
        return value
    end
    return fallback
end

local function finiteNumber(value: any, fallback: number): number
    if type(value) == "number" and value == value and math.abs(value) < math.huge then
        return value
    end
    return fallback
end

local CameraResolver = {}

function CameraResolver.resolve(config: any): Spec
    local raw = if type(config) == "table" then config.ActionCamera else nil
    if type(raw) ~= "table" then
        local out = table.clone(DEFAULTS)
        out.CycleModes = table.clone(CameraModes.ALL)
        return out
    end

    local mode: CameraMode = if CameraModes.isValid(raw.Mode) then raw.Mode :: CameraMode else DEFAULTS.Mode
    local preset = CameraPresets[mode]

    local minZoom = positive(raw.MinZoom, preset.MinZoom)
    local maxZoom = math.max(minZoom, positive(raw.MaxZoom, preset.MaxZoom))

    return {
        Mode = mode,
        Height = positive(raw.Height, preset.Height),
        BackOffset = positive(raw.BackOffset, preset.BackOffset),
        SideOffset = finiteNumber(raw.SideOffset, preset.SideOffset),
        Fov = math.clamp(positive(raw.Fov, preset.Fov), 20, 90),
        Smoothness = positive(raw.Smoothness, DEFAULTS.Smoothness),
        ShowAimRing = if type(raw.ShowAimRing) == "boolean" then raw.ShowAimRing else preset.ShowAimRing,
        RingRadius = positive(raw.RingRadius, DEFAULTS.RingRadius),
        MinZoom = minZoom,
        MaxZoom = maxZoom,
        BobIntensity = nonNegative(raw.BobIntensity, preset.BobIntensity),
        AllowSwitch = if type(raw.AllowSwitch) == "boolean" then raw.AllowSwitch else DEFAULTS.AllowSwitch,
        CycleModes = CameraModes.resolveCycleModes(raw.CycleModes),
    }
end

return CameraResolver
