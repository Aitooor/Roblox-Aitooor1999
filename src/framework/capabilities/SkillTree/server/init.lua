--!strict
-- SkillTree (server): per-player node ranks; Upgrade charges Economy, Respec refunds a share.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tree = require(ReplicatedStorage.Framework.Capability.SkillTree.Tree)
local TreeActions = require(script.TreeActions)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)

local SkillTree = { Id = "SkillTree" }
local DEFINITION = { Folder = "SkillTree", Events = { "State" }, Functions = { "Action" } }

function SkillTree.Init(ctx: any): any
    local economy = ctx.get("Economy")
    local tree = Tree.normalise(ctx.Config)
    local refund = if type(ctx.Config) == "table" and type(ctx.Config.RespecRefund) == "number"
        then math.clamp(ctx.Config.RespecRefund, 0, 1)
        else 0.5
    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local actionFn = remotes.Action :: RemoteFunction
    local changed = Signal.new()
    local all: { [Player]: { [string]: number } } = {}
    local actions: any
    local function push(player: Player)
        stateEvent:FireClient(player, Tree.snapshot(tree, actions.ranksOf(player), economy.get(player)))
    end
    actions = TreeActions.new({
        tree = tree,
        economy = economy,
        all = all,
        changed = changed,
        push = push,
        refund = refund,
    })
    actionFn.OnServerInvoke = function(player: Player, action: any, nodeId: any): (boolean, string?)
        if action == "Respec" then
            return actions.respec(player)
        end
        return actions.upgrade(player, nodeId)
    end

    local leaving = Players.PlayerRemoving:Connect(function(player: Player)
        all[player] = nil
    end)

    return {
        changed = changed,
        tree = tree,
        push = push,
        economy = economy,
        connections = { leaving } :: { any },
        getBonuses = function(player: Player): { [string]: number }
            return Tree.bonuses(tree, actions.ranksOf(player))
        end,
    }
end

function SkillTree.Start(_ctx: any, api: any)
    table.insert(
        api.connections,
        api.economy.changed:connect(function(player: Player)
            api.push(player)
        end)
    )
    for _, player in ipairs(Players:GetPlayers()) do
        api.push(player)
    end
end

function SkillTree.Destroy(_ctx: any, api: any)
    for _, conn in ipairs(api.connections) do
        if type(conn.Disconnect) == "function" then
            conn:Disconnect()
        elseif type(conn.disconnect) == "function" then
            conn:disconnect()
        end
    end
    table.clear(api.connections)
end

return SkillTree
