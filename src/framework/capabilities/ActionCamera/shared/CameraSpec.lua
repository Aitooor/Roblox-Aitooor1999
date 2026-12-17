--!strict
-- Pure camera spec for ActionCamera: no Roblox APIs, deterministic, unit-tested.

local CameraSpec = {}

export type Spec = {
    Height: number,
    BackOffset: number,
    Fov: number,
    Smoothness: number,
    ShowAimRing: boolean,
    RingRadius: number,
}

local DEFAULTS: Spec = {
    Height = 34,
    BackOffset = 24,
    Fov = 55,
    Smoothness = 10,
    ShowAimRing = true,
    RingRadius = 4.2,
}

local function positive(value: any, fallback: number): number
    if type(value) == "number" and value > 0 then
        return value
    end
    return fallback
end

function CameraSpec.resolve(config: any): Spec
    local raw = if type(config) == "table" then config.ActionCamera else nil
    if type(raw) ~= "table" then
        return table.clone(DEFAULTS)
    end
    return {
        Height = positive(raw.Height, DEFAULTS.Height),
        BackOffset = positive(raw.BackOffset, DEFAULTS.BackOffset),
        Fov = math.clamp(positive(raw.Fov, DEFAULTS.Fov), 20, 90),
        Smoothness = positive(raw.Smoothness, DEFAULTS.Smoothness),
        ShowAimRing = if type(raw.ShowAimRing) == "boolean" then raw.ShowAimRing else DEFAULTS.ShowAimRing,
        RingRadius = positive(raw.RingRadius, DEFAULTS.RingRadius),
    }
end

return CameraSpec
