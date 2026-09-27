--!strict
-- Audio (client): owns the sound groups, the ambient loop and the SFX. It decides
-- nothing; it plays what the server says and what the config declares.

local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local Mix = require(ReplicatedStorage.Framework.Capabilities.Audio.Mix)

local Audio = { Id = "Audio" }
local DEFINITION = { Folder = "Audio", Events = { "Play" }, Functions = {} }

local FADE_SECONDS = 2
-- Even a well-formed id can be wrong, and a sound that never ends must not live for
-- ever: every SFX is bounded, whatever the asset does.
local SFX_LIFETIME = 10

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

local function newSound(spec: Mix.Sound, name: string, parent: Instance): Sound
    local sound = Instance.new("Sound")
    sound.Name = name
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

    local ambient: Sound? = nil
    if spec.Ambient then
        ambient = newSound(spec.Ambient, "Ambient", ambientGroup)
        -- It is the loop that matters, not the teardown: silence on removal, no extra play.
        ambient.PlayOnRemove = false
        ambient:Play()

        -- A short fade-in, so a loop starting at full volume does not jar.
        local started = os.clock()
        local target = spec.Ambient.Volume
        ambient.Volume = 0
        ambientGroup.Volume = 0
        task.spawn(function()
            while ambient.Parent ~= nil do
                local progress = (os.clock() - started) / FADE_SECONDS
                if progress >= 1 then
                    return
                end
                local level = Mix.fade(0, target, progress)
                if ambient.Parent ~= nil then
                    ambient.Volume = level
                end
                RunService.Heartbeat:Wait()
            end
        end)
    end

    local function play(name: string)
        local configured = spec.Sfx[name]
        if not configured then
            return
        end
        local sound = newSound(configured, name, sfxGroup)
        -- Bounded first: a sound whose asset never loads never fires `Ended`.
        Debris:AddItem(sound, SFX_LIFETIME)
        sound:Play()
        sound.Ended:Once(function()
            sound:Destroy()
        end)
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
