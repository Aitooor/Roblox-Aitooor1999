--!strict
-- Normalises raw Audio configuration tables into a validated Spec.

local MixTypes = require("./MixTypes")
local SoundSpec = require("./SoundSpec")

export type Sound = MixTypes.Sound
export type Hook = MixTypes.Hook
export type Spec = MixTypes.Spec

local Normalise = {}

local function normaliseSfx(rawSfx: any): { [string]: Sound }
    local sfx: { [string]: Sound } = {}
    if rawSfx == nil then
        return sfx
    end
    if type(rawSfx) ~= "table" then
        error("Audio.Sfx must be a table of named sounds", 3)
    end
    for name, entry in pairs(rawSfx) do
        if type(name) ~= "string" or name == "" then
            error("an SFX needs a name", 3)
        end
        sfx[name] = SoundSpec.build(entry, false, `Audio.Sfx.{name}`)
    end
    return sfx
end

local function normaliseHooks(rawHooks: any, sfx: { [string]: Sound }): { Hook }
    local hooks: { Hook } = {}
    if rawHooks == nil then
        return hooks
    end
    if type(rawHooks) ~= "table" then
        error("Audio.Hooks must be a list", 3)
    end
    local seen: { [string]: boolean } = {}
    local hookList = rawHooks :: { any }
    for index, entry in ipairs(hookList) do
        if type(entry) ~= "table" then
            error(`Audio.Hooks #{index} must be a table`, 3)
        end
        if type(entry.Capability) ~= "string" or entry.Capability == "" then
            error(`Audio.Hooks #{index} needs a Capability`, 3)
        end
        if type(entry.Signal) ~= "string" or entry.Signal == "" then
            error(`Audio.Hooks #{index} needs a Signal`, 3)
        end
        if type(entry.Sfx) ~= "string" or sfx[entry.Sfx] == nil then
            error(`Audio.Hooks #{index} names a sound that is not in Audio.Sfx`, 3)
        end

        -- The same signal hooked twice would play two sounds for one event.
        local key = `{entry.Capability}.{entry.Signal}`
        if seen[key] then
            error(`Audio.Hooks: {key} is hooked twice`, 3)
        end
        seen[key] = true

        table.insert(hooks, { Capability = entry.Capability, Signal = entry.Signal, Sfx = entry.Sfx })
    end
    return hooks
end

function Normalise.normalise(config: any): Spec
    local configured: any = {}
    if type(config) == "table" and config.Audio ~= nil then
        if type(config.Audio) ~= "table" then
            error("Audio must be a table of sounds and hooks", 2)
        end
        configured = config.Audio
    end

    local ambient: Sound? = nil
    if configured.Ambient ~= nil then
        ambient = SoundSpec.build(configured.Ambient, true, "Audio.Ambient")
    end

    local sfx = normaliseSfx(configured.Sfx)
    local hooks = normaliseHooks(configured.Hooks, sfx)

    return { Ambient = ambient, Sfx = sfx, Hooks = hooks }
end

return Normalise
