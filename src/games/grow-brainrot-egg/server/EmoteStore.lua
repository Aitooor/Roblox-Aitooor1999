--!strict
local PlayerState = require(script.Parent.PlayerState)
local Store = {}

function Store.balance(player: Player): number
    local profile = PlayerState.peek(player)
    return if profile then profile.coins else 0
end

function Store.spend(player: Player, cost: number): boolean
    local profile = PlayerState.peek(player)
    if not profile or profile.coins < cost then
        return false
    end
    profile.coins -= cost
    return true
end

function Store.load(player: Player, owned: any, wheels: any): boolean
    local profile = PlayerState.peek(player)
    if not profile then
        return false
    end
    for id, unlocked in pairs(profile.emotesOwned) do
        owned[player][id] = unlocked
    end
    if profile.emoteWheel then
        local wheel = {}
        for key, id in pairs(profile.emoteWheel) do
            local slot = tonumber(key)
            if slot then
                wheel[slot] = id
            end
        end
        wheels[player] = wheel
    end
    return true
end

function Store.persist(player: Player, owned: { [string]: boolean }, wheel: { [number]: string })
    local profile = PlayerState.peek(player)
    if not profile then
        return
    end
    profile.emotesOwned = table.clone(owned)
    local saved = {}
    for slot, id in pairs(wheel) do
        saved[tostring(slot)] = id
    end
    profile.emoteWheel = saved
    PlayerState.sync(player)
end

return Store
