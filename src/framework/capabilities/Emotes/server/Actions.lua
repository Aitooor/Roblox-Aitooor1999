--!strict
-- Server action handlers for Emotes (play, stop, unlock, equip, unequip, legacy trigger).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Catalog = require(ReplicatedStorage.Framework.Capability.Emotes.Catalog)
local WheelSlots = require(ReplicatedStorage.Framework.Capability.Emotes.WheelSlots)

local Actions = {}
local COOLDOWN_SECONDS = 0.25

local function playEmote(env: any, player: Player, emote: Catalog.Emote): (boolean, string?)
    local now = os.clock()
    if now - (env.cooldownByPlayer[player] or 0) < COOLDOWN_SECONDS then
        return false, "cooldown"
    end
    env.cooldownByPlayer[player], env.activeByPlayer[player] = now, emote.Id
    env.playEvent:FireAllClients(player, emote.Id, emote.Duration, emote.Loop)
    env.push(player)
    return true, nil
end

local function ensureOwned(env: any, player: Player): { [string]: boolean }
    local owned = env.ownedByPlayer[player] or Catalog.defaultOwned(env.catalog)
    env.ownedByPlayer[player] = owned
    return owned
end

function Actions.handle(env: any, player: Player, op: any, arg1: any, arg2: any): (boolean, any)
    if type(op) ~= "string" then
        return false, "invalid op"
    end
    local owned = ensureOwned(env, player)
    local wheel = env.wheelByPlayer[player] or WheelSlots.defaultWheel(env.catalog)
    env.wheelByPlayer[player] = wheel

    if op == "stop" then
        env.activeByPlayer[player] = nil
        env.playEvent:FireAllClients(player, nil, 0, false)
        env.push(player)
        return true, nil
    elseif op == "unequip" then
        local ok = WheelSlots.unequip(wheel, arg1)
        if ok then
            env.push(player)
        end
        return ok, if ok then nil else "empty slot"
    end

    local emote = if type(arg1) == "string" then Catalog.getEmote(env.catalog, arg1) else nil
    if not emote then
        return false, "unknown emote"
    end
    if op == "play" then
        if emote.Cost <= 0 then
            owned[emote.Id] = true
        end
        if owned[emote.Id] == true then
            return playEmote(env, player, emote)
        end
        return false, "not owned"
    elseif op == "unlock" then
        local ok, reason = Catalog.canUnlock(owned, math.huge, emote)
        if not ok then
            return false, reason
        end
        if not env.spend(player, emote.Cost) then
            return false, "not enough coins"
        end
        owned[emote.Id] = true
        WheelSlots.equip(wheel, owned, emote.Id, nil)
        env.push(player)
        return true, nil
    elseif op == "equip" then
        local ok, slot, reason = WheelSlots.equip(wheel, owned, emote.Id, arg2)
        if ok then
            env.push(player)
        end
        return ok, if ok then slot else reason
    end
    return false, "unknown op"
end

function Actions.triggerLegacy(env: any, player: Player, id: any): (boolean, string?)
    local emote = if type(id) == "string" then Catalog.getEmote(env.catalog, id) else nil
    if not emote then
        return false, "unknown emote"
    end
    local owned = ensureOwned(env, player)
    if owned[emote.Id] ~= true then
        local ok, reason = Actions.handle(env, player, "unlock", emote.Id, nil)
        if not ok then
            return false, reason
        end
    end
    return playEmote(env, player, emote)
end

return Actions
