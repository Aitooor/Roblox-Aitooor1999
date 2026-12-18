--!strict
-- Binds pet state to a player's lifetime: load, push on coin changes, cleanup on leave.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Framework.Capability.Pets.Catalog)
local Actions = require(script.Parent.Actions)
local Companion = require(script.Parent.Companion)
local State = require(script.Parent.State)
local Types = require(script.Parent.Types)

local PlayersModule = {}

local function onLoaded(env: Types.Env, player: Player)
    local count = env.persistence.get(player).stats[Actions.EQUIPPED_COUNTER] or 0
    local pet = if count >= 1 and count <= #env.catalog then env.catalog[count] else nil
    if pet and env.persistence.hasReward(player, Catalog.ownedKey(pet)) then
        env.equipped[player] = pet.Id
        Companion.spawn(env, player, pet)
    end
    State.push(env, player)
    env.watched[player] = {
        env.economy.changed:connect(function(changedPlayer: Player)
            if changedPlayer == player then
                State.push(env, player)
            end
        end),
    }
end

local function onLeaving(env: Types.Env, player: Player)
    Companion.destroy(env, player)
    env.equipped[player] = nil
    env.sent[player] = nil
    local connections = env.watched[player]
    if connections then
        for _, connection in ipairs(connections) do
            connection:Disconnect()
        end
        env.watched[player] = nil
    end
end

function PlayersModule.bind(env: Types.Env)
    env.persistence.loaded:connect(function(player: Player)
        onLoaded(env, player)
    end)
    Players.PlayerRemoving:Connect(function(player: Player)
        onLeaving(env, player)
    end)
end

return PlayersModule
