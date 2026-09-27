--!strict
-- Audio (server): tells the client what to play. It connects the hooks the game declared
-- to whatever capabilities are composed, so a game gets sound for its pickups and
-- purchases without writing a line of it.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Mix = require(ReplicatedStorage.Framework.Capabilities.Audio.Mix)

local Audio = { Id = "Audio" }
local DEFINITION = { Folder = "Audio", Events = { "Play" }, Functions = {} }

function Audio.Init(ctx: any): any
    local spec = Mix.normalise(ctx.Config)
    local log = ctx.Logger
    local remotes = ctx.Remotes.server(DEFINITION)
    local event = remotes.Play :: RemoteEvent

    local function play(player: Player, sfxName: string)
        if spec.Sfx[sfxName] == nil then
            return
        end
        -- A player who is already gone cannot be sent a sound.
        if player.Parent == nil then
            return
        end
        event:FireClient(player, sfxName)
    end

    local quiet = spec.Ambient == nil and next(spec.Sfx) == nil

    -- The hooks are resolved lazily: a hook naming a capability this game does not
    -- compose is skipped with a line, never a crash.
    for _, hook in ipairs(spec.Hooks) do
        local capability = ctx.get(hook.Capability)
        local signal = if capability then capability[hook.Signal] else nil
        if signal == nil then
            log:warn(`Audio: no {hook.Capability}.{hook.Signal} to hook a sound to, skipping it`)
        else
            signal:connect(function(player: Player)
                play(player, hook.Sfx)
            end)
        end
    end

    if quiet then
        log:warn("Audio: this game declares no sounds, so it will be silent")
    end

    return { spec = spec, play = play }
end

return Audio
