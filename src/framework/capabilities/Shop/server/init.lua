--!strict
-- Shop (server): a purchase is validated here and nowhere else. The client may ask,
-- but only this decides whether a player can afford an upgrade.
--
-- It also tells the client what there is to buy: a state push on join, on every
-- purchase and whenever the balance moves. The screen is a reflection of this, and
-- the price it shows is the price this one charged.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Offers = require(ReplicatedStorage.Framework.Capabilities.Shop.Offers)
local Checkout = require(ReplicatedStorage.Framework.Capabilities.Shop.Checkout)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)

local Shop = { Id = "Shop" }
local DEFINITION = { Folder = "Shop", Events = { "State" }, Functions = { "Buy" } }

function Shop.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local economy = ctx.get("Economy")
    local catalog = Offers.normalise(ctx.Config)
    local purchased = Signal.new()

    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local buyFunction = remotes.Buy :: RemoteFunction

    -- Deterministic order, so the rows in the screen never shuffle between pushes.
    local ids: { string } = {}
    for id in pairs(catalog) do
        table.insert(ids, id)
    end
    table.sort(ids)

    local function levelOf(player: Player, offer: Offers.Offer): number
        return persistence.get(player).stats[Offers.levelKey(offer)] or 0
    end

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

    local function purchase(player: Player, id: string): (boolean, string?)
        local offer = catalog[id]
        if not offer then
            return false, "unknown offer"
        end

        local decision = Checkout.decide(offer, levelOf(player, offer), economy.get(player), Offers.next)
        if not decision.ok then
            return false, decision.reason
        end

        -- Server order: take the coins first, then record the level, so a
        -- failure on the second step can never hand out a free upgrade.
        economy.add(player, -decision.cost, `shop_{offer.Id}`)
        persistence.setCounter(player, Offers.levelKey(offer), decision.nextLevel)
        purchased:fire(player, offer.Id, decision.nextLevel)
        push(player)
        return true, nil
    end

    -- The client can send anything at all, so the id is checked here and the verdict is the
    -- return value: a refusal reaches the player as a message instead of silence.
    buyFunction.OnServerInvoke = function(player: Player, id: any): (boolean, string?)
        if type(id) ~= "string" then
            return false, "unknown offer"
        end
        return purchase(player, id)
    end

    return {
        offers = catalog,
        purchased = purchased,
        push = push,
        level = function(player: Player, id: string): number
            local offer = catalog[id]
            if not offer then
                return 0
            end
            return levelOf(player, offer)
        end,
        next = function(player: Player, id: string): { level: number, cost: number }?
            local offer = catalog[id]
            if not offer then
                return nil
            end
            return Offers.next(offer, levelOf(player, offer))
        end,
        purchase = purchase,
    }
end

function Shop.Start(_ctx: any, api: any)
    -- Covers the players who were already in when the capability started.
    for _, player in ipairs(Players:GetPlayers()) do
        api.push(player)
    end
end

return Shop
