--!strict
-- Boosts (server): sells and tracks timed stat multipliers per player.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Timers = require(ReplicatedStorage.Framework.Capability.Boosts.Timers)
local applySpeed = require(script.SpeedEffect)

local Boosts = { Id = "Boosts" }
local DEFINITION = { Folder = "Boosts", Events = { "State" }, Functions = { "Activate" } }

function Boosts.Init(ctx: any): any
    local persistence, economy = ctx.get("Persistence"), ctx.get("Economy")
    local catalog = Timers.catalog(ctx.Config)
    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent, activateFn = remotes.State :: RemoteEvent, remotes.Activate :: RemoteFunction
    local activeByPlayer: { [Player]: { [string]: Timers.ActiveBoost } } = {}
    local watched: { [Player]: { any } } = {}

    local function push(player: Player)
        local now = os.clock()
        local active = Timers.prune(activeByPlayer[player] or {}, now)
        activeByPlayer[player] = active
        applySpeed(player, active, now)
        stateEvent:FireClient(player, { Boosts = Timers.snapshot(catalog, active, now), Coins = economy.get(player) })
    end

    persistence.loaded:connect(function(player: Player)
        activeByPlayer[player] = activeByPlayer[player] or {}
        push(player)
        local c1 = economy.changed:connect(function(p: Player)
            if p == player then
                push(player)
            end
        end)
        local c2 = player.CharacterAdded:Connect(function()
            task.defer(applySpeed, player, activeByPlayer[player] or {}, os.clock())
        end)
        watched[player] = { c1, c2 }
    end)

    local removingConn = Players.PlayerRemoving:Connect(function(player: Player)
        activeByPlayer[player] = nil
        for _, conn in ipairs(watched[player] or {}) do
            conn:Disconnect()
        end
        watched[player] = nil
    end)

    activateFn.OnServerInvoke = function(player: Player, id: any): (boolean, string?)
        local boost = if type(id) == "string" then Timers.find(catalog, id) else nil
        if not boost then
            return false, "unknown boost"
        end
        if economy.get(player) < boost.CostCoins then
            return false, "not enough coins"
        end
        economy.add(player, -boost.CostCoins, "boost")
        activeByPlayer[player] = Timers.activate(activeByPlayer[player] or {}, boost, os.clock())
        push(player)
        return true, nil
    end

    local ticker = task.spawn(function()
        while true do
            task.wait(1)
            local now = os.clock()
            for player, active in pairs(activeByPlayer) do
                for _, entry in pairs(active) do
                    if entry.ExpiresAt <= now then
                        push(player)
                        break
                    end
                end
            end
        end
    end)

    return {
        multiplier = function(player: Player, stat: string): number
            return Timers.multiplier(activeByPlayer[player] or {}, stat, os.clock())
        end,
        removingConn = removingConn,
        ticker = ticker,
        watched = watched,
    }
end

function Boosts.Destroy(_ctx: any, api: any)
    task.cancel(api.ticker)
    api.removingConn:Disconnect()
    for _, conns in pairs(api.watched) do
        for _, conn in ipairs(conns) do
            conn:Disconnect()
        end
    end
end

return Boosts
