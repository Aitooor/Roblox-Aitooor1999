--!strict
-- Pure undirected graph nearest-node and BFS shortest-path routing helpers.

local Graph = {}

export type Vec3 = {
    X: number,
    Y: number,
    Z: number,
    Magnitude: number,
}

export type Adjacency = { [number]: { number } }

function Graph.distance(a: any, b: any): number
    local dx = a.X - b.X
    local dy = a.Y - b.Y
    local dz = a.Z - b.Z
    return math.sqrt(dx * dx + dy * dy + dz * dz)
end

function Graph.nearest(nodes: { any }, pos: any): number?
    local best: number? = nil
    local bestDist = math.huge
    for index, node in ipairs(nodes) do
        local dist = Graph.distance(pos, node)
        if dist < bestDist then
            best = index
            bestDist = dist
        end
    end
    return best
end

function Graph.route(edges: Adjacency, from: number, targets: { [number]: any }): (number, number)
    local queue: { number } = { from }
    local prev: { [number]: number } = { [from] = 0 }
    local cursor = 1
    while queue[cursor] ~= nil do
        local current = queue[cursor]
        cursor += 1
        if targets[current] then
            local target = current
            local step = current
            while prev[step] ~= from and step ~= from do
                step = prev[step]
            end
            return step, target
        end
        local neighbors = edges[current]
        if neighbors then
            for _, nextId in ipairs(neighbors) do
                if not prev[nextId] then
                    prev[nextId] = current
                    table.insert(queue, nextId)
                end
            end
        end
    end
    return from, from
end

function Graph.buildGrid(
    minX: number,
    maxX: number,
    minZ: number,
    maxZ: number,
    step: number,
    makePoint: (x: number, y: number, z: number) -> any,
    isNodeValid: ((x: number, z: number) -> boolean)?,
    isEdgeClear: ((a: any, b: any) -> boolean)?,
    edgeRadius: number?
): ({ any }, Adjacency)
    local radius = edgeRadius or (step + 0.5)
    local nodes: { any } = {}
    local edges: Adjacency = {}
    for x = minX, maxX, step do
        for z = minZ, maxZ, step do
            if not isNodeValid or isNodeValid(x, z) then
                local id = #nodes + 1
                local point = makePoint(x, 0, z)
                nodes[id] = point
                edges[id] = {}
                for prevId = 1, id - 1 do
                    local other = nodes[prevId]
                    if Graph.distance(other, point) < radius and (not isEdgeClear or isEdgeClear(other, point)) then
                        table.insert(edges[prevId], id)
                        table.insert(edges[id], prevId)
                    end
                end
            end
        end
    end
    return nodes, edges
end

return Graph
