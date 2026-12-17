--!strict
-- Pure camera spec for ActionCamera: no Roblox APIs, deterministic, unit-tested.

local CameraSpec = {}

export type CameraMode =
    "TopDown"
    | "Isometric"
    | "ThirdPerson"
    | "OverShoulder"
    | "ThirdPersonWide"
    | "FirstPerson"
    | "FirstPersonBob"

export type Preset = {
    Height: number,
    BackOffset: number,
    SideOffset: number,
    Fov: number,
    MinZoom: number,
    MaxZoom: number,
    BobIntensity: number,
    ShowAimRing: boolean,
}

export type Spec = {
    Mode: CameraMode,
    Height: number,
    BackOffset: number,
    SideOffset: number,
    Fov: number,
    Smoothness: number,
    ShowAimRing: boolean,
    RingRadius: number,
    MinZoom: number,
    MaxZoom: number,
    BobIntensity: number,
    AllowSwitch: boolean,
    CycleModes: { CameraMode },
}

local ALL_MODES: { CameraMode } = {
    "TopDown",
    "Isometric",
    "ThirdPerson",
    "OverShoulder",
    "ThirdPersonWide",
    "FirstPerson",
    "FirstPersonBob",
}

local MODE_SET: { [string]: boolean } = {}
for _, mode in ipairs(ALL_MODES) do
    MODE_SET[mode] = true
end

CameraSpec.PRESETS = {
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
} :: { [CameraMode]: Preset }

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
    CycleModes = ALL_MODES,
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

local function resolveCycleModes(raw: any): { CameraMode }
    if type(raw) ~= "table" then
        return table.clone(ALL_MODES)
    end
    local modes: { CameraMode } = {}
    for _, item in ipairs(raw) do
        if type(item) == "string" and MODE_SET[item] then
            table.insert(modes, item :: CameraMode)
        end
    end
    if #modes == 0 then
        return table.clone(ALL_MODES)
    end
    return modes
end

function CameraSpec.isValidMode(mode: any): boolean
    return type(mode) == "string" and MODE_SET[mode] == true
end

function CameraSpec.nextMode(current: CameraMode, allowed: { CameraMode }?): CameraMode
    local list = if allowed and #allowed > 0 then allowed else ALL_MODES
    for index, mode in ipairs(list) do
        if mode == current then
            local nextIndex = (index % #list) + 1
            return list[nextIndex]
        end
    end
    return list[1]
end

function CameraSpec.resolve(config: any): Spec
    local raw = if type(config) == "table" then config.ActionCamera else nil
    if type(raw) ~= "table" then
        local out = table.clone(DEFAULTS)
        out.CycleModes = table.clone(ALL_MODES)
        return out
    end

    local mode: CameraMode = if CameraSpec.isValidMode(raw.Mode) then raw.Mode :: CameraMode else DEFAULTS.Mode
    local preset = CameraSpec.PRESETS[mode]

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
        CycleModes = resolveCycleModes(raw.CycleModes),
    }
end

return CameraSpec
