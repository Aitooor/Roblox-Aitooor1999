--!strict
-- Persistence counter encoding and decoding for player preferences.

local PrefsDefaults = require("./PrefsDefaults")
local PrefsSchema = require("./PrefsSchema")

export type Key = PrefsSchema.Key
export type State = PrefsSchema.State

local PrefsStore = {}

function PrefsStore.toCounterValue(key: Key, value: boolean | string): number
    if key == "CameraMode" then
        for index, mode in ipairs(PrefsSchema.CAMERA_MODES) do
            if mode == value then
                return index
            end
        end
        return 0
    end
    return if value == true then 1 else 0
end

function PrefsStore.fromStats(stats: { [string]: number }?, config: any?): State
    local state = PrefsDefaults.defaults(config)
    if type(stats) ~= "table" then
        return state
    end

    local musicRaw = stats[PrefsSchema.counterKey("MusicEnabled")]
    if type(musicRaw) == "number" then
        state.MusicEnabled = musicRaw >= 1
    end

    local sfxRaw = stats[PrefsSchema.counterKey("SfxEnabled")]
    if type(sfxRaw) == "number" then
        state.SfxEnabled = sfxRaw >= 1
    end

    local lowRaw = stats[PrefsSchema.counterKey("LowGraphics")]
    if type(lowRaw) == "number" then
        state.LowGraphics = lowRaw >= 1
    end

    local camRaw = stats[PrefsSchema.counterKey("CameraMode")]
    if type(camRaw) == "number" and camRaw >= 1 and camRaw <= #PrefsSchema.CAMERA_MODES then
        state.CameraMode = PrefsSchema.CAMERA_MODES[math.floor(camRaw)]
    end

    return state
end

return PrefsStore
