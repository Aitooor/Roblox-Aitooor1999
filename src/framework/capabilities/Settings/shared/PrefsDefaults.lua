--!strict
-- Default state construction and immutable toggle transitions for player preferences.

local PrefsSchema = require("./PrefsSchema")

export type Key = PrefsSchema.Key
export type State = PrefsSchema.State

local PrefsDefaults = {}

function PrefsDefaults.defaults(config: any?): State
    local cameraMode = PrefsSchema.DEFAULT_CAMERA_MODE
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

function PrefsDefaults.toggle(state: State, key: string, override: any?): State
    if not PrefsSchema.isValidKey(key) then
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
            nextState.CameraMode = PrefsSchema.nextCameraMode(state.CameraMode)
        end
    end

    return nextState
end

return PrefsDefaults
