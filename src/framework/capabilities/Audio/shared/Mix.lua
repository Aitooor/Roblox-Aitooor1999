--!strict
-- Pure audio catalogue and volume maths. The framework never uploads audio (that is
-- the one asset type Roblox charges for), so a game references catalogue ids and this
-- checks their shape. No Roblox API.

local Mix = {}

export type Sound = {
    SoundId: string,
    Volume: number,
    Pitch: number,
    Looped: boolean,
}

export type Hook = {
    Capability: string,
    Signal: string,
    Sfx: string,
}

export type Spec = {
    Ambient: Sound?,
    Sfx: { [string]: Sound },
    Hooks: { Hook },
}

local MAX_VOLUME = 3
local MIN_PITCH = 0.5
local MAX_PITCH = 2
local DEFAULT_VOLUME = 0.5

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

local function number(value: any, fallback: number, label: string): number
    if value == nil then
        return fallback
    end
    if type(value) ~= "number" or value ~= value then
        error(`{label} must be a number`, 3)
    end
    return value
end

function Mix.clampPitch(value: number): number
    return math.clamp(value, MIN_PITCH, MAX_PITCH)
end

function Mix.volume(base: number, delta: number?): number
    local from = math.clamp(number(base, DEFAULT_VOLUME, "the volume"), 0, MAX_VOLUME)
    local change = number(delta, 0, "the volume change")
    return math.clamp(from + change, 0, MAX_VOLUME)
end

function Mix.fade(from: number, to: number, alpha: number): number
    local clamped = math.clamp(alpha, 0, 1)
    return from + (to - from) * clamped
end

local function buildSound(configured: any, looped: boolean, label: string): Sound
    if type(configured) ~= "table" then
        error(`{label} must be a table`, 3)
    end
    return {
        SoundId = soundId(configured.SoundId, label),
        Volume = Mix.volume(configured.Volume),
        Pitch = Mix.clampPitch(number(configured.Pitch, 1, `{label}: Pitch`)),
        Looped = configured.Looped == true or looped,
    }
end

function Mix.normalise(config: any): Spec
    local configured: any = {}
    if type(config) == "table" and config.Audio ~= nil then
        if type(config.Audio) ~= "table" then
            error("Audio must be a table of sounds and hooks", 2)
        end
        configured = config.Audio
    end

    local ambient: Sound? = nil
    if configured.Ambient ~= nil then
        ambient = buildSound(configured.Ambient, true, "Audio.Ambient")
    end

    local sfx: { [string]: Sound } = {}
    if configured.Sfx ~= nil then
        if type(configured.Sfx) ~= "table" then
            error("Audio.Sfx must be a table of named sounds", 2)
        end
        for name, entry in pairs(configured.Sfx) do
            if type(name) ~= "string" or name == "" then
                error("an SFX needs a name", 2)
            end
            sfx[name] = buildSound(entry, false, `Audio.Sfx.{name}`)
        end
    end

    local hooks: { Hook } = {}
    if configured.Hooks ~= nil then
        if type(configured.Hooks) ~= "table" then
            error("Audio.Hooks must be a list", 2)
        end
        local seen: { [string]: boolean } = {}
        local hookList = configured.Hooks :: { any }
        for index, entry in ipairs(hookList) do
            if type(entry) ~= "table" then
                error(`Audio.Hooks #{index} must be a table`, 2)
            end
            if type(entry.Capability) ~= "string" or entry.Capability == "" then
                error(`Audio.Hooks #{index} needs a Capability`, 2)
            end
            if type(entry.Signal) ~= "string" or entry.Signal == "" then
                error(`Audio.Hooks #{index} needs a Signal`, 2)
            end
            if type(entry.Sfx) ~= "string" or sfx[entry.Sfx] == nil then
                error(`Audio.Hooks #{index} names a sound that is not in Audio.Sfx`, 2)
            end

            -- The same signal hooked twice would play two sounds for one event.
            local key = `{entry.Capability}.{entry.Signal}`
            if seen[key] then
                error(`Audio.Hooks: {key} is hooked twice`, 2)
            end
            seen[key] = true

            table.insert(hooks, { Capability = entry.Capability, Signal = entry.Signal, Sfx = entry.Sfx })
        end
    end

    return { Ambient = ambient, Sfx = sfx, Hooks = hooks }
end

return Mix
