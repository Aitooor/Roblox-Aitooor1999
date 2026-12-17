--!strict
-- Collectables (server): spawns the pickups and awards them. Every pickup goes through
-- the pure claim rule, so a faked prompt cannot become free coins.
--
-- Mode "World" (the default) puts the pickups on the world Worldgen generates and takes
-- them away with the chunk that held them. Mode "Disc" fills a fixed ring instead.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Framework.Core.Signal)
local Lifecycle = require(script.Lifecycle)
local Mount = require(script.Mount)
local Settings = require(script.Settings)
local Types = require(script.Types)

local Collectables = { Id = "Collectables" }

function Collectables.Init(ctx: any): any
    local settings = Settings.from(ctx.Config)
    local collected = Signal.new()
    local items: { Types.Record } = {}
    local byChunk: { [string]: { Types.Record } } = {}
    local env: Types.Env = {
        items = items,
        economy = ctx.get("Economy"),
        progress = ctx.get("Progress"),
        collected = collected,
        respawnSeconds = tonumber(settings.RespawnSeconds) or 6,
    }
    -- Set false by Destroy: the world's signals must not re-populate what was torn down.
    local running = true
    local connections: { any } = {}
    local function isRunning(): boolean
        return running
    end
    local mounted = Mount.setup({
        ctx = ctx,
        settings = settings,
        seed = Settings.seed(settings),
        env = env,
        byChunk = byChunk,
        connections = connections,
        isRunning = isRunning,
    })
    local animationSeconds, animationRadius = Settings.animation(settings)

    return Lifecycle.create({
        wireWorld = mounted.wire,
        collected = collected,
        items = items,
        byChunk = byChunk,
        connections = connections,
        isRunning = isRunning,
        animationSeconds = animationSeconds,
        animationRadius = animationRadius,
        count = function(): number
            return #items
        end,
        respawn = mounted.respawn,
        stop = function()
            running = false
        end,
    })
end

function Collectables.Start(ctx: any, api: any)
    Lifecycle.start(ctx, api)
end

function Collectables.Destroy(ctx: any, api: any)
    Lifecycle.destroy(ctx, api)
end

return Collectables
