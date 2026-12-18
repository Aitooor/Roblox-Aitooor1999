--!strict
-- Enchants (server): per-player rerollable slot enchantments with lock protection.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Roll = require(ReplicatedStorage.Framework.Capability.Enchants.Roll)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)
local State = require(script.State)

local Enchants = { Id = "Enchants" }
local DEFINITION = { Folder = "Enchants", Events = { "State", "Rolled" }, Functions = { "Action" } }

function Enchants.Init(ctx: any): any
    local economy = ctx.get("Economy")
    local config = Roll.normalise(ctx.Config)

    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local rolledEvent = remotes.Rolled :: RemoteEvent
    local actionFunction = remotes.Action :: RemoteFunction
    local rolledSignal = Signal.new()

    local state = State.new({
        config = config,
        economy = economy,
        stateEvent = stateEvent,
        rolledEvent = rolledEvent,
        rolledSignal = rolledSignal,
    })

    actionFunction.OnServerInvoke = function(player: Player, action: any, arg: any): (boolean, string?)
        if action == "Reroll" then
            return state.reroll(player)
        elseif action == "ToggleLock" then
            return state.toggleLock(player, arg)
        end
        return false, "Unknown action"
    end

    local removingConn = Players.PlayerRemoving:Connect(function(player: Player)
        state.clear(player)
    end)

    return {
        config = config,
        economy = economy,
        push = state.push,
        getBonuses = state.getBonuses,
        rolled = rolledSignal,
        connections = { removingConn } :: { any },
    }
end

function Enchants.Start(ctx: any, api: any)
    local economyConn = api.economy.changed:connect(function(player: Player)
        api.push(player)
    end)
    table.insert(api.connections, economyConn)

    local persistence = ctx.get("Persistence")
    if persistence and persistence.loaded then
        local loadedConn = persistence.loaded:connect(function(player: Player)
            api.push(player)
        end)
        table.insert(api.connections, loadedConn)
    end

    for _, player in ipairs(Players:GetPlayers()) do
        api.push(player)
    end
end

function Enchants.Destroy(_ctx: any, api: any)
    for _, conn in ipairs(api.connections) do
        if type(conn.Disconnect) == "function" then
            conn:Disconnect()
        elseif type(conn.disconnect) == "function" then
            conn:disconnect()
        end
    end
    table.clear(api.connections)
end

return Enchants
