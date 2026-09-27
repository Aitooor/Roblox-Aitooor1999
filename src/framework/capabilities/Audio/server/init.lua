--!strict
-- Audio (server): tells the client what to play. It connects the hooks the game declared
-- to whatever capabilities are composed, so a game gets sound for its pickups and
-- purchases without writing a line of it.
--
-- The hooks are resolved in `Start`, not in `Init`: the capabilities they name are
-- initialised after this one, so looking them up earlier would find nothing.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Mix = require(ReplicatedStorage.Framework.Capabilities.Audio.Mix)

local Audio = { Id = "Audio" }
local DEFINITION = { Folder = "Audio", Events = { "Play" }, Functions = {} }

function Audio.Init(ctx: any): any
    local log = ctx.Logger

    -- The remote is created before anything that can throw, so the client always finds
    -- the folder it waits for.
    local remotes = ctx.Remotes.server(DEFINITION)
    local event = remotes.Play :: RemoteEvent

    local spec = Mix.normalise(ctx.Config)
    local connections: { any } = {}

    if spec.Ambient == nil and next(spec.Sfx) == nil then
        log:warn("Audio: this game declares no sounds, so it will be silent")
    end

    return {
        spec = spec,
        event = event,
        connections = connections,
        -- A player who is already gone cannot be sent a sound.
        play = function(player: Player, sfxName: string)
            if spec.Sfx[sfxName] == nil or player.Parent == nil then
                return
            end
            event:FireClient(player, sfxName)
        end,
    }
end

function Audio.Start(ctx: any, api: any)
    local log = ctx.Logger
    local spec = api.spec

    for _, hook in ipairs(spec.Hooks) do
        local capability = ctx.get(hook.Capability)
        local signal = if capability then capability[hook.Signal] else nil

        if capability == nil then
            log:warn(`Audio: {hook.Capability} is not composed, so the {hook.Sfx} hook is skipped`)
        elseif type(signal) ~= "table" or type(signal.connect) ~= "function" then
            log:warn(`Audio: {hook.Capability} has no signal named {hook.Signal}, so {hook.Sfx} is skipped`)
        else
            table.insert(
                api.connections,
                signal:connect(function(player: Player)
                    api.play(player, hook.Sfx)
                end)
            )
        end
    end
end

function Audio.Destroy(_ctx: any, api: any)
    for _, connection in ipairs(api.connections) do
        connection:Disconnect()
    end
    api.connections = {}
end

return Audio
