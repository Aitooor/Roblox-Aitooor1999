--!strict
-- Party (server): manages live co-op squads, bonus multipliers, and state replication.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Framework.Core.Signal)
local Squad = require(ReplicatedStorage.Framework.Capability.Party.Squad)

local Party = { Id = "Party" }
local DEFINITION = { Folder = "Party", Events = { "State" }, Functions = { "Action" } }

function Party.Init(ctx: any): any
    local config = Squad.normalise(ctx.Config)
    local reg = Squad.createRegistry()
    local changed = Signal.new()
    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local actionFn = remotes.Action :: RemoteFunction
    local connections: { RBXScriptConnection } = {}

    local function push(player: Player)
        if not player:IsDescendantOf(Players) then
            return
        end
        stateEvent:FireClient(player, Squad.snapshotFor(reg, config, player.UserId))
    end

    local function pushAll()
        for _, player in ipairs(Players:GetPlayers()) do
            push(player)
        end
    end

    actionFn.OnServerInvoke = function(player: Player, op: any, arg: any): (boolean, string?)
        local ok = false
        local err: string? = "unknown action"
        if op == "Create" then
            local partyId, reason = Squad.createParty(reg, player.UserId, player.DisplayName)
            ok = partyId ~= nil
            err = reason
        elseif op == "Join" then
            if type(arg) ~= "string" or arg == "" then
                return false, "invalid party id"
            end
            ok, err = Squad.joinParty(reg, arg, player.UserId, player.DisplayName, config.MaxSize)
        elseif op == "Leave" then
            ok, err = Squad.leaveParty(reg, player.UserId)
        end
        if ok then
            changed:fire(player)
            pushAll()
        end
        return ok, err
    end

    table.insert(connections, Players.PlayerAdded:Connect(push))
    table.insert(
        connections,
        Players.PlayerRemoving:Connect(function(player: Player)
            local ok = Squad.leaveParty(reg, player.UserId)
            if ok then
                changed:fire(player)
                pushAll()
            end
        end)
    )
    pushAll()

    return {
        changed = changed,
        getBonus = function(player: Player): number
            return Squad.bonusMultiplier(reg, config, player.UserId)
        end,
        getMembers = function(player: Player): { number }
            return Squad.membersOf(reg, player.UserId)
        end,
        Destroy = function()
            for _, conn in ipairs(connections) do
                conn:Disconnect()
            end
            table.clear(connections)
        end,
    }
end

return Party
