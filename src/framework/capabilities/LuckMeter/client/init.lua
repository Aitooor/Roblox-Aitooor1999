--!strict
-- LuckMeter (client): renders golden luck pill HUD and surge notifications.

local LuckHud = require(script.LuckHud)

local LuckMeter = { Id = "LuckMeter" }
local DEFINITION = { Folder = "LuckMeter", Events = { "State", "Surge" }, Functions = { "GetState" } }

function LuckMeter.Init(ctx: any): any
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local surgeEvent = remotes.Surge :: RemoteEvent
    local getStateFn = remotes.GetState :: RemoteFunction

    local handles = LuckHud.build()
    local api: any = {
        feedback = nil :: any,
        handles = handles :: LuckHud.HudHandles?,
        getStateFn = getStateFn,
        connections = {} :: { RBXScriptConnection },
    }

    table.insert(
        api.connections,
        stateEvent.OnClientEvent:Connect(function(payload: any)
            if api.handles then
                LuckHud.apply(api.handles, payload)
            end
        end)
    )

    table.insert(
        api.connections,
        surgeEvent.OnClientEvent:Connect(function(info: any)
            if type(info) == "table" and api.feedback and type(api.feedback.notify) == "function" then
                local mult = if type(info.Multiplier) == "number" then info.Multiplier else 2
                local label = if type(info.Label) == "string" and info.Label ~= "" then info.Label else "SUPER LUCK!"
                api.feedback.notify(string.format("%s x%.1f active!", label, mult))
            end
        end)
    )

    return api
end

function LuckMeter.Start(ctx: any, api: any)
    -- Optional capability: read in Start so Init never violates boot-order.
    api.feedback = ctx.get("Feedback")
    task.spawn(function()
        local ok, snap = pcall(function()
            return api.getStateFn:InvokeServer()
        end)
        if ok and api.handles then
            LuckHud.apply(api.handles, snap)
        end
    end)
end

function LuckMeter.Destroy(_ctx: any, api: any)
    for _, conn in ipairs(api.connections) do
        conn:Disconnect()
    end
    api.connections = {}
    if api.handles then
        LuckHud.destroy(api.handles)
        api.handles = nil
    end
    api.feedback = nil
end

return LuckMeter
