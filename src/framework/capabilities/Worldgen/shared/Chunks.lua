--!strict
-- Pure chunk coordinates: which chunk a world position belongs to and which
-- chunks are near a position. No Roblox API and no bounds: the world is endless.

local Chunks = {}

export type Coord = {
    X: number,
    Z: number,
}

local function floorDiv(value: number, divisor: number): number
    return math.floor(value / divisor)
end

function Chunks.of(x: number, z: number, chunkSize: number): Coord
    if chunkSize <= 0 then
        error("chunk size must be positive", 2)
    end
    return { X = floorDiv(x, chunkSize), Z = floorDiv(z, chunkSize) }
end

function Chunks.key(cx: number, cz: number): string
    return `{cx}:{cz}`
end

-- The square of chunks around (cx, cz), including it, in a stable order.
function Chunks.around(cx: number, cz: number, viewChunks: number): { Coord }
    if viewChunks < 0 then
        error("view distance must not be negative", 2)
    end
    local coords: { Coord } = {}
    for dx = -viewChunks, viewChunks do
        for dz = -viewChunks, viewChunks do
            table.insert(coords, { X = cx + dx, Z = cz + dz })
        end
    end
    return coords
end

return Chunks
