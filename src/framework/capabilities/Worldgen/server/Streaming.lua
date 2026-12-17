--!strict
-- Infinite mode: keeps the chunks around the players built and unloads the rest.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Chunks = require(ReplicatedStorage.Framework.Capability.Worldgen.Chunks)
local Layout = require(ReplicatedStorage.Framework.Capability.Worldgen.Layout)
local Events = require(script.Parent.Events)
local HELPERS = require(script.Parent.Helpers)
local Platform = require(script.Parent.Platform)
local spawnProps = require(script.Parent.PropSpawn).spawnPropsForPlatforms

local BUILDS_PER_SWEEP = 4
local SWEEP_SECONDS = 1

local Streaming = {}

function Streaming.run(ctx: any, api: any, assetKit: any, useProp: boolean)
    local spec = api.spec
    local chunks = api.chunks
    local resolved = Layout.settings(spec)
    local chunkSize = resolved.ChunkSize
    local viewChunks = resolved.ViewChunks
    local log = ctx.Logger

    task.spawn(function()
        while api.running do
            local wanted: { [string]: boolean } = {}
            local queue: { Chunks.Coord } = {}

            local players = Players:GetPlayers()
            -- While nobody is in the server, nothing is unloaded: the spawn chunk exists for the
            -- player who has not arrived yet, and the sweep would otherwise delete the ground
            -- under their feet before they ever land on it.
            local hasPlayers = #players > 0

            for _, player in ipairs(players) do
                local character = player.Character
                local root = character and character:FindFirstChild("HumanoidRootPart")
                if root and root:IsA("BasePart") then
                    local centre = Chunks.of(root.Position.X, root.Position.Z, chunkSize)
                    for _, coord in ipairs(Chunks.around(centre.X, centre.Z, viewChunks)) do
                        local key = Chunks.key(coord.X, coord.Z)
                        if not wanted[key] then
                            wanted[key] = true
                            table.insert(queue, coord)
                        end
                    end
                end
            end

            -- Build a bounded slice per sweep so a crowded server never stalls.
            local builds = 0
            for _, coord in ipairs(queue) do
                if builds >= BUILDS_PER_SWEEP then
                    break
                end
                local key = Chunks.key(coord.X, coord.Z)
                if not chunks[key] then
                    local plan = Layout.chunk(spec, api.seed, coord.X, coord.Z, HELPERS)
                    local ok, folder = pcall(Platform.buildChunk, plan)
                    if ok then
                        chunks[key] = { folder = folder, cx = coord.X, cz = coord.Z, platforms = plan.Platforms }
                        if useProp then
                            spawnProps(assetKit, folder, plan.Platforms)
                        end
                        -- Published after the build is safely tracked.
                        Events.publish(coord.X, coord.Z, plan.Platforms)
                    elseif log then
                        log:error(`chunk {key} failed to build: {folder}`)
                    end
                    builds += 1
                end
            end

            -- Unload what no player is near any more, telling listeners first so they
            -- can take their own things with it. The rule lives in `Chunks.toUnload`, so the
            -- "nobody is here" case is a tested fact and not a line of carelessness.
            local live_keys: { string } = {}
            for key in pairs(chunks) do
                table.insert(live_keys, key)
            end
            for _, key in ipairs(Chunks.toUnload(live_keys, wanted, hasPlayers)) do
                local live = chunks[key]
                if live then
                    Events.removed:fire(live.cx, live.cz)
                    live.folder:Destroy()
                    chunks[key] = nil
                end
            end

            task.wait(SWEEP_SECONDS)
        end
    end)
end

return Streaming
