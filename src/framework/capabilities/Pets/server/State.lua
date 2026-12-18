--!strict
-- The replicated payload of a player's pet state, de-duplicated before each push.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Framework.Capability.Pets.Catalog)
local Types = require(script.Parent.Types)

local State = {}

function State.payload(env: Types.Env, player: Player): (string, { [string]: any })
    local ownedMap: { [string]: boolean } = {}
    local parts: { string } = {}
    for _, pet in ipairs(env.catalog) do
        local owned = env.persistence.hasReward(player, Catalog.ownedKey(pet))
        if owned then
            ownedMap[pet.Id] = true
        end
        table.insert(parts, `{pet.Id}={tostring(owned)}`)
    end
    local equippedId = env.equipped[player]
    local coins = env.economy.get(player)
    table.insert(parts, `eq={equippedId or "none"}`)
    table.insert(parts, `coins={coins}`)
    return table.concat(parts, ","),
        {
            Pets = Catalog.snapshot(env.catalog, ownedMap, equippedId),
            Equipped = equippedId,
            Coins = coins,
        }
end

function State.push(env: Types.Env, player: Player)
    local signature, payload = State.payload(env, player)
    if env.sent[player] == signature then
        return
    end
    env.sent[player] = signature
    env.stateEvent:FireClient(player, payload)
end

return State
