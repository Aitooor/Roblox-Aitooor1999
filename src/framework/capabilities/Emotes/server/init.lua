--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Framework.Capability.Emotes.Catalog)
local WheelSlots = require(ReplicatedStorage.Framework.Capability.Emotes.WheelSlots)
local Dispatch = require(script.Dispatch)

local Emotes: any = { Id = "Emotes" }
local DEFINITION = { Folder = "Emotes", Events = { "State", "Play" }, Functions = { "Action", "Trigger" } }

function Emotes.Init(ctx: any): any
    local economy = ctx.get("Economy")
    local gameStore = Emotes.gameStore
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
        local slots = table.create(WheelSlots.MAX_SLOTS, "")
        for i, id in pairs(wheel) do
            slots[i] = id
        end
        stateEvent:FireClient(player, {
            Emotes = Catalog.snapshot(catalog, owned, wheel, activeId),
            Wheel = slots,
            ActiveId = activeId,
            Coins = if gameStore then gameStore.balance(player) else economy.get(player),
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
        spend = if gameStore
            then gameStore.spend
            else function(player: Player, cost: number)
                if economy.get(player) < cost then
                    return false
                end
                economy.add(player, -cost, "emote")
                return true
            end,
        catalog = catalog,
        ownedByPlayer = ownedByPlayer,
        wheelByPlayer = wheelByPlayer,
        activeByPlayer = activeByPlayer,
        cooldownByPlayer = cooldownByPlayer,
        playEvent = playEvent,
        push = push,
    }
    actionFn.OnServerInvoke, triggerFn.OnServerInvoke = Dispatch(env, gameStore)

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
