--!strict
-- Party (client): registers the PARTY tab in Ui to create, join, or leave a squad.

local PartyRows = require(script.PartyRows)

local Party = { Id = "Party" }
local DEFINITION = { Folder = "Party", Events = { "State" }, Functions = { "Action" } }

function Party.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local actionFn = remotes.Action :: RemoteFunction

    local state: any = nil
    local feedback: any = nil

    local function notify(text: string)
        if feedback and type(feedback.notify) == "function" then
            feedback.notify(text)
        end
    end

    local function onAction(id: string)
        local ok = false
        local reason: string? = nil
        local label = "Updated party"
        if id == "create" then
            ok, reason = actionFn:InvokeServer("Create")
            label = "Party created"
        elseif id == "leave" then
            ok, reason = actionFn:InvokeServer("Leave")
            label = "Left party"
        elseif string.sub(id, 1, 5) == "join:" then
            local partyId = string.sub(id, 6)
            ok, reason = actionFn:InvokeServer("Join", partyId)
            label = `Joined {partyId}`
        else
            return
        end
        if ok then
            notify(label)
        elseif reason then
            notify(reason)
        end
    end

    local function render()
        if not state then
            return
        end
        ui.render("party", "PARTY", PartyRows.build(state), onAction)
    end

    stateEvent.OnClientEvent:Connect(function(pushed: any)
        state = pushed
        render()
    end)

    return {
        render = render,
        setFeedback = function(api: any)
            feedback = api
        end,
    }
end

function Party.Start(ctx: any, api: any)
    local feedback = ctx.get("Feedback")
    if feedback then
        api.setFeedback(feedback)
    end
end

return Party
