--!strict
-- Dialogue (server): manages per-player dialogue state and advances choices via remotes.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tree = require(ReplicatedStorage.Framework.Capability.Dialogue.Tree)

local Dialogue = { Id = "Dialogue" }
local DEFINITION = { Folder = "Dialogue", Events = { "Show" }, Functions = { "Choose" } }

function Dialogue.Init(ctx: any): any
    local tree = Tree.defaultTree()
    local remotes = ctx.Remotes.server(DEFINITION)
    local showEvent = remotes.Show :: RemoteEvent
    local chooseFunc = remotes.Choose :: RemoteFunction
    local active: { [Player]: string } = {}

    local function pushNode(player: Player, nodeId: string?): boolean
        if nodeId == nil then
            active[player] = nil
            showEvent:FireClient(player, { Node = nil, Ended = true })
            return true
        end
        local node = Tree.nodeOf(tree, nodeId)
        if not node then
            return false
        end
        active[player] = node.Id
        showEvent:FireClient(player, { Node = node })
        return true
    end

    chooseFunc.OnServerInvoke = function(player: Player, optionIndex: any)
        if type(optionIndex) ~= "number" or optionIndex ~= math.floor(optionIndex) then
            return false, "invalid choice"
        end
        local nextNode, err = Tree.advance(tree, active[player] or tree.StartId, optionIndex)
        if err then
            return false, err
        end
        if nextNode then
            pushNode(player, nextNode.Id)
            return true, nextNode.Id
        end
        pushNode(player, nil)
        return true, nil
    end

    local connections: { RBXScriptConnection } = {
        Players.PlayerAdded:Connect(function(player: Player)
            pushNode(player, tree.StartId)
        end),
        Players.PlayerRemoving:Connect(function(player: Player)
            active[player] = nil
        end),
    }
    for _, player in ipairs(Players:GetPlayers()) do
        pushNode(player, tree.StartId)
    end
    return {
        connections = connections,
        start = function(player: Player, nodeId: string?): boolean
            return pushNode(player, if type(nodeId) == "string" and nodeId ~= "" then nodeId else tree.StartId)
        end,
    }
end

function Dialogue.Destroy(_ctx: any, api: any)
    if type(api) ~= "table" or type(api.connections) ~= "table" then
        return
    end
    for _, conn in ipairs(api.connections) do
        conn:Disconnect()
    end
    api.connections = {}
end

return Dialogue
