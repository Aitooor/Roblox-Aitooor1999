--!strict
-- Gacha (server): validates coin spend in Economy, rolls weighted rarity with pity counter,
-- grants rolled items to Inventory (resolved lazily in Start), and fires Gacha/Result.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Odds = require(ReplicatedStorage.Framework.Capability.Gacha.Odds)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)

local Roller = require(script.Roller)
local StateSync = require(script.StateSync)

local Gacha = { Id = "Gacha" }
local DEFINITION = { Folder = "Gacha", Events = { "State", "Result" }, Functions = { "Roll" } }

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

    local stateSync = StateSync.new({
        persistence = persistence,
        economy = economy,
        spec = spec,
        percentages = percentages,
        stateEvent = stateEvent,
    })

    local roller = Roller.new({
        persistence = persistence,
        economy = economy,
        spec = spec,
        stateSync = stateSync,
        resultEvent = resultEvent,
        rolledSignal = rolledSignal,
    })

    local watched: { [Player]: { any } } = {}

    persistence.loaded:connect(function(player: Player)
        stateSync.push(player)
        watched[player] = {
            economy.changed:connect(function(changedPlayer: Player)
                if changedPlayer == player then
                    stateSync.push(player)
                end
            end),
        }
    end)

    Players.PlayerRemoving:Connect(function(player: Player)
        stateSync.clear(player)
        local connections = watched[player]
        if connections then
            for _, connection in ipairs(connections) do
                connection:Disconnect()
            end
            watched[player] = nil
        end
    end)

    rollFunction.OnServerInvoke = function(player: Player): (boolean, any)
        return roller.roll(player)
    end

    return {
        spec = spec,
        rolled = rolledSignal,
        roll = roller.roll,
        push = stateSync.push,
        setInventory = roller.setInventory,
    }
end

function Gacha.Start(ctx: any, api: any)
    local inventory = ctx.get("Inventory")
    if inventory then
        api.setInventory(inventory)
    end
end

return Gacha
