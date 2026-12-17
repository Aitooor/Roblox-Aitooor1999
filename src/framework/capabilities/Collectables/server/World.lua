--!strict
-- World-mode wiring: runs from `Start`, once every `Init` is done, whatever order they ran in.

local Orb = require(script.Parent.Orb)
local Types = require(script.Parent.Types)

local World = {}

export type Deps = {
    ctx: any,
    items: { Types.Record },
    byChunk: { [string]: { Types.Record } },
    connections: { any },
    isRunning: () -> boolean,
    spawnFor: (number, number, { any }) -> (),
    setWorldgen: (any) -> (),
}

function World.sweep(worldgen: any, spawnFor: (number, number, { any }) -> ())
    for _, chunk in ipairs(worldgen.live()) do
        spawnFor(chunk.cx, chunk.cz, chunk.platforms)
    end
end

function World.wire(deps: Deps): () -> ()
    return function()
        local worldgen = deps.ctx.get("Worldgen")
        if not worldgen then
            error(`Collectables.Mode = "World" needs the Worldgen capability`, 2)
        end
        deps.setWorldgen(worldgen)

        worldgen.built:connect(function(cx: number, cz: number, platforms: { any })
            if not deps.isRunning() then
                return
            end
            deps.spawnFor(cx, cz, platforms)
        end)

        -- The world may have been built before the wiring ran, so ask what is already there.
        World.sweep(worldgen, deps.spawnFor)

        -- The pickups leave with the chunk that held them.
        table.insert(
            deps.connections,
            worldgen.removed:connect(function(cx: number, cz: number)
                local key = worldgen.key(cx, cz)
                local records = deps.byChunk[key]
                if not records then
                    return
                end
                for _, record in ipairs(records) do
                    Orb.forget(deps.items, record)
                end
                deps.byChunk[key] = nil
            end)
        )
    end
end

return World
