--!strict
-- Emotes (server): owns unlock state, 8-slot wheel, active emote, and broadcasts Play events.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Framework.Capability.Emotes.Catalog)
local WheelSlots = require(ReplicatedStorage.Framework.Capability.Emotes.WheelSlots)
local Actions = require(script.Actions)

local Emotes = { Id = "Emotes" }
local DEFINITION = {
    Folder = "Emotes",
    Events = { "State", "Play" },
    Functions = { "Action", "Trigger" },
}

function Emotes.Init(ctx: any): any
    local economy = ctx.get("Economy")
    local catalog = Catalog.catalog(ctx.Config)
    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent, playEvent = remotes.State :: RemoteEvent, remotes.Play :: RemoteEvent
    local actionFn, triggerFn = remotes.Action :: RemoteFunction, remotes.Trigger :: RemoteFunction

    local ownedByPlayer: { [Player]: { [string]: boolean } } = {}
    local wheelByPlayer: { [Player]: { [number]: string } } = {}
    local activeByPlayer: { [Player]: string? } = {}
    local cooldownByPlayer: { [Player]: number } = {}
    local watched: { [Player]: any } = {}

    local function push(player: Player)
        local owned = ownedByPlayer[player] or Catalog.defaultOwned(catalog)
        local wheel = wheelByPlayer[player] or WheelSlots.defaultWheel(catalog)
        local activeId = activeByPlayer[player]
        stateEvent:FireClient(player, {
            Emotes = Catalog.snapshot(catalog, owned, wheel, activeId),
            Wheel = wheel,
            ActiveId = activeId,
            Coins = economy.get(player),
        })
    end

    local function attachPlayer(player: Player)
        if ownedByPlayer[player] then
            return
        end
        ownedByPlayer[player], wheelByPlayer[player] = Catalog.defaultOwned(catalog), WheelSlots.defaultWheel(catalog)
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
        ownedByPlayer[player], wheelByPlayer[player], activeByPlayer[player], cooldownByPlayer[player] =
            nil, nil, nil, nil
        local conn = watched[player]
        watched[player] = nil
        if conn then
            conn:Disconnect()
        end
    end)

    local env = {
        economy = economy,
        catalog = catalog,
        ownedByPlayer = ownedByPlayer,
        wheelByPlayer = wheelByPlayer,
        activeByPlayer = activeByPlayer,
        cooldownByPlayer = cooldownByPlayer,
        playEvent = playEvent,
        push = push,
    }
    actionFn.OnServerInvoke = function(player: Player, op: any, arg1: any, arg2: any): (boolean, any)
        return Actions.handle(env, player, op, arg1, arg2)
    end
    triggerFn.OnServerInvoke = function(player: Player, id: any): (boolean, string?)
        return Actions.triggerLegacy(env, player, id)
    end

    return { addedConn = addedConn, removingConn = removingConn, watched = watched }
end

function Emotes.Destroy(_ctx: any, api: any)
    api.addedConn:Disconnect()
    api.removingConn:Disconnect()
    for _, conn in pairs(api.watched) do
        conn:Disconnect()
    end
end

return Emotes
