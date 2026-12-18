--!strict
-- Auras (server): tracks owned/equipped auras, handles Roll/Equip via Remotes, and exposes multipliers.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Framework.Capability.Auras.Catalog)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)
local Actions = require(script.Actions)

local Auras = { Id = "Auras" }
local DEFINITION = { Folder = "Auras", Events = { "State", "Rolled" }, Functions = { "Action" } }

function Auras.Init(ctx: any): any
    local economy = ctx.get("Economy")
    local catalog = Catalog.normalise(ctx.Config)
    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent, rolledEvent = remotes.State :: RemoteEvent, remotes.Rolled :: RemoteEvent
    local actionFn = remotes.Action :: RemoteFunction
    local rolledSignal = Signal.new()

    local ownedByPlayer: { [Player]: { [string]: boolean } } = {}
    local equippedByPlayer: { [Player]: string? } = {}
    local watched: { [Player]: any } = {}

    local function push(player: Player)
        local owned = ownedByPlayer[player] or {}
        local equippedId = equippedByPlayer[player]
        stateEvent:FireClient(player, {
            RollCost = catalog.RollCost,
            Coins = economy.get(player),
            EquippedId = equippedId,
            Auras = Catalog.snapshot(catalog, owned, equippedId),
        })
    end

    local function attachPlayer(player: Player)
        if ownedByPlayer[player] then
            return
        end
        ownedByPlayer[player] = {}
        push(player)
        watched[player] = economy.changed:connect(function(p: Player)
            if p == player then
                push(player)
            end
        end)
    end

    for _, player in ipairs(Players:GetPlayers()) do
        attachPlayer(player)
    end
    local addedConn = Players.PlayerAdded:Connect(attachPlayer)
    local removingConn = Players.PlayerRemoving:Connect(function(player: Player)
        ownedByPlayer[player] = nil
        equippedByPlayer[player] = nil
        local conn = watched[player]
        watched[player] = nil
        if conn then
            conn:Disconnect()
        end
    end)

    local env = {
        economy = economy,
        catalog = catalog,
        ownedByPlayer = ownedByPlayer,
        equippedByPlayer = equippedByPlayer,
        rolledEvent = rolledEvent,
        rolledSignal = rolledSignal,
        push = push,
    }
    actionFn.OnServerInvoke = function(player: Player, op: any, id: any): (boolean, any)
        return Actions.handle(env, player, op, id)
    end

    return {
        catalog = catalog,
        rolled = rolledSignal,
        getMultipliers = function(player: Player): Catalog.Multipliers
            return Catalog.multipliers(catalog, equippedByPlayer[player])
        end,
        addedConn = addedConn,
        removingConn = removingConn,
        watched = watched,
    }
end

function Auras.Destroy(_ctx: any, api: any)
    api.addedConn:Disconnect()
    api.removingConn:Disconnect()
    for _, conn in pairs(api.watched) do
        conn:Disconnect()
    end
end

return Auras
