--!strict
-- Inventory (server): persists owned items and equipped slots (Weapon/Armor/Accessory),
-- exposes grant/equip/unequip/getStats APIs, and syncs state to clients via Remotes.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Bag = require(ReplicatedStorage.Framework.Capability.Inventory.Bag)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)

local Actions = require(script.Actions)
local EquipHandler = require(script.EquipHandler)
local Store = require(script.Store)
local Sync = require(script.Sync)

local Inventory = { Id = "Inventory" }
local DEFINITION = { Folder = "Inventory", Events = { "State" }, Functions = { "Equip" } }

function Inventory.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local catalog = Bag.normalise(ctx.Config)
    local changed = Signal.new()

    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local equipFunction = remotes.Equip :: RemoteFunction

    local store = Store.new(persistence, catalog)
    local sync = Sync.new(catalog, stateEvent, store.stateFor)
    local actions = Actions.new(catalog, store, changed, sync.push)

    persistence.loaded:connect(function(player: Player)
        store.load(player)
        sync.push(player)
    end)

    Players.PlayerRemoving:Connect(function(player: Player)
        store.clear(player)
        sync.clear(player)
    end)

    equipFunction.OnServerInvoke = EquipHandler.new(catalog, store.stateFor, actions.equip, actions.unequip)

    return {
        catalog = catalog,
        changed = changed,
        getState = store.stateFor,
        getStats = function(player: Player): Bag.Stats
            return Bag.statTotals(store.stateFor(player), catalog)
        end,
        grant = actions.grant,
        equip = actions.equip,
        unequip = actions.unequip,
        push = sync.push,
    }
end

return Inventory
