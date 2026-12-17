--!strict
-- Worldgen (server): turns a pure plan into anchored Instances. Infinite mode keeps
-- the chunks around the players built (within a per-sweep budget) and unloads the
-- rest; bounded mode builds the area once. It also **publishes** what it generates
-- (platforms, uilt and emoved), so another capability can put things in the
-- world without reaching into this one.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Layout = require(ReplicatedStorage.Framework.Capability.Worldgen.Layout)
local Events = require(script.Events)
local Modes = require(script.Modes)
local PropSpawn = require(script.PropSpawn)
local Streaming = require(script.Streaming)

local Worldgen = { Id = "Worldgen" }

local DEFAULT_SEED = 20260927

local function seedFrom(spec: any): number
    local configured = if type(spec) == "table" then spec.Seed else nil
    if configured == nil then
        return DEFAULT_SEED
    end
    if type(configured) ~= "number" or configured ~= configured then
        error("Worldgen.Seed must be a number", 2)
    end
    return configured
end

function Worldgen.Init(ctx: any): any
    local spec = if type(ctx.Config) == "table" then ctx.Config.Worldgen else nil
    local seed = seedFrom(spec)
    if Layout.mode(spec) == "Bounded" then
        return Modes.bounded(spec, seed)
    end
    return Modes.infinite(spec, seed)
end

function Worldgen.Start(ctx: any, api: any)
    local assetKit = ctx.get("AssetKit")
    local useProp = type(assetKit) == "table"
        and type(assetKit.spawn) == "function"
        and PropSpawn.hasModelKey(ctx.Config, "Prop")

    if api.mode ~= "Infinite" then
        if useProp and api.world and type(api.platforms) == "function" then
            PropSpawn.spawnPropsForPlatforms(assetKit, api.world, api.platforms())
        end
        return
    end

    if useProp then
        for _, live in pairs(api.chunks) do
            PropSpawn.spawnPropsForPlatforms(assetKit, live.folder, live.platforms)
        end
    end

    Streaming.run(ctx, api, assetKit, useProp)
end

function Worldgen.Destroy(_ctx: any, api: any)
    api.running = false
    if api.world then
        api.world:Destroy()
    end
    for key, live in pairs(api.chunks) do
        -- Told before it goes, so a follower takes its own things with it.
        Events.removed:fire(live.cx, live.cz)
        live.folder:Destroy()
        api.chunks[key] = nil
    end
end

return Worldgen
