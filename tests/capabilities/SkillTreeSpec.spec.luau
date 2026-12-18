--!strict
-- Run headless: luau tests/capabilities/SkillTreeSpec.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Tree = require("../../src/framework/capabilities/SkillTree/shared/Tree")

local tree = Tree.normalise(nil)
local power = Tree.find(tree, "power") :: any
Assert.equal(Tree.costForNextRank(power, 0), 50, "rank 0 costs base")
Assert.equal(Tree.costForNextRank(power, 2), 113, "cost scales per rank")

local ok, reason = Tree.canUpgrade(tree, {}, "crit", 1000)
Assert.equal(ok, false, "prerequisite gates upgrade")
Assert.equal(reason, "LOCKED", "locked reason")
Assert.isTrue((Tree.canUpgrade(tree, { power = 2 }, "crit", 1000)), "prerequisite met")
Assert.equal(select(2, Tree.canUpgrade(tree, {}, "power", 10)), "COINS", "needs coins")
Assert.equal(select(2, Tree.canUpgrade(tree, { power = 5 }, "power", 9999)), "MAX", "max rank cap")

local ranks = { power = 2, crit = 1, swift = 3 }
local b = Tree.bonuses(tree, ranks)
Assert.equal(b.Damage, 4, "damage aggregates")
Assert.equal(b.Speed, 3, "speed aggregates")
Assert.equal(b.CritChance, 0.05, "crit aggregates")

local spent = Tree.totalSpent(tree, ranks)
Assert.equal(spent, 50 + 75 + 100 + 40 + 56 + 78, "total spent sums every rank")
Assert.equal(math.floor(spent * 0.5), 199, "respec refund math at 50%")

local rows = Tree.snapshot(tree, { power = 5 }, 500)
Assert.equal(rows[1].Status, "MAX", "snapshot reports max")
Assert.equal(rows[1].NextCost, nil, "no cost at max")
Assert.equal(rows[4].Status, "LOCKED", "snapshot reports locked")
Assert.equal(rows[3].Status, "READY", "snapshot reports ready")
Assert.equal(rows[3].NextCost, 40, "snapshot next cost")
