--!strict
-- Zones (server): builds physical translucent gate barriers in Workspace.Zones with
-- BillboardGui coin prices and unlocks persistently on touch when the player has enough coins.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Gates = require(ReplicatedStorage.Framework.Capability.Zones.Gates)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)

local GateBuilder = require(script.GateBuilder)
local GateUnlock = require(script.GateUnlock)

local Zones = { Id = "Zones" }
local DEFINITION = { Folder = "Zones", Events = { "State", "Unlocked" }, Functions = {} }

function Zones.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local economy = ctx.get("Economy")
    local gates = Gates.normalise(ctx.Config)
    local unlocked = Signal.new()

    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local unlockedEvent = remotes.Unlocked :: RemoteEvent

    local folder = Instance.new("Folder")
    folder.Name = "Zones"
    folder.Parent = Workspace

    local unlock = GateUnlock.new(persistence, economy, gates, unlocked, unlockedEvent)
    local partsById: { [string]: Part } = {}

    for _, gate in ipairs(gates) do
        local part = GateBuilder.buildPart(gate, folder)
        partsById[gate.Id] = part
        unlock.bindTouch(part, gate)
    end

    persistence.loaded:connect(function(player: Player)
        stateEvent:FireClient(player, unlock.unlockedIdsFor(player))
    end)

    Players.PlayerRemoving:Connect(function(player: Player)
        unlock.clearPlayer(player)
    end)

    return {
        gates = gates,
        unlocked = unlocked,
        tryUnlock = unlock.tryUnlock,
        folder = folder,
        partsById = partsById,
    }
end

function Zones.Start(ctx: any, api: any)
    GateBuilder.spawnPortals(ctx, api)
end

function Zones.Destroy(_ctx: any, api: any)
    if api.folder then
        api.folder:Destroy()
    end
end

return Zones
