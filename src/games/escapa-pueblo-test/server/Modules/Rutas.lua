local Graph = require(
    game:GetService("ReplicatedStorage")
        :WaitForChild("Framework")
        :WaitForChild("Capability")
        :WaitForChild("Pathfinding")
        :WaitForChild("Graph")
)
local V = Vector3.new
local M = {}

function M.nearest(grid, pos)
    return Graph.nearest(grid, pos)
end

function M.route(edges, from, targets)
    return Graph.route(edges, from, targets)
end

function M.street(clear)
    return Graph.buildGrid(
        -50,
        50,
        -90,
        90,
        10,
        function(x, y, z)
            return V(x, y, z)
        end,
        function(x, z)
            return x * x + z * z >= 150
                and (not clear or (clear(V(x - 1, 0, z), V(x + 1, 0, z)) and clear(V(x, 0, z - 1), V(x, 0, z + 1))))
        end,
        clear,
        10.5
    )
end

return M
