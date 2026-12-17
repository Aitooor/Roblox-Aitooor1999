--!strict
-- Picks the pickup source for the configured mode and wires it: World or Disc.

local Orb = require(script.Parent.Orb)
local Spawner = require(script.Parent.Spawner)
local Types = require(script.Parent.Types)
local World = require(script.Parent.World)

local Mount = {}

export type Deps = {
    ctx: any,
    settings: any,
    seed: number,
    env: Types.Env,
    byChunk: { [string]: { Types.Record } },
    connections: { any },
    isRunning: () -> boolean,
}

export type Mounted = {
    wire: (() -> ())?,
    respawn: () -> (),
}

local function maker(env: Types.Env): (any) -> Types.Record
    return function(where: any): Types.Record
        return Orb.make(env, where)
    end
end

function Mount.setup(deps: Deps): Mounted
    local make = maker(deps.env)
    local mode = if type(deps.settings.Mode) == "string" then deps.settings.Mode else "World"
    if mode == "World" then
        return Mount.world(deps, make)
    end
    local respawn = function()
        Spawner.disc(deps.settings, deps.seed, make)
    end
    respawn()
    return { wire = nil, respawn = respawn }
end

function Mount.world(deps: Deps, make: (any) -> Types.Record): Mounted
    local worldgen: any = deps.ctx.get("Worldgen")
    local spawnFor = Spawner.chunkSpawner(deps.settings, deps.seed, function()
        return worldgen
    end, deps.byChunk, make)
    return {
        wire = World.wire({
            ctx = deps.ctx,
            items = deps.env.items,
            byChunk = deps.byChunk,
            connections = deps.connections,
            isRunning = deps.isRunning,
            spawnFor = spawnFor,
            setWorldgen = function(found: any)
                worldgen = found
            end,
        }),
        respawn = function()
            World.sweep(worldgen, spawnFor)
        end,
    }
end

return Mount
