--!strict
-- Audio (client): owns the sound groups, the ambient loop and the SFX. It decides
-- nothing; it plays what the server says and what the config declares.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Mix = require(ReplicatedStorage.Framework.Capability.Audio.Mix)
local Sounds = require(script.Sounds)

local Audio = { Id = "Audio" }
local DEFINITION = { Folder = "Audio", Events = { "Play" }, Functions = {} }

function Audio.Init(ctx: any): any
    local spec = Mix.normalise(ctx.Config)
    local remotes = ctx.Remotes.client(DEFINITION)
    local event = remotes.Play :: RemoteEvent

    local groups = Sounds.group("Audio", SoundService)
    local ambientGroup = Sounds.group("Ambient", groups)
    local sfxGroup = Sounds.group("Sfx", groups)

    local ambient: Sound? = nil
    if spec.Ambient then
        ambient = Sounds.startAmbient(spec.Ambient, ambientGroup)
    end

    local function play(name: string)
        local configured = spec.Sfx[name]
        if not configured then
            return
        end
        Sounds.playSfx(configured, name, sfxGroup)
    end

    event.OnClientEvent:Connect(play)

    return { play = play, spec = spec, ambient = ambient }
end

function Audio.Destroy(_ctx: any, api: any)
    -- One connection, one ambient: a second Init must not stack a second loop.
    if api.ambient then
        api.ambient:Destroy()
        api.ambient = nil
    end
end

return Audio
