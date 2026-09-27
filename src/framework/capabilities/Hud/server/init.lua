--!strict
-- Hud (server): pushes the stats the game configured, on join and whenever one
-- changes. It only reads; the values belong to Economy and Progress. Every
-- subscription it opens for a player is closed when that player leaves.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Stats = require(ReplicatedStorage.Framework.Capabilities.Hud.Stats)

local Hud = { Id = "Hud" }
local DEFINITION = { Folder = "Hud", Events = { "Stats" }, Functions = {} }

function Hud.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local economy = ctx.get("Economy")
    local progress = ctx.get("Progress")
    local stats = Stats.normalise(ctx.Config)
    local remotes = ctx.Remotes.server(DEFINITION)
    local event = remotes.Stats :: RemoteEvent
    local last: { [Player]: { [string]: number } } = {}
    local watched: { [Player]: { any } } = {}

    local function current(player: Player): { [string]: number }
        return Stats.values(stats, economy.get(player), persistence.get(player).stats)
    end

    local function push(player: Player)
        local values = current(player)
        if not Stats.changed(last[player] or {}, values) then
            return
        end
        last[player] = values
        event:FireClient(player, values)
    end

    -- Nothing is pushed until the profile is loaded, so the HUD never flashes a
    -- zero that is about to change.
    persistence.loaded:connect(function(player: Player)
        push(player)

        local connections: { any } = {}
        local function forward(changed: Player)
            if changed == player then
                push(player)
            end
        end
        table.insert(connections, economy.changed:connect(forward))
        table.insert(connections, progress.changed:connect(forward))
        watched[player] = connections
    end)

    Players.PlayerRemoving:Connect(function(player: Player)
        last[player] = nil
        local connections = watched[player]
        if connections then
            for _, connection in ipairs(connections) do
                connection:Disconnect()
            end
            watched[player] = nil
        end
    end)

    return { push = push, stats = stats }
end

function Hud.Start(_ctx: any, api: any)
    -- Covers the players who were already in when the capability started.
    for _, player in ipairs(Players:GetPlayers()) do
        api.push(player)
    end
end

return Hud
