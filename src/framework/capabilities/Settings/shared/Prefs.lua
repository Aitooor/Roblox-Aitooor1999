--!strict
-- Pure player preferences for Settings: no Roblox APIs, deterministic, unit-tested.

local Prefs = {}

export type Key = "MusicEnabled" | "SfxEnabled" | "LowGraphics" | "CameraMode"

export type State = {
    MusicEnabled: boolean,
    SfxEnabled: boolean,
    LowGraphics: boolean,
    CameraMode: string,
}

Prefs.ORDER = {
    "MusicEnabled",
    "SfxEnabled",
    "LowGraphics",
    "CameraMode",
} :: { Key }

Prefs.LABELS = {
    MusicEnabled = "Music",
    SfxEnabled = "Sound Effects",
    LowGraphics = "Low Graphics",
    CameraMode = "Camera Mode",
} :: { [Key]: string }

Prefs.CAMERA_MODES = {
    "TopDown",
    "Isometric",
    "ThirdPerson",
    "OverShoulder",
    "ThirdPersonWide",
    "FirstPerson",
    "FirstPersonBob",
} :: { string }

local VALID_KEYS: { [string]: boolean } = {
    MusicEnabled = true,
    SfxEnabled = true,
    LowGraphics = true,
    CameraMode = true,
}

local DEFAULT_CAMERA_MODE = "ThirdPerson"

function Prefs.isValidKey(key: any): boolean
    return type(key) == "string" and VALID_KEYS[key] == true
end

function Prefs.counterKey(key: string): string
    if not Prefs.isValidKey(key) then
        error(`unknown setting key "{tostring(key)}"`, 2)
    end
    return `pref_{key}`
end

function Prefs.nextCameraMode(current: string, allowed: { string }?): string
    local list = if type(allowed) == "table" and #allowed > 0 then allowed else Prefs.CAMERA_MODES
    for index, mode in ipairs(list) do
        if mode == current then
            return list[(index % #list) + 1]
        end
    end
    return list[1]
end

function Prefs.defaults(config: any?): State
    local cameraMode = DEFAULT_CAMERA_MODE
    if
        type(config) == "table"
        and type(config.ActionCamera) == "table"
        and type(config.ActionCamera.Mode) == "string"
    then
        cameraMode = config.ActionCamera.Mode
    end
    local music = true
    local sfx = true
    local lowGfx = false
    if type(config) == "table" and type(config.Settings) == "table" then
        if type(config.Settings.MusicEnabled) == "boolean" then
            music = config.Settings.MusicEnabled
        end
        if type(config.Settings.SfxEnabled) == "boolean" then
            sfx = config.Settings.SfxEnabled
        end
        if type(config.Settings.LowGraphics) == "boolean" then
            lowGfx = config.Settings.LowGraphics
        end
        if type(config.Settings.CameraMode) == "string" and config.Settings.CameraMode ~= "" then
            cameraMode = config.Settings.CameraMode
        end
    end
    return {
        MusicEnabled = music,
        SfxEnabled = sfx,
        LowGraphics = lowGfx,
        CameraMode = cameraMode,
    }
end

function Prefs.toCounterValue(key: Key, value: boolean | string): number
    if key == "CameraMode" then
        for index, mode in ipairs(Prefs.CAMERA_MODES) do
            if mode == value then
                return index
            end
        end
        return 0
    end
    return if value == true then 1 else 0
end

function Prefs.fromStats(stats: { [string]: number }?, config: any?): State
    local state = Prefs.defaults(config)
    if type(stats) ~= "table" then
        return state
    end

    local musicRaw = stats[Prefs.counterKey("MusicEnabled")]
    if type(musicRaw) == "number" then
        state.MusicEnabled = musicRaw >= 1
    end

    local sfxRaw = stats[Prefs.counterKey("SfxEnabled")]
    if type(sfxRaw) == "number" then
        state.SfxEnabled = sfxRaw >= 1
    end

    local lowRaw = stats[Prefs.counterKey("LowGraphics")]
    if type(lowRaw) == "number" then
        state.LowGraphics = lowRaw >= 1
    end

    local camRaw = stats[Prefs.counterKey("CameraMode")]
    if type(camRaw) == "number" and camRaw >= 1 and camRaw <= #Prefs.CAMERA_MODES then
        state.CameraMode = Prefs.CAMERA_MODES[math.floor(camRaw)]
    end

    return state
end

function Prefs.toggle(state: State, key: string, override: any?): State
    if not Prefs.isValidKey(key) then
        error(`unknown setting key "{tostring(key)}"`, 2)
    end

    local nextState: State = {
        MusicEnabled = state.MusicEnabled,
        SfxEnabled = state.SfxEnabled,
        LowGraphics = state.LowGraphics,
        CameraMode = state.CameraMode,
    }

    if key == "MusicEnabled" then
        nextState.MusicEnabled = if type(override) == "boolean" then override else not state.MusicEnabled
    elseif key == "SfxEnabled" then
        nextState.SfxEnabled = if type(override) == "boolean" then override else not state.SfxEnabled
    elseif key == "LowGraphics" then
        nextState.LowGraphics = if type(override) == "boolean" then override else not state.LowGraphics
    elseif key == "CameraMode" then
        if type(override) == "string" and override ~= "" then
            nextState.CameraMode = override
        else
            nextState.CameraMode = Prefs.nextCameraMode(state.CameraMode)
        end
    end

    return nextState
end

function Prefs.formatValue(state: State, key: Key): string
    if key == "CameraMode" then
        return state.CameraMode
    end
    local enabled = if key == "MusicEnabled"
        then state.MusicEnabled
        elseif key == "SfxEnabled" then state.SfxEnabled
        else state.LowGraphics
    return if enabled then "ON" else "OFF"
end

return Prefs
