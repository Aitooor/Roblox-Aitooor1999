--!strict
-- Server-authoritative pet transactions (buy, equip) and their remote entry points.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Framework.Capability.Pets.Catalog)
local Companion = require(script.Parent.Companion)
local State = require(script.Parent.State)
local Types = require(script.Parent.Types)

local Actions = {}

Actions.EQUIPPED_COUNTER = "pet_equipped_index"

function Actions.equip(env: Types.Env, player: Player, id: string): (boolean, string?)
    local pet, index = Catalog.find(env.catalog, id)
    if not pet or not index then
        return false, "unknown pet"
    end
    local owned = env.persistence.hasReward(player, Catalog.ownedKey(pet))
    local ok, reason = Catalog.canEquip(pet, owned, env.equipped[player])
    if not ok then
        return false, reason
    end
    env.equipped[player] = pet.Id
    env.persistence.setCounter(player, Actions.EQUIPPED_COUNTER, index)
    Companion.spawn(env, player, pet)
    env.changed:fire(player, pet.Id)
    State.push(env, player)
    return true, nil
end

function Actions.purchase(env: Types.Env, player: Player, id: string): (boolean, string?)
    local pet, index = Catalog.find(env.catalog, id)
    if not pet or not index then
        return false, "unknown pet"
    end
    local owned = env.persistence.hasReward(player, Catalog.ownedKey(pet))
    local ok, reason = Catalog.canBuy(pet, owned, env.economy.get(player))
    if not ok then
        return false, reason
    end

    env.economy.add(player, -pet.Price, `pet_{pet.Id}`)
    env.persistence.markReward(player, Catalog.ownedKey(pet))
    env.equipped[player] = pet.Id
    env.persistence.setCounter(player, Actions.EQUIPPED_COUNTER, index)
    Companion.spawn(env, player, pet)
    env.changed:fire(player, pet.Id)
    State.push(env, player)
    return true, nil
end

function Actions.bind(env: Types.Env, remotes: any)
    (remotes.Buy :: RemoteFunction).OnServerInvoke = function(player: Player, id: any): (boolean, string?)
        if type(id) ~= "string" then
            return false, "unknown pet"
        end
        return Actions.purchase(env, player, id)
    end
    (remotes.Equip :: RemoteFunction).OnServerInvoke = function(player: Player, id: any): (boolean, string?)
        if type(id) ~= "string" then
            return false, "unknown pet"
        end
        return Actions.equip(env, player, id)
    end
end

return Actions
