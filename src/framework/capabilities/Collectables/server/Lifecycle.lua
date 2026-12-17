--!strict
-- Runtime api of a Collectables instance: assembly, start, round reset and teardown.

local Animator = require(script.Parent.Animator)
local Spawner = require(script.Parent.Spawner)

local Lifecycle = {}

export type Fields = {
    wireWorld: (() -> ())?,
    collected: any,
    items: { any },
    byChunk: { [string]: any },
    connections: { any },
    isRunning: () -> boolean,
    animationSeconds: number,
    animationRadius: number,
    count: () -> number,
    respawn: () -> (),
    stop: () -> (),
}

function Lifecycle.create(fields: Fields): any
    local api: any = fields
    -- A round-based game needs the arena to start over: the same pickups come back.
    api.reset = function()
        Lifecycle.reset(api)
    end
    return api
end

function Lifecycle.reset(api: any)
    -- A teardown must not be undone by a round ending.
    if not api.isRunning() then
        return
    end
    Spawner.clear(api.items, api.byChunk)
    api.respawn()
end

function Lifecycle.start(_ctx: any, api: any)
    -- World mode wires before the first sweep. A game in Disc mode has no `wireWorld`.
    if api.wireWorld then
        api.wireWorld()
    end
    Animator.start(api)
end

function Lifecycle.destroy(_ctx: any, api: any)
    api.stop()
    -- Disconnect first: a world signal arriving after the teardown would re-populate the
    -- pickups this is about to remove.
    for _, connection in ipairs(api.connections) do
        connection:Disconnect()
    end
    table.clear(api.connections)
    for _, record in ipairs(api.items) do
        record.part:Destroy()
    end
    table.clear(api.items)
    table.clear(api.byChunk)
end

return Lifecycle
