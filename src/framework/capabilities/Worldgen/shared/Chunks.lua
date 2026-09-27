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

-- The square of chunks around (cx, cz), in a stable order: the centre first, so
-- the spawn chunk is always built before the rest.
function Chunks.around(cx: number, cz: number, viewChunks: number): { Coord }
    if viewChunks < 0 then
        error("view distance must not be negative", 2)
    end
    local coords: { Coord } = { { X = cx, Z = cz } }
    for dx = -viewChunks, viewChunks do
        for dz = -viewChunks, viewChunks do
            if dx ~= 0 or dz ~= 0 then
                table.insert(coords, { X = cx + dx, Z = cz + dz })
            end
        end
    end
    return coords
end

-- Which keys a sweep should unload. With **nobody in the server** the answer is none: the spawn
-- chunk is built before anyone exists, on purpose, so that a joining character has ground under it.
-- "Nobody is near it" is not the same as "nobody needs it" while the server is empty — and unloading
-- it is exactly how a character ends up falling into the void.
function Chunks.toUnload(keys: { string }, wanted: { [string]: boolean }, hasPlayers: boolean): { string }
    local doomed: { string } = {}
    if not hasPlayers then
        return doomed
    end
    for _, key in ipairs(keys) do
        if not wanted[key] then
            table.insert(doomed, key)
        end
    end
    return doomed
end

return Chunks
