--!strict
-- Vfx (server): exposes trigger(player, effectName, position?) which fires the
-- Vfx/Play remote for validated effect presets.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Presets = require(ReplicatedStorage.Framework.Capability.Vfx.Presets)

local Vfx = { Id = "Vfx" }
local DEFINITION = { Folder = "Vfx", Events = { "Play" }, Functions = {} }

function Vfx.Init(ctx: any): any
    local presets = Presets.normalise(ctx.Config)
    local remotes = ctx.Remotes.server(DEFINITION)
    local playEvent = remotes.Play :: RemoteEvent

    local function trigger(player: Player, effectName: string, position: Vector3?)
        if player.Parent == nil or type(effectName) ~= "string" then
            return
        end
        if presets[effectName] == nil then
            return
        end
        playEvent:FireClient(player, effectName, position)
    end

    return {
        presets = presets,
        trigger = trigger,
    }
end

return Vfx
