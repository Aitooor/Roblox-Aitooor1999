--!strict
-- ResourceMeter (server): manages per-player resource meters, RefillOrbs, and remote API.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MeterLoop = require(script.MeterLoop)
local RefillOrbs = require(script.RefillOrbs)
local Vitals = require(ReplicatedStorage.Framework.Capability.ResourceMeter.Vitals)

local ResourceMeter = { Id = "ResourceMeter" }
local DEFINITION = { Folder = "ResourceMeter", Events = { "State" }, Functions = { "Refill" } }

function ResourceMeter.Init(ctx: any): any
    local meters = Vitals.resolve(ctx.Config)
    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local refillFunc = remotes.Refill :: RemoteFunction

    local states: { [Player]: Vitals.State } = {}
    local lastPushed: { [Player]: Vitals.State } = {}

    local function pushState(player: Player)
        local state = states[player]
        if state then
            lastPushed[player] = table.clone(state)
            stateEvent:FireClient(player, state)
        end
    end

    local api: any = {
        meters = meters,
        refillFunc = refillFunc,
        states = states,
        lastPushed = lastPushed,
        connections = {} :: { RBXScriptConnection },
        cleanupOrbs = nil :: (() -> ())?,
        running = true,
        pushState = pushState,
    }

    function api.get(player: Player, meterId: string): number
        local state = states[player]
        return if state and type(state[meterId]) == "number" then state[meterId] else 0
    end

    function api.modify(player: Player, meterId: string, delta: number): number
        local state = states[player]
        if not state or type(delta) ~= "number" or delta ~= delta then
            return 0
        end
        local nextState = Vitals.refill(state, meters, meterId, delta)
        states[player] = nextState
        pushState(player)
        return if type(nextState[meterId]) == "number" then nextState[meterId] else 0
    end

    return api
end

function ResourceMeter.Start(_ctx: any, api: any)
    MeterLoop.start(api)

    api.refillFunc.OnServerInvoke = function(player: Player, meterId: any, amount: any): any
        if type(meterId) ~= "string" or type(amount) ~= "number" or amount ~= amount or amount <= 0 then
            return { ok = false, value = 0 }
        end
        return { ok = true, value = api.modify(player, meterId, amount) }
    end

    api.cleanupOrbs = RefillOrbs.spawn(api.meters, function(player: Player, meter: Vitals.MeterSpec)
        if api.states[player] then
            api.modify(player, meter.Id, meter.Max * 0.5)
        end
    end)
end

function ResourceMeter.Destroy(_ctx: any, api: any)
    api.running = false
    if api.refillFunc then
        api.refillFunc.OnServerInvoke = nil
    end
    for _, conn in ipairs(api.connections) do
        conn:Disconnect()
    end
    api.connections = {}
    if api.cleanupOrbs then
        api.cleanupOrbs()
        api.cleanupOrbs = nil
    end
    table.clear(api.states)
    table.clear(api.lastPushed)
end

return ResourceMeter
