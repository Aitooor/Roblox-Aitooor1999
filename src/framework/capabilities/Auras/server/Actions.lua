--!strict
-- Server action handlers (Roll / Equip) for Auras.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Framework.Capability.Auras.Catalog)

local Actions = {}

function Actions.handle(env: any, player: Player, op: any, id: any): (boolean, any)
    local owned = env.ownedByPlayer[player] or {}
    env.ownedByPlayer[player] = owned
    if op == "Roll" then
        if env.economy.get(player) < env.catalog.RollCost then
            return false, "not enough coins"
        end
        env.economy.add(player, -env.catalog.RollCost, "aura_roll")
        local mult = Catalog.multipliers(env.catalog, env.equippedByPlayer[player])
        local aura = Catalog.roll(env.catalog, mult.Luck)
        local isNew = not owned[aura.Id]
        owned[aura.Id] = true
        env.push(player)
        env.rolledEvent:FireClient(player, { Aura = aura, IsNew = isNew })
        env.rolledSignal:fire(player, aura, isNew)
        return true, aura
    elseif op == "Equip" then
        local aura = if type(id) == "string" then Catalog.find(env.catalog, id) else nil
        if not aura then
            return false, "unknown aura"
        end
        if not owned[aura.Id] then
            return false, "aura not owned"
        end
        env.equippedByPlayer[player] = if env.equippedByPlayer[player] == aura.Id then nil else aura.Id
        env.push(player)
        return true, nil
    end
    return false, "invalid action"
end

return Actions
