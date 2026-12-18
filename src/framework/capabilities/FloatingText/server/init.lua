--!strict
-- FloatingText (server): broadcasts or targets 3D floating text popups to clients.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Spec = require(ReplicatedStorage.Framework.Capability.FloatingText.Spec)

local FloatingText = { Id = "FloatingText" }
local DEFINITION = { Folder = "FloatingText", Events = { "Spawn" }, Functions = { "Ping" } }

function FloatingText.Init(ctx: any): any
    local config = Spec.normalise(ctx.Config)
    local remotes = ctx.Remotes.server(DEFINITION)
    local spawnEvent = remotes.Spawn :: RemoteEvent
    local pingFn = remotes.Ping :: RemoteFunction

    pingFn.OnServerInvoke = function(_player: Player): boolean
        return true
    end

    local function spawn(position: any, kind: string, value: any, customText: string?)
        local payload = Spec.buildPayload(position, kind, value, customText)
        spawnEvent:FireAllClients(payload)
    end

    local function spawnFor(player: Player, position: any, kind: string, value: any, customText: string?)
        if not player or player.Parent == nil then
            return
        end
        local payload = Spec.buildPayload(position, kind, value, customText)
        spawnEvent:FireClient(player, payload)
    end

    return {
        config = config,
        spawn = spawn,
        spawnFor = spawnFor,
    }
end

return FloatingText
