--!strict
-- Inventory EquipHandler: handles RemoteFunction equip/unequip requests from clients.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Bag = require(ReplicatedStorage.Framework.Capability.Inventory.Bag)

local EquipHandler = {}

function EquipHandler.new(
    catalog: { Bag.Item },
    getState: (Player) -> Bag.State,
    equip: (Player, string) -> (boolean, string?),
    unequip: (Player, string) -> (boolean, string?)
): (Player, any) -> (boolean, string?)
    return function(player: Player, request: any): (boolean, string?)
        if type(request) == "string" then
            local state = getState(player)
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
end

return EquipHandler
