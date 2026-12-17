--!strict
-- Inventory (server): persists owned items and equipped slots (Weapon/Armor/Accessory),
-- exposes grant/equip/unequip/getStats APIs, and syncs state to clients via Remotes.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Bag = require(ReplicatedStorage.Framework.Capability.Inventory.Bag)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)

local Inventory = { Id = "Inventory" }
local DEFINITION = { Folder = "Inventory", Events = { "State" }, Functions = { "Equip" } }
local COUNT_PREFIX = "inv_count_"
local EQUIP_PREFIX = "inv_eq_"

local function countKey(itemId: string): string
    return `{COUNT_PREFIX}{itemId}`
end

local function equipKey(slot: string): string
    return `{EQUIP_PREFIX}{slot}`
end

function Inventory.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local catalog = Bag.normalise(ctx.Config)
    local changed = Signal.new()

    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local equipFunction = remotes.Equip :: RemoteFunction

    local states: { [Player]: Bag.State } = {}
    local sent: { [Player]: string } = {}

    local function loadFromPersistence(player: Player): Bag.State
        local profile = persistence.get(player)
        local stats = profile.stats or {}
        local state = Bag.emptyState()

        for _, item in ipairs(catalog) do
            local count = stats[countKey(item.Id)] or 0
            if count > 0 then
                state.Items[item.Id] = count
            end
        end

        for _, slot in ipairs(Bag.SLOTS) do
            local idx = stats[equipKey(slot)] or 0
            if idx >= 1 and idx <= #catalog then
                local item = catalog[idx]
                if item and item.Slot == slot and Bag.hasItem(state, item.Id) then
                    state.Equipped[slot :: Bag.Slot] = item.Id
                end
            end
        end

        states[player] = state
        return state
    end

    local function stateFor(player: Player): Bag.State
        local existing = states[player]
        if existing then
            return existing
        end
        return loadFromPersistence(player)
    end

    local function buildPayload(player: Player): (string, { [string]: any })
        local state = stateFor(player)
        local snapshot = Bag.snapshot(state, catalog)
        local totals = Bag.statTotals(state, catalog)
        local parts: { string } = {}
        for _, entry in ipairs(snapshot) do
            table.insert(parts, `{entry.Id}={entry.Count}:{tostring(entry.Equipped)}`)
        end
        return table.concat(parts, ","),
            {
                Items = snapshot,
                Equipped = {
                    Weapon = state.Equipped.Weapon,
                    Armor = state.Equipped.Armor,
                    Accessory = state.Equipped.Accessory,
                },
                Stats = totals,
            }
    end

    local function push(player: Player)
        local signature, payload = buildPayload(player)
        if sent[player] == signature then
            return
        end
        sent[player] = signature
        stateEvent:FireClient(player, payload)
    end

    local function persistSlot(player: Player, slot: Bag.Slot, itemId: string?)
        if itemId == nil then
            persistence.setCounter(player, equipKey(slot), 0)
            return
        end
        local _, index = Bag.find(catalog, itemId)
        persistence.setCounter(player, equipKey(slot), index or 0)
    end

    local function grant(player: Player, itemId: string, amount: number?): (boolean, string?)
        local item = Bag.find(catalog, itemId)
        if not item then
            return false, "unknown item"
        end
        local state = stateFor(player)
        Bag.addItem(state, catalog, itemId, amount)
        persistence.setCounter(player, countKey(itemId), Bag.countOf(state, itemId))
        changed:fire(player, state)
        push(player)
        return true, nil
    end

    local function equip(player: Player, itemId: string): (boolean, string?)
        local state = stateFor(player)
        local ok, reason = Bag.equip(state, catalog, itemId)
        if not ok then
            return false, reason
        end
        local item = Bag.find(catalog, itemId)
        if item then
            persistSlot(player, item.Slot, item.Id)
        end
        changed:fire(player, state)
        push(player)
        return true, nil
    end

    local function unequip(player: Player, slotOrItemId: string): (boolean, string?)
        local state = stateFor(player)
        local targetSlot: Bag.Slot? = nil
        if slotOrItemId == "Weapon" or slotOrItemId == "Armor" or slotOrItemId == "Accessory" then
            targetSlot = slotOrItemId :: Bag.Slot
        else
            local item = Bag.find(catalog, slotOrItemId)
            if item then
                targetSlot = item.Slot
            end
        end

        local ok, reason = Bag.unequip(state, catalog, slotOrItemId)
        if not ok then
            return false, reason
        end
        if targetSlot then
            persistSlot(player, targetSlot, nil)
        end
        changed:fire(player, state)
        push(player)
        return true, nil
    end

    persistence.loaded:connect(function(player: Player)
        loadFromPersistence(player)
        push(player)
    end)

    Players.PlayerRemoving:Connect(function(player: Player)
        states[player] = nil
        sent[player] = nil
    end)

    equipFunction.OnServerInvoke = function(player: Player, request: any): (boolean, string?)
        if type(request) == "string" then
            local state = stateFor(player)
            local item = Bag.find(catalog, request)
            if item and state.Equipped[item.Slot] == item.Id then
                return unequip(player, item.Id)
            end
            return equip(player, request)
        elseif type(request) == "table" then
            local action = request.Action
            local id = request.Id
            if type(id) ~= "string" then
                return false, "invalid item id"
            end
            if action == "unequip" then
                return unequip(player, id)
            elseif action == "equip" or action == nil then
                return equip(player, id)
            end
            return false, "unknown action"
        end
        return false, "invalid request"
    end

    return {
        catalog = catalog,
        changed = changed,
        getState = stateFor,
        getStats = function(player: Player): Bag.Stats
            return Bag.statTotals(stateFor(player), catalog)
        end,
        grant = grant,
        equip = equip,
        unequip = unequip,
        push = push,
    }
end

return Inventory
