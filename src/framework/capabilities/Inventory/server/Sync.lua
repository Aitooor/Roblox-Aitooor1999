--!strict
-- Inventory Sync: builds state payloads and pushes deduplicated updates to clients.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Bag = require(ReplicatedStorage.Framework.Capability.Inventory.Bag)

local Sync = {}

function Sync.new(catalog: { Bag.Item }, stateEvent: RemoteEvent, getState: (Player) -> Bag.State)
    local sent: { [Player]: string } = {}

    local function buildPayload(player: Player): (string, { [string]: any })
        local state = getState(player)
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

    local function clear(player: Player)
        sent[player] = nil
    end

    return {
        push = push,
        clear = clear,
    }
end

return Sync
