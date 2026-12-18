--!strict
-- SkillTree (server): upgrade and respec logic over the per-player ranks.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tree = require(ReplicatedStorage.Framework.Capability.SkillTree.Tree)

local TreeActions = {}

function TreeActions.new(deps: any)
    local tree, economy, all = deps.tree, deps.economy, deps.all

    local function ranksOf(player: Player): { [string]: number }
        local ranks = all[player] or {}
        all[player] = ranks
        return ranks
    end

    local function upgrade(player: Player, nodeId: any): (boolean, string?)
        if type(nodeId) ~= "string" then
            return false, "UNKNOWN"
        end
        local ranks = ranksOf(player)
        local ok, reason = Tree.canUpgrade(tree, ranks, nodeId, economy.get(player))
        local node = Tree.find(tree, nodeId)
        if not ok or not node then
            return false, reason
        end
        economy.add(player, -Tree.costForNextRank(node, ranks[nodeId] or 0), "skill_tree")
        ranks[nodeId] = (ranks[nodeId] or 0) + 1
        deps.changed:fire(player, Tree.bonuses(tree, ranks))
        deps.push(player)
        return true, nil
    end

    local function respec(player: Player): (boolean, string?)
        local back = math.floor(Tree.totalSpent(tree, ranksOf(player)) * deps.refund)
        all[player] = {}
        if back > 0 then
            economy.add(player, back, "skill_tree_respec")
        end
        deps.changed:fire(player, {})
        deps.push(player)
        return true, nil
    end

    return { ranksOf = ranksOf, upgrade = upgrade, respec = respec }
end

return TreeActions
