--!strict
-- SkillTree: pure data model for a branching talent tree.

local Defaults = require("./TreeDefaults")
local Eval = require("./TreeEval")
local Types = require("./TreeTypes")

export type Node = Types.Node
export type Row = Types.Row

local Tree = {}

local function numberMap(value: any): { [string]: number }
    local out: { [string]: number } = {}
    if type(value) == "table" then
        for key, amount in pairs(value) do
            if type(key) == "string" and type(amount) == "number" then
                out[key] = amount
            end
        end
    end
    return out
end

function Tree.normalise(config: any): Types.Tree
    local source: any = Defaults
    if type(config) == "table" and type(config.Nodes) == "table" and #config.Nodes > 0 then
        source = config.Nodes
    end
    local out: Types.Tree = {}
    for _, raw in ipairs(source) do
        if type(raw) == "table" and type(raw.Id) == "string" and raw.Id ~= "" then
            table.insert(out, {
                Id = raw.Id,
                Title = if type(raw.Title) == "string" then raw.Title else raw.Id,
                Branch = if type(raw.Branch) == "string" then raw.Branch else "General",
                MaxRank = math.max(1, math.floor(tonumber(raw.MaxRank) or 1)),
                BaseCost = math.max(0, tonumber(raw.BaseCost) or 0),
                CostScale = math.max(1, tonumber(raw.CostScale) or 1),
                Requires = numberMap(raw.Requires),
                Bonuses = numberMap(raw.Bonuses),
            })
        end
    end
    return out
end

Tree.find = Eval.find
Tree.costForNextRank = Eval.costForNextRank
Tree.canUpgrade = Eval.canUpgrade
Tree.bonuses = Eval.bonuses
Tree.totalSpent = Eval.totalSpent

function Tree.snapshot(tree: Types.Tree, ranks: Types.Ranks, coins: number): { Row }
    local rows: { Row } = {}
    for _, node in ipairs(tree) do
        local rank = ranks[node.Id] or 0
        local ok, reason = Eval.canUpgrade(tree, ranks, node.Id, coins)
        local status = if ok then "READY" else reason or "COINS"
        table.insert(rows, {
            Id = node.Id,
            Title = node.Title,
            Branch = node.Branch,
            Rank = rank,
            MaxRank = node.MaxRank,
            NextCost = if rank >= node.MaxRank then nil else Eval.costForNextRank(node, rank),
            Status = status,
        })
    end
    return rows
end

return Tree
