--!strict
-- Combo (client): renders the animated combo HUD and Fever banner.

local RunService = game:GetService("RunService")

local ComboHud = require(script.ComboHud)

local Combo = { Id = "Combo" }
local DEFINITION = { Folder = "Combo", Events = { "State", "Fever" }, Functions = { "GetState" } }

function Combo.Init(ctx: any): any
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local feverEvent = remotes.Fever :: RemoteEvent
    local getStateFn = remotes.GetState :: RemoteFunction

    local handles = ComboHud.build()
    local activeCount = 0
    local expiresAt = 0
    local windowSeconds = 4.5

    local function applySnapshot(payload: any, punch: boolean)
        if type(payload) ~= "table" then
            return
        end
        local count = if type(payload.Count) == "number" then payload.Count else 0
        local mult = if type(payload.Multiplier) == "number" then payload.Multiplier else 1
        local label = if type(payload.TierLabel) == "string" then payload.TierLabel else "x1"
        local fever = payload.Fever == true
        expiresAt = if type(payload.ExpiresAt) == "number" then payload.ExpiresAt else 0
        if type(payload.WindowSeconds) == "number" and payload.WindowSeconds > 0 then
            windowSeconds = payload.WindowSeconds
        end
        local didGrow = count > activeCount
        activeCount = count
        ComboHud.update(handles, count, mult, label, fever, punch and didGrow)
    end

    local stateConn = stateEvent.OnClientEvent:Connect(function(payload: any)
        applySnapshot(payload, true)
    end)

    local feverConn = feverEvent.OnClientEvent:Connect(function(payload: any)
        applySnapshot(payload, false)
    end)

    local renderConn = RunService.RenderStepped:Connect(function()
        if activeCount <= 0 then
            return
        end
        local remaining = expiresAt - os.clock()
        if remaining <= 0 then
            activeCount = 0
            ComboHud.update(handles, 0, 1, "x1", false, false)
            ComboHud.setProgress(handles, 0)
            return
        end
        ComboHud.setProgress(handles, remaining / windowSeconds)
    end)

    task.spawn(function()
        local ok, initial = pcall(function()
            return getStateFn:InvokeServer()
        end)
        if ok and initial then
            applySnapshot(initial, false)
        end
    end)

    return {
        handles = handles,
        connections = { stateConn, feverConn, renderConn },
    }
end

function Combo.Destroy(_ctx: any, api: any)
    for _, conn in ipairs(api.connections) do
        conn:Disconnect()
    end
    if api.handles and api.handles.gui then
        api.handles.gui:Destroy()
    end
end

return Combo
