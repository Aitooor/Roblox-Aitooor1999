--!strict
-- Gacha (server): validates coin spend in Economy, rolls weighted rarity with pity counter,
-- grants rolled items to Inventory (resolved lazily in Start), and fires Gacha/Result.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Odds = require(ReplicatedStorage.Framework.Capability.Gacha.Odds)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)

local Gacha = { Id = "Gacha" }
local DEFINITION = { Folder = "Gacha", Events = { "State", "Result" }, Functions = { "Roll" } }
local PITY_COUNTER = "gacha_pity"

function Gacha.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local economy = ctx.get("Economy")
    local spec = Odds.normalise(ctx.Config)
    local percentages = Odds.percentages(spec)
    local rolledSignal = Signal.new()

    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local resultEvent = remotes.Result :: RemoteEvent
    local rollFunction = remotes.Roll :: RemoteFunction

    local inventoryApi: any = nil
    local sent: { [Player]: string } = {}
    local watched: { [Player]: { any } } = {}

    local function pityOf(player: Player): number
        return persistence.get(player).stats[PITY_COUNTER] or 0
    end

    local function buildPayload(player: Player): (string, { [string]: any })
        local coins = economy.get(player)
        local pity = pityOf(player)
        local signature = `{coins}:{pity}:{spec.Cost}`
        return signature,
            {
                Cost = spec.Cost,
                Coins = coins,
                Pity = pity,
                PityThreshold = spec.PityThreshold,
                PityRarity = spec.PityRarity,
                Percentages = percentages,
            }
    end

    local function push(player: Player)
        local signature, payload = buildPayload(player)
        if sent[player] == signature then
            return
        end
        sent[player] = signature
        stateEvent:FireClient(player, payload)
    end

    local function roll(player: Player): (boolean, any)
        local ok, reason = Odds.canRoll(economy.get(player), spec)
        if not ok then
            return false, reason
        end

        economy.add(player, -spec.Cost, "gacha_roll")
        local currentPity = pityOf(player)
        local rarity, nextPity, isPity = Odds.rollRarity(spec, currentPity, math.random())
        persistence.setCounter(player, PITY_COUNTER, nextPity)

        local pool = if inventoryApi and type(inventoryApi.catalog) == "table" then inventoryApi.catalog else {}
        local picked = Odds.pickItem(pool, rarity, math.random())
        local itemPayload: { [string]: any }
        if type(picked) == "table" then
            itemPayload = {
                Id = picked.Id,
                Name = picked.Name,
                Slot = picked.Slot,
                Rarity = picked.Rarity,
                Stats = picked.Stats,
            }
            if inventoryApi and type(inventoryApi.grant) == "function" then
                inventoryApi.grant(player, picked.Id, 1)
            end
        else
            itemPayload = {
                Id = `mystery_{string.lower(rarity)}`,
                Name = `{rarity} Relic`,
                Slot = "Accessory",
                Rarity = rarity,
                Stats = { Attack = 0, Defense = 0, Speed = 0 },
            }
        end

        local result = {
            Item = itemPayload,
            Rarity = rarity,
            IsPity = isPity,
            Pity = nextPity,
            PityThreshold = spec.PityThreshold,
        }

        resultEvent:FireClient(player, result)
        rolledSignal:fire(player, result)
        push(player)
        return true, result
    end

    persistence.loaded:connect(function(player: Player)
        push(player)
        watched[player] = {
            economy.changed:connect(function(changedPlayer: Player)
                if changedPlayer == player then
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

    rollFunction.OnServerInvoke = function(player: Player): (boolean, any)
        return roll(player)
    end

    return {
        spec = spec,
        rolled = rolledSignal,
        roll = roll,
        push = push,
        setInventory = function(api: any)
            inventoryApi = api
        end,
    }
end

function Gacha.Start(ctx: any, api: any)
    local inventory = ctx.get("Inventory")
    if inventory then
        api.setInventory(inventory)
    end
end

return Gacha
