--!strict
-- Mastery (client): renders the MASTERY tab in Ui and notifies on level-ups.

local MasteryRows = require(script.MasteryRows)

local Mastery = { Id = "Mastery" }
local DEFINITION = { Folder = "Mastery", Events = { "State", "LeveledUp" }, Functions = { "Action" } }

function Mastery.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local leveledUpEvent = remotes.LeveledUp :: RemoteEvent
    local actionFunction = remotes.Action :: RemoteFunction

    local snapshot: { any } = {}
    local feedback: any = nil

    local function render()
        ui.render("mastery", "MASTERY", MasteryRows.build(snapshot), function()
            actionFunction:InvokeServer("Refresh")
        end)
    end

    local stateConn = stateEvent.OnClientEvent:Connect(function(pushed: any)
        if type(pushed) == "table" then
            snapshot = pushed
            render()
        end
    end)

    local levelConn = leveledUpEvent.OnClientEvent:Connect(function(result: any)
        if feedback and type(feedback.notify) == "function" and type(result) == "table" then
            feedback.notify(string.format("%s Mastery Lv.%d!", tostring(result.TrackId), tonumber(result.Level) or 1))
        end
    end)

    return {
        render = render,
        getSnapshot = function(): { any }
            return snapshot
        end,
        setFeedback = function(api: any)
            feedback = api
        end,
        connections = { stateConn, levelConn } :: { any },
    }
end

function Mastery.Start(ctx: any, api: any)
    local feedback = ctx.get("Feedback")
    if feedback then
        api.setFeedback(feedback)
    end
end

function Mastery.Destroy(_ctx: any, api: any)
    for _, conn in ipairs(api.connections) do
        if type(conn.Disconnect) == "function" then
            conn:Disconnect()
        end
    end
    table.clear(api.connections)
end

return Mastery
