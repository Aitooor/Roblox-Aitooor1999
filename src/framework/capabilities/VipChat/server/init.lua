--!strict
-- VipChat (server): attaches overhead rank/prestige BillboardGui tags and updates them via Progress.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tags = require(ReplicatedStorage.Framework.Capability.VipChat.Tags)
local Billboard = require(script.Billboard)
local PlayerBinder = require(script.PlayerBinder)

local VipChat = { Id = "VipChat" }

function VipChat.Init(ctx: any): any
    local progress = ctx.get("Progress")
    local config = Tags.resolveConfig(ctx.Config)

    return {
        progress = progress,
        config = config,
        billboards = {} :: { [Player]: BillboardGui },
        connections = {} :: { RBXScriptConnection },
        playerConnections = {} :: { [Player]: { RBXScriptConnection } },
    }
end

function VipChat.Start(_ctx: any, api: any)
    for _, player in ipairs(Players:GetPlayers()) do
        PlayerBinder.bind(api, player)
    end

    table.insert(
        api.connections,
        Players.PlayerAdded:Connect(function(player: Player)
            PlayerBinder.bind(api, player)
        end)
    )

    table.insert(
        api.connections,
        Players.PlayerRemoving:Connect(function(player: Player)
            PlayerBinder.unbind(api, player)
        end)
    )

    if api.progress and api.progress.changed then
        table.insert(
            api.connections,
            api.progress.changed:connect(function(player: Player, counter: string)
                if counter ~= api.config.Counter then
                    return
                end
                Billboard.refresh(api, player)
            end)
        )
    end
end

function VipChat.Destroy(_ctx: any, api: any)
    for _, conn in ipairs(api.connections) do
        conn:Disconnect()
    end
    api.connections = {}

    for player, _ in pairs(api.playerConnections) do
        PlayerBinder.unbind(api, player)
    end
    api.playerConnections = {}
end

return VipChat
