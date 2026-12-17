--!strict
-- TowerDefense (server): builds the neon path and tower pads in Workspace/TowerDefenseArena,
-- runs enemy waves along waypoints, fires placed towers at the nearest enemy in range, and
-- awards coins + progress kills.

local Arena = require(script.Arena)
local Loop = require(script.Loop)
local Push = require(script.Push)
local Towers = require(script.Towers)
local Types = require(script.Types)

local TowerDefense = { Id = "TowerDefense" }
local DEFINITION = { Folder = "TowerDefense", Events = { "State" }, Functions = { "Place" } }

function TowerDefense.Init(ctx: any): any
    local remotes = ctx.Remotes.server(DEFINITION)
    local placeFunction = remotes.Place :: RemoteFunction
    local arena, padParts = Arena.build()
    local state: Types.State = {
        economy = ctx.get("Economy"),
        progress = ctx.get("Progress"),
        stateEvent = remotes.State :: RemoteEvent,
        arena = arena,
        padParts = padParts,
        occupied = {},
        enemies = {},
        wave = 0,
        nextWaveAt = 1,
        spawningWave = false,
        running = true,
        connections = {},
    }
    local connections = state.connections

    local function place(player: Player, towerId: string, padIndex: number?): (boolean, string?)
        return Towers.place(state, player, towerId, padIndex)
    end

    placeFunction.OnServerInvoke = function(player: Player, towerId: string, padIndex: number?): (boolean, string?)
        if type(towerId) ~= "string" then
            return false, "invalid tower"
        end
        return place(player, towerId, padIndex)
    end

    Loop.connect(state)
    Push.all(state)

    return {
        arena = arena,
        connections = connections,
        stop = function()
            state.running = false
        end,
        place = place,
    }
end

function TowerDefense.Destroy(_ctx: any, api: any)
    if api.stop then
        api.stop()
    end
    if api.connections then
        for _, conn in ipairs(api.connections) do
            conn:Disconnect()
        end
        table.clear(api.connections)
    end
    if api.arena then
        api.arena:Destroy()
        api.arena = nil
    end
end

return TowerDefense
