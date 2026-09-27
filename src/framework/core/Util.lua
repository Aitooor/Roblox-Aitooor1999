--!strict
-- Pure numeric/string helpers. No Roblox API: safe under the `luau` CLI.

local Util = {}

-- Formats an integer with thousands separators (e.g. 1240 -> "1,240").
function Util.formatNumber(value: number): string
    local text = tostring(math.floor(value))
    local grouped = text:reverse():gsub("(%d%d%d)", "%1,")
    local result = grouped:reverse()
    if result:sub(1, 1) == "," then
        result = result:sub(2)
    end
    return result
end

function Util.clamp(value: number, minimum: number, maximum: number): number
    if value < minimum then
        return minimum
    end
    if value > maximum then
        return maximum
    end
    return value
end

function Util.lerp(a: number, b: number, alpha: number): number
    return a + (b - a) * Util.clamp(alpha, 0, 1)
end

-- A pure Park-Miller generator: deterministic for a seed, values in [0, 1).
-- Used to build a chunk from a seed so the same seed always gives the same world.
function Util.rng(seed: number): () -> number
    local modulus = 2147483647
    local state = math.floor(seed) % modulus
    if state <= 0 then
        state += modulus - 1
    end
    return function(): number
        state = (state * 16807) % modulus
        return (state - 1) / (modulus - 1)
    end
end

-- A pure integer hash: turns a world seed and a pair of coordinates into a
-- per-chunk seed. The multipliers stay small enough to be exact in doubles, so
-- the result is identical on every machine.
function Util.hash(seed: number, a: number, b: number): number
    local modulus = 2147483647
    local value = math.floor(seed) % modulus
    value = (value * 48271 + math.floor(a) * 7919 + math.floor(b) * 104729) % modulus
    value = (value * 48271 + 1) % modulus
    if value <= 0 then
        value += modulus - 1
    end
    return value
end

return Util
