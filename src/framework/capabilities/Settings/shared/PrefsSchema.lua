--!strict
-- Schema, metadata, key validation, and value formatting for player preferences.

local PrefsSchema = {}

export type Key = "MusicEnabled" | "SfxEnabled" | "LowGraphics" | "CameraMode"

export type State = {
    MusicEnabled: boolean,
    SfxEnabled: boolean,
    LowGraphics: boolean,
    CameraMode: string,
}

PrefsSchema.ORDER = {
    "MusicEnabled",
    "SfxEnabled",
    "LowGraphics",
    "CameraMode",
} :: { Key }

PrefsSchema.LABELS = {
    MusicEnabled = "Music",
    SfxEnabled = "Sound Effects",
    LowGraphics = "Low Graphics",
    CameraMode = "Camera Mode",
} :: { [Key]: string }

PrefsSchema.CAMERA_MODES = {
    "TopDown",
    "Isometric",
    "ThirdPerson",
    "OverShoulder",
    "ThirdPersonWide",
    "FirstPerson",
    "FirstPersonBob",
} :: { string }

PrefsSchema.DEFAULT_CAMERA_MODE = "ThirdPerson"

local VALID_KEYS: { [string]: boolean } = {
    MusicEnabled = true,
    SfxEnabled = true,
    LowGraphics = true,
    CameraMode = true,
}

function PrefsSchema.isValidKey(key: any): boolean
    return type(key) == "string" and VALID_KEYS[key] == true
end

function PrefsSchema.counterKey(key: string): string
    if not PrefsSchema.isValidKey(key) then
        error(`unknown setting key "{tostring(key)}"`, 2)
    end
    return `pref_{key}`
end

function PrefsSchema.nextCameraMode(current: string, allowed: { string }?): string
    local list = if type(allowed) == "table" and #allowed > 0 then allowed else PrefsSchema.CAMERA_MODES
    for index, mode in ipairs(list) do
        if mode == current then
            return list[(index % #list) + 1]
        end
    end
    return list[1]
end

function PrefsSchema.formatValue(state: State, key: Key): string
    if key == "CameraMode" then
        return state.CameraMode
    end
    local enabled = if key == "MusicEnabled"
        then state.MusicEnabled
        elseif key == "SfxEnabled" then state.SfxEnabled
        else state.LowGraphics
    return if enabled then "ON" else "OFF"
end

return PrefsSchema
