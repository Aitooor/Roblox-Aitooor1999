--!strict
-- Shop (server): a purchase is validated here and nowhere else. The client may ask,
-- but only this decides whether a player can afford an upgrade.
--
-- It also tells the client what there is to buy: a state push on join, on every
-- purchase and whenever the balance moves. The screen is a reflection of this, and
-- the price it shows is the price this one charged.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Offers = require(ReplicatedStorage.Framework.Capability.Shop.Offers)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)
local StateSync = require(script.StateSync)
local Purchase = require(script.Purchase)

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

    local function levelOf(player: Player, offer: Offers.Offer): number
        return persistence.get(player).stats[Offers.levelKey(offer)] or 0
    end

    local push = StateSync.create({
        catalog = catalog,
        persistence = persistence,
        economy = economy,
        stateEvent = stateEvent,
        levelOf = levelOf,
    })

    local purchase = Purchase.create({
        catalog = catalog,
        persistence = persistence,
        economy = economy,
        purchased = purchased,
        push = push,
        levelOf = levelOf,
    })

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
