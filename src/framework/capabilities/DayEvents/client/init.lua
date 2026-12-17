--!strict
-- DayEvents (client): listens for DayEvents/State and announces new events via Feedback.

local DayEvents = { Id = "DayEvents" }
local DEFINITION = { Folder = "DayEvents", Events = { "State" }, Functions = {} }

function DayEvents.Init(ctx: any): any
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent

    return {
        stateEvent = stateEvent,
        feedback = nil :: any,
        lastEventId = nil :: string?,
        connections = {} :: { RBXScriptConnection },
    }
end

function DayEvents.Start(ctx: any, api: any)
    api.feedback = ctx.get("Feedback")

    local stateEvent: RemoteEvent = api.stateEvent
    table.insert(
        api.connections,
        stateEvent.OnClientEvent:Connect(function(payload: any)
            if type(payload) ~= "table" then
                return
            end
            local eventId = payload.Id or payload.id
            if type(eventId) ~= "string" or eventId == "" or eventId == api.lastEventId then
                return
            end
            api.lastEventId = eventId
            local title = payload.Title or payload.title
            local subtitle = payload.Subtitle or payload.subtitle
            if
                type(title) == "string"
                and title ~= ""
                and api.feedback
                and type(api.feedback.announce) == "function"
            then
                api.feedback.announce(title, if type(subtitle) == "string" then subtitle else nil)
            end
        end)
    )
end

function DayEvents.Destroy(_ctx: any, api: any)
    for _, conn in ipairs(api.connections) do
        conn:Disconnect()
    end
    api.connections = {}
    api.feedback = nil
end

return DayEvents
