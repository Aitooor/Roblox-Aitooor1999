--!strict
-- Plots (server): auto-claims plots on join and places 3D props for coins.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Grid = require(ReplicatedStorage.Framework.Capability.Plots.Grid)
local PlotBuilder = require(script.PlotBuilder)

local Plots = { Id = "Plots" }
local DEFINITION = { Folder = "Plots", Events = { "State" }, Functions = { "Place" } }

function Plots.Init(ctx: any): any
    local economy = ctx.get("Economy")
    local props = Grid.defaultProps()
    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent, placeFn = remotes.State :: RemoteEvent, remotes.Place :: RemoteFunction

    local plotsByPlayer: { [Player]: BasePart } = {}
    local placedByPlayer: { [Player]: number } = {}
    local watched: { [Player]: any } = {}
    local nextIndex = 0

    local function push(player: Player)
        local placed = placedByPlayer[player] or 0
        stateEvent:FireClient(player, {
            Props = Grid.snapshot(props, placed, Grid.MAX_PROPS),
            Placed = placed,
            MaxProps = Grid.MAX_PROPS,
            Coins = economy.get(player),
        })
    end

    local function attachPlayer(player: Player)
        if plotsByPlayer[player] then
            return
        end
        nextIndex += 1
        plotsByPlayer[player] = PlotBuilder.claim(player, nextIndex)
        placedByPlayer[player] = 0
        push(player)
        watched[player] = economy.changed:connect(function(p: Player)
            if p == player then
                push(player)
            end
        end)
    end

    for _, player in ipairs(Players:GetPlayers()) do
        attachPlayer(player)
    end
    local addedConn = Players.PlayerAdded:Connect(attachPlayer)
    local removingConn = Players.PlayerRemoving:Connect(function(player: Player)
        PlotBuilder.release(plotsByPlayer[player])
        plotsByPlayer[player] = nil
        placedByPlayer[player] = nil
        if watched[player] then
            watched[player]:Disconnect()
            watched[player] = nil
        end
    end)

    placeFn.OnServerInvoke = function(player: Player, id: any): (boolean, string?)
        local prop = if type(id) == "string" then Grid.getProp(props, id) else nil
        if not prop then
            return false, "unknown prop"
        end
        local pad = plotsByPlayer[player]
        if not pad then
            return false, "no plot claimed"
        end
        local placed = placedByPlayer[player] or 0
        local ok, reason = Grid.canPlace(placed, Grid.MAX_PROPS, economy.get(player), prop)
        if not ok then
            return false, reason
        end
        economy.add(player, -prop.Cost, "plot_prop")
        placed += 1
        placedByPlayer[player] = placed
        PlotBuilder.placeProp(pad, prop, placed)
        push(player)
        return true, nil
    end
    return { addedConn = addedConn, removingConn = removingConn, watched = watched }
end

function Plots.Destroy(_ctx: any, api: any)
    api.addedConn:Disconnect()
    api.removingConn:Disconnect()
    for _, conn in pairs(api.watched) do
        conn:Disconnect()
    end
    PlotBuilder.destroyAll()
end

return Plots
