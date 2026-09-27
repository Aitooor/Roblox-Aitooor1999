--!strict
-- Audio (client): owns the sound groups, the ambient loop and the SFX. It decides
-- nothing; it plays what the server says and what the config declares.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Mix = require(ReplicatedStorage.Framework.Capabilities.Audio.Mix)

local Audio = { Id = "Audio" }
local DEFINITION = { Folder = "Audio", Events = { "Play" }, Functions = {} }

local function group(name: string, parent: Instance): SoundGroup
    local existing = parent:FindFirstChild(name)
    if existing and existing:IsA("SoundGroup") then
        return existing
    end
    local created = Instance.new("SoundGroup")
    created.Name = name
    created.Parent = parent
    return created
end

local function newSound(spec: Mix.Sound, parent: Instance): Sound
    local sound = Instance.new("Sound")
    sound.Name = spec.SoundId
    sound.SoundId = spec.SoundId
    sound.Volume = spec.Volume
    sound.PlaybackSpeed = spec.Pitch
    sound.Looped = spec.Looped
    sound.Parent = parent
    return sound
end

function Audio.Init(ctx: any): any
    local spec = Mix.normalise(ctx.Config)
    local remotes = ctx.Remotes.client(DEFINITION)
    local event = remotes.Play :: RemoteEvent

    local groups = group("Audio", SoundService)
    local ambientGroup = group("Ambient", groups)
    local sfxGroup = group("Sfx", groups)

    if spec.Ambient then
        local ambient = newSound(spec.Ambient, ambientGroup)
        ambient:Play()
    end

    local function play(name: string)
        local configured = spec.Sfx[name]
        if not configured then
            return
        end
        local sound = newSound(configured, sfxGroup)
        sound:Play()
        sound.Ended:Once(function()
            sound:Destroy()
        end)
    end

    event.OnClientEvent:Connect(play)

    return { play = play, spec = spec }
end

return Audio
