--!strict
-- Shop state sync (server): builds deterministic offer snapshots and pushes
-- changes to each player once their profile is loaded.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Offers = require(ReplicatedStorage.Framework.Capability.Shop.Offers)

local StateSync = {}

export type Dependencies = {
    catalog: { [string]: Offers.Offer },
    persistence: any,
    economy: any,
    stateEvent: RemoteEvent,
    levelOf: (player: Player, offer: Offers.Offer) -> number,
}

function StateSync.create(deps: Dependencies): (player: Player) -> ()
    local catalog = deps.catalog
    local persistence = deps.persistence
    local economy = deps.economy
    local stateEvent = deps.stateEvent
    local levelOf = deps.levelOf

    -- Deterministic order, so the rows in the screen never shuffle between pushes.
    local ids: { string } = {}
    for id in pairs(catalog) do
        table.insert(ids, id)
    end
    table.sort(ids)

    local function snapshot(player: Player): (string, { [string]: any })
        local rows: { any } = {}
        local signature: { string } = {}
        for _, id in ipairs(ids) do
            local offer = catalog[id]
            local level = levelOf(player, offer)
            local nextLevel = Offers.next(offer, level)
            -- A maxed offer carries no cost, which is how the row knows to say MAX.
            local cost = if nextLevel == nil then nil else nextLevel.cost
            table.insert(rows, {
                Id = offer.Id,
                Name = offer.Name,
                Level = level,
                MaxLevel = offer.MaxLevel,
                Cost = cost,
            })
            table.insert(signature, `{id}={level}`)
        end
        local coins = economy.get(player)
        table.insert(signature, `coins={coins}`)
        return table.concat(signature, ","), { Offers = rows, Coins = coins }
    end

    local sent: { [Player]: string } = {}
    local watched: { [Player]: { any } } = {}

    local function push(player: Player)
        local signature, payload = snapshot(player)
        if sent[player] == signature then
            return
        end
        sent[player] = signature
        stateEvent:FireClient(player, payload)
    end

    -- Nothing is pushed until the profile is loaded, so the screen never shows a
    -- zero that is about to change.
    persistence.loaded:connect(function(player: Player)
        push(player)
        watched[player] = {
            economy.changed:connect(function(changed: Player)
                if changed == player then
                    push(player)
                end
            end),
        }
    end)

    Players.PlayerRemoving:Connect(function(player: Player)
        sent[player] = nil
        local connections = watched[player]
        if connections then
            for _, connection in ipairs(connections) do
                connection:Disconnect()
            end
            watched[player] = nil
        end
    end)

    return push
end

return StateSync
