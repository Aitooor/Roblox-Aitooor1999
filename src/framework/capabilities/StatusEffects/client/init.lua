--!strict
-- StatusEffects (client): subscribes to active effect snapshots and drives EffectHud.

local RunService = game:GetService("RunService")

local EffectHud = require(script.EffectHud)

local StatusEffects = { Id = "StatusEffects" }
local DEFINITION = { Folder = "StatusEffects", Events = { "State" }, Functions = { "GetState" } }

function StatusEffects.Init(ctx: any): any
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local getStateFn = remotes.GetState :: RemoteFunction
    local handles = EffectHud.build()

    local stateConn = stateEvent.OnClientEvent:Connect(function(payload: any)
        if type(payload) == "table" then
            EffectHud.render(handles, payload, os.clock())
        end
    end)

    local renderConn = RunService.RenderStepped:Connect(function()
        EffectHud.tickBars(handles, os.clock())
    end)

    task.spawn(function()
        local ok, initial = pcall(function()
            return getStateFn:InvokeServer()
        end)
        if ok and type(initial) == "table" then
            EffectHud.render(handles, initial, os.clock())
        end
    end)

    return {
        handles = handles,
        connections = { stateConn, renderConn },
    }
end

function StatusEffects.Destroy(_ctx: any, api: any)
    for _, conn in ipairs(api.connections) do
        conn:Disconnect()
    end
    if api.handles and api.handles.gui then
        api.handles.gui:Destroy()
    end
end

return StatusEffects
