--!strict
local Actions = require(script.Parent.Actions)

return function(env: any, store: any)
    local function load(player: Player): boolean
        return not store or store.load(player, env.ownedByPlayer, env.wheelByPlayer)
    end
    local function persist(player: Player)
        store.persist(player, env.ownedByPlayer[player], env.wheelByPlayer[player])
    end
    local function action(player: Player, op: any, arg1: any, arg2: any): (boolean, any)
        if not load(player) then
            return false, "profile unavailable"
        end
        if op == "state" then
            env.push(player)
            return true, nil
        end
        local ok, result = Actions.handle(env, player, op, arg1, arg2)
        if ok and store and (op == "unlock" or op == "equip" or op == "unequip") then
            persist(player)
        end
        return ok, result
    end
    local function trigger(player: Player, id: any): (boolean, string?)
        if not load(player) then
            return false, "profile unavailable"
        end
        local ok, reason = Actions.triggerLegacy(env, player, id)
        if store then
            persist(player)
        end
        return ok, reason
    end
    return action, trigger
end
