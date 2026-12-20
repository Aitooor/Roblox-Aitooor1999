--!strict
-- Run headless: luau tests/capabilities/PathfindingGraph.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Graph = require("../../src/framework/capabilities/Pathfinding/shared/Graph")

local function vec(x: number, y: number, z: number): any
    return { X = x, Y = y, Z = z }
end

local nodes, edges = Graph.buildGrid(0, 20, 0, 0, 10, vec, nil, nil, 10.5)
Assert.equal(#nodes, 3, "three nodes built on X axis")
Assert.equal(Graph.nearest(nodes, vec(19, 0, 1)), 3, "nearest picks closest node")

local step, target = Graph.route(edges, 1, { [3] = true })
Assert.equal(step, 2, "first hop from node 1 toward node 3 is node 2")
Assert.equal(target, 3, "destination reached is node 3")

local sameStep, sameTarget = Graph.route(edges, 2, { [2] = true })
Assert.equal(sameStep, 2, "already at target stays at node 2")
Assert.equal(sameTarget, 2, "already at target reports node 2")

print("PathfindingGraph OK")
