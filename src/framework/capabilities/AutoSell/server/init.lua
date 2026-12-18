--!strict
-- AutoSell (server): per-player rarity auto-sell filter with lock protection.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Framework.Core.Signal)
local State = require(script.State)

local AutoSell = { Id = "AutoSell" }
local DEFINITION = { Folder = "AutoSell", Events = { "State", "Sold" }, Functions = { "Action" } }

function AutoSell.Init(ctx: any): any
    local cfg = if type(ctx.Config) == "table" and type(ctx.Config.AutoSell) == "table" then ctx.Config.AutoSell else {}
    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local soldEvent = remotes.Sold :: RemoteEvent
    local actionFunction = remotes.Action :: RemoteFunction
    local soldSignal = Signal.new()

    local state = State.new({
        config = cfg,
        stateEvent = stateEvent,
        soldEvent = soldEvent,
        soldSignal = soldSignal,
    })

    actionFunction.OnServerInvoke = function(player: Player, action: any, arg: any): (boolean, string?)
        if action == "ToggleEnabled" then
            return state.toggleEnabled(player), nil
        elseif action == "ToggleKeepLocked" then
            return state.toggleKeepLocked(player), nil
        elseif action == "ToggleRarity" then
            return state.toggleRarity(player, arg), nil
        end
        return false, "Unknown action"
    end

    local removingConn = Players.PlayerRemoving:Connect(function(player: Player)
        state.clear(player)
    end)

    return {
        shouldSell = state.shouldSell,
        tryAutoSell = state.tryAutoSell,
        push = state.push,
        setPersistence = state.setPersistence,
        setEconomy = state.setEconomy,
        sold = soldSignal,
        connections = { removingConn } :: { any },
    }
end

function AutoSell.Start(ctx: any, api: any)
    local economy = ctx.get("Economy")
    if economy then
        api.setEconomy(economy)
    end

    local persistence = ctx.get("Persistence")
    if persistence then
        api.setPersistence(persistence)
        if persistence.loaded then
            table.insert(
                api.connections,
                persistence.loaded:connect(function(player: Player)
                    api.push(player)
                end)
            )
        end
    end

    for _, player in ipairs(Players:GetPlayers()) do
        api.push(player)
    end
end

function AutoSell.Destroy(_ctx: any, api: any)
    for _, conn in ipairs(api.connections) do
        if type(conn.Disconnect) == "function" then
            conn:Disconnect()
        elseif type(conn.disconnect) == "function" then
            conn:disconnect()
        end
    end
    table.clear(api.connections)
end

return AutoSell
