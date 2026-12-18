--!strict
-- Audio.Sounds (client): constructs SoundGroups and manages ambient/SFX playback.

local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Mix = require(ReplicatedStorage.Framework.Capability.Audio.Mix)

local FADE_SECONDS = 2
-- Even a well-formed id can be wrong, and a sound that never ends must not live for
-- ever: every SFX is bounded, whatever the asset does.
local SFX_LIFETIME = 10

local Sounds = {}

function Sounds.group(name: string, parent: Instance): SoundGroup
    local existing = parent:FindFirstChild(name)
    if existing and existing:IsA("SoundGroup") then
        return existing
    end
    local created = Instance.new("SoundGroup")
    created.Name = name
    created.Parent = parent
    return created
end

function Sounds.create(spec: Mix.Sound, name: string, parent: Instance): Sound
    local sound = Instance.new("Sound")
    sound.Name = name
    sound.SoundId = spec.SoundId
    sound.Volume = spec.Volume
    sound.PlaybackSpeed = spec.Pitch
    sound.Looped = spec.Looped
    sound.Parent = parent
    return sound
end

function Sounds.startAmbient(spec: Mix.Sound, ambientGroup: SoundGroup): Sound
    local ambient = Sounds.create(spec, "Ambient", ambientGroup)
    -- It is the loop that matters, not the teardown: silence on removal, no extra play.
    ambient.PlayOnRemove = false
    ambient:Play()

    -- A short fade-in, so a loop starting at full volume does not jar.
    local started = os.clock()
    local target = spec.Volume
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

    return ambient
end

function Sounds.playSfx(spec: Mix.Sound, name: string, sfxGroup: SoundGroup)
    local sound = Sounds.create(spec, name, sfxGroup)
    -- Bounded first: a sound whose asset never loads never fires `Ended`.
    Debris:AddItem(sound, SFX_LIFETIME)
    sound:Play()
    sound.Ended:Once(function()
        sound:Destroy()
    end)
end

return Sounds
