--!strict
-- Run headless: luau tests/capabilities/DialogueTree.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Tree = require("../../src/framework/capabilities/Dialogue/shared/Tree")

local tree = Tree.defaultTree()
Assert.equal(tree.StartId, "intro", "defaultTree starts at intro")

local startNode = Tree.nodeOf(tree, tree.StartId)
Assert.isTrue(startNode ~= nil, "nodeOf finds start node")
if startNode then
    Assert.equal(startNode.Speaker, "Guide", "start node has Guide speaker")
    Assert.isTrue(#startNode.Choices >= 2, "start node has branching choices")
end

Assert.equal(Tree.nodeOf(tree, "nonexistent"), nil, "nodeOf returns nil for missing node")

local loreNode, loreErr = Tree.advance(tree, "intro", 1)
Assert.equal(loreErr, nil, "valid advance returns no error")
Assert.isTrue(loreNode ~= nil, "option 1 advances to lore")
if loreNode then
    Assert.equal(loreNode.Id, "lore", "lore node Id matches")
end

local backNode, backErr = Tree.advance(tree, "lore", 2)
Assert.equal(backErr, nil, "back option returns no error")
Assert.isTrue(backNode ~= nil, "back option returns to intro")
if backNode then
    Assert.equal(backNode.Id, "intro", "back option lands on intro")
end

local endedNode, endErr = Tree.advance(tree, "intro", 3)
Assert.equal(endedNode, nil, "terminal choice returns nil node")
Assert.equal(endErr, nil, "terminal choice returns no error")

local badNode, badNodeErr = Tree.advance(tree, "missing", 1)
Assert.equal(badNode, nil, "unknown node returns nil")
Assert.isTrue(badNodeErr ~= nil, "unknown node returns error")

local badChoice, badChoiceErr = Tree.advance(tree, "intro", 99)
Assert.equal(badChoice, nil, "out of range choice returns nil")
Assert.isTrue(badChoiceErr ~= nil, "out of range choice returns error")

print("Dialogue/Tree tests passed")
