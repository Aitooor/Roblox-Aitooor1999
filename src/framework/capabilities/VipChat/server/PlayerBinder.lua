--!strict
-- VipChat/server/PlayerBinder: binds character lifecycle connections and cleans up player billboards.

local Billboard = require(script.Parent.Billboard)

local PlayerBinder = {}

function PlayerBinder.unbind(api: any, player: Player)
    local conns = api.playerConnections[player]
    if conns then
        for _, conn in ipairs(conns) do
            conn:Disconnect()
        end
        api.playerConnections[player] = nil
    end
    Billboard.destroy(api, player)
end

function PlayerBinder.bind(api: any, player: Player)
    PlayerBinder.unbind(api, player)
    local conns: { RBXScriptConnection } = {}
    api.playerConnections[player] = conns

    table.insert(
        conns,
        player.CharacterAdded:Connect(function(character: Model)
            Billboard.attach(api, player, character)
        end)
    )

    if player.Character then
        task.spawn(function()
            Billboard.attach(api, player, player.Character :: Model)
        end)
    end
end

return PlayerBinder
