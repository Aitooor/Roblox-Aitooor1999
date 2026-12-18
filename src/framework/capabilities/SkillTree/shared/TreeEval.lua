--!strict
-- Pure evaluation helpers over a normalised tree and a ranks map.

local Types = require("./TreeTypes")

local Eval = {}

function Eval.find(tree: Types.Tree, id: string): Types.Node?
    for _, node in ipairs(tree) do
        if node.Id == id then
            return node
        end
    end
    return nil
end

function Eval.costForNextRank(node: Types.Node, currentRank: number): number
    return math.floor(node.BaseCost * node.CostScale ^ math.max(0, currentRank) + 0.5)
end

function Eval.canUpgrade(tree: Types.Tree, ranks: Types.Ranks, nodeId: string, coins: number): (boolean, string?)
    local node = Eval.find(tree, nodeId)
    if not node then
        return false, "UNKNOWN"
    end
    local rank = ranks[nodeId] or 0
    if rank >= node.MaxRank then
        return false, "MAX"
    end
    for reqId, need in pairs(node.Requires) do
        if (ranks[reqId] or 0) < need then
            return false, "LOCKED"
        end
    end
    if coins < Eval.costForNextRank(node, rank) then
        return false, "COINS"
    end
    return true, nil
end

function Eval.bonuses(tree: Types.Tree, ranks: Types.Ranks): { [string]: number }
    local totals: { [string]: number } = {}
    for _, node in ipairs(tree) do
        local rank = math.min(ranks[node.Id] or 0, node.MaxRank)
        for stat, per in pairs(node.Bonuses) do
            totals[stat] = (totals[stat] or 0) + per * rank
        end
    end
    return totals
end

function Eval.totalSpent(tree: Types.Tree, ranks: Types.Ranks): number
    local sum = 0
    for _, node in ipairs(tree) do
        for r = 0, math.min(ranks[node.Id] or 0, node.MaxRank) - 1 do
            sum += Eval.costForNextRank(node, r)
        end
    end
    return sum
end

return Eval
