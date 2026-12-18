--!strict
-- Validates and constructs individual Sound entries from raw audio config.

local MixTypes = require("./MixTypes")
local Volume = require("./Volume")

export type Sound = MixTypes.Sound

local SoundSpec = {}

local ASSET_ID = "^rbxassetid://%d+$"

local function soundId(value: any, label: string): string
    if type(value) ~= "string" then
        error(`{label}: SoundId must look like rbxassetid://123456`, 3)
    end
    if string.match(value, ASSET_ID) == nil then
        error(`{label}: SoundId must look like rbxassetid://123456`, 3)
    end
    return value
end

function SoundSpec.build(configured: any, looped: boolean, label: string): Sound
    if type(configured) ~= "table" then
        error(`{label} must be a table`, 3)
    end
    return {
        SoundId = soundId(configured.SoundId, label),
        Volume = Volume.volume(configured.Volume),
        Pitch = Volume.clampPitch(Volume.requireNumber(configured.Pitch, 1, `{label}: Pitch`)),
        Looped = configured.Looped == true or looped,
    }
end

return SoundSpec
