--!strict
-- Builds the world for each mode and returns the published API.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Chunks = require(ReplicatedStorage.Framework.Capability.Worldgen.Chunks)
local Layout = require(ReplicatedStorage.Framework.Capability.Worldgen.Layout)
local Events = require(script.Parent.Events)
local HELPERS = require(script.Parent.Helpers)
local Platform = require(script.Parent.Platform)

local buildBounded = require(script.Parent.Bounded)

type LiveChunk = {
    folder: Folder,
    cx: number,
    cz: number,
    platforms: { Layout.Platform },
}

local Modes = {}

function Modes.bounded(spec: any, seed: number): any
    local area, folder = buildBounded(spec, seed)
    -- A bounded world is one plan, published like a chunk, so a listener needs no
    -- special case for the mode. The spawn disc is ground the player stands on, so it
    -- grows pickups like any other platform: a world whose only orbs sit on unreachable
    -- islands is a world with no game in it.
    local ground: { Layout.Platform } = {
        {
            X = 0,
            Y = area.Spawn.Y - area.Central.Height / 2,
            Z = 0,
            Radius = area.Central.Radius,
            Height = area.Central.Height,
            Trees = 0,
        },
    }
    for _, island in ipairs(area.Islands) do
        table.insert(ground, island)
    end
    Events.publish(0, 0, ground)
    return {
        mode = "Bounded",
        chunks = {},
        world = folder,
        running = true,
        built = Events.built,
        removed = Events.removed,
        key = Chunks.key,
        platforms = function(): { Layout.Platform }
            return ground
        end,
        -- Everything already built, so a listener that arrives late can catch up.
        live = function(): { { cx: number, cz: number, platforms: { Layout.Platform } } }
            return { { cx = 0, cz = 0, platforms = ground } }
        end,
    }
end

function Modes.infinite(spec: any, seed: number): any
    -- Resolve (and validate) the spec here, so an impossible world is reported at
    -- boot instead of killing the streaming loop later.
    Layout.settings(spec)

    -- Build the spawn chunk before any player exists, so a joining character always
    -- lands on a platform and the SpawnLocation is already in the place.
    local chunks: { [string]: LiveChunk } = {}
    local origin = Layout.chunk(spec, seed, 0, 0, HELPERS)
    chunks[origin.Key] = { folder = Platform.buildChunk(origin), cx = 0, cz = 0, platforms = origin.Platforms }
    Events.publish(0, 0, origin.Platforms)

    return {
        mode = "Infinite",
        spec = spec,
        seed = seed,
        chunks = chunks,
        running = true,
        built = Events.built,
        removed = Events.removed,
        -- The key format belongs here, so a listener never rebuilds it by hand.
        key = Chunks.key,
        platforms = function(cx: number, cz: number): { Layout.Platform }
            return Layout.chunk(spec, seed, cx, cz, HELPERS).Platforms
        end,
        -- Everything already built, so a listener that arrives late can catch up.
        live = function(): { { cx: number, cz: number, platforms: { Layout.Platform } } }
            local live: { { cx: number, cz: number, platforms: { Layout.Platform } } } = {}
            for _, record in pairs(chunks) do
                live[#live + 1] = { cx = record.cx, cz = record.cz, platforms = record.platforms }
            end
            return live
        end,
    }
end

return Modes
