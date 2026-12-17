--!strict
-- Emotes (server): unlocks emotes with coins and broadcasts Play flourishes.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Framework.Capability.Emotes.Catalog)

local Emotes = { Id = "Emotes" }
local DEFINITION = { Folder = "Emotes", Events = { "State", "Play" }, Functions = { "Trigger" } }

function Emotes.Init(ctx: any): any
    local economy = ctx.get("Economy")
    local catalog = Catalog.catalog(ctx.Config)
    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent, playEvent = remotes.State :: RemoteEvent, remotes.Play :: RemoteEvent
    local triggerFn = remotes.Trigger :: RemoteFunction

    local ownedByPlayer: { [Player]: { [string]: boolean } } = {}
    local watched: { [Player]: any } = {}

    local function push(player: Player)
        local owned = ownedByPlayer[player] or {}
        stateEvent:FireClient(player, {
            Emotes = Catalog.snapshot(catalog, owned),
            Coins = economy.get(player),
        })
    end

    local function attachPlayer(player: Player)
        if ownedByPlayer[player] then
            return
        end
        ownedByPlayer[player] = {}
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
        ownedByPlayer[player] = nil
        local conn = watched[player]
        watched[player] = nil
        if conn then
            conn:Disconnect()
        end
    end)

    triggerFn.OnServerInvoke = function(player: Player, id: any): (boolean, string?)
        local emote = if type(id) == "string" then Catalog.getEmote(catalog, id) else nil
        if not emote then
            return false, "unknown emote"
        end
        local owned = ownedByPlayer[player] or {}
        ownedByPlayer[player] = owned
        if not owned[emote.Id] then
            local ok, reason = Catalog.canUnlock(owned, economy.get(player), emote)
            if not ok then
                return false, reason
            end
            economy.add(player, -emote.Cost, "emote")
            owned[emote.Id] = true
            push(player)
        end
        playEvent:FireAllClients(player, emote.Id, emote.Duration)
        return true, nil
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
