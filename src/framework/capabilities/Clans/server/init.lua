--!strict
-- Clans (server): tracks player clan membership, awards Progress score on join, and replicates state.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Roster = require(ReplicatedStorage.Framework.Capability.Clans.Roster)

local Clans = { Id = "Clans" }
local DEFINITION = { Folder = "Clans", Events = { "State" }, Functions = { "Join", "Leave" } }

function Clans.Init(ctx: any): any
    local _persistence = ctx.get("Persistence")
    local progress = ctx.get("Progress")
    local groups = Roster.groupsOf(ctx.Config)
    local members: Roster.Members = {}

    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local joinFunction = remotes.Join :: RemoteFunction
    local leaveFunction = remotes.Leave :: RemoteFunction
    local connections: { RBXScriptConnection } = {}

    local function keyFor(player: Player): string
        return tostring(player.UserId)
    end

    local function push(player: Player, counts: { [string]: number }?)
        if not player:IsDescendantOf(Players) then
            return
        end
        stateEvent:FireClient(player, {
            GroupId = members[keyFor(player)],
            Groups = groups,
            Counts = counts or Roster.groupCounts(members, groups),
        })
    end

    local function pushAll()
        local counts = Roster.groupCounts(members, groups)
        for _, player in ipairs(Players:GetPlayers()) do
            push(player, counts)
        end
    end

    joinFunction.OnServerInvoke = function(player: Player, groupId: any): (boolean, string?)
        if type(groupId) ~= "string" or not Roster.hasGroup(groups, groupId) then
            return false, "unknown clan"
        end
        local key = keyFor(player)
        if members[key] == groupId then
            return false, "already in clan"
        end
        members = Roster.joinGroup(members, key, groupId)
        progress.add(player, "clan_score", 1)
        pushAll()
        return true, nil
    end

    leaveFunction.OnServerInvoke = function(player: Player): (boolean, string?)
        local key = keyFor(player)
        if members[key] == nil then
            return false, "not in a clan"
        end
        members = Roster.leaveGroup(members, key)
        pushAll()
        return true, nil
    end

    table.insert(connections, Players.PlayerAdded:Connect(push))
    table.insert(
        connections,
        Players.PlayerRemoving:Connect(function(player: Player)
            members = Roster.leaveGroup(members, keyFor(player))
            pushAll()
        end)
    )
    pushAll()

    return {
        groupOf = function(player: Player): string?
            return members[keyFor(player)]
        end,
        Destroy = function()
            for _, conn in ipairs(connections) do
                conn:Disconnect()
            end
            table.clear(connections)
        end,
    }
end

return Clans
