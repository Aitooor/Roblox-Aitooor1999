--!strict
-- CollectionBook (client): renders the INDEX tab in Ui with milestone claims.

local IndexRows = require(script.IndexRows)

local CollectionBook = { Id = "CollectionBook", Depends = { "Ui" } }
local DEFINITION = { Folder = "CollectionBook", Events = { "State", "Discovered" }, Functions = { "Claim" } }

function CollectionBook.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local discoveredEvent = remotes.Discovered :: RemoteEvent
    local claimFunction = remotes.Claim :: RemoteFunction

    local state: any = nil
    local feedback: any = nil

    local function notify(text: string)
        if feedback and type(feedback.notify) == "function" then
            feedback.notify(text)
        end
    end

    local function render()
        if not state then
            return
        end
        ui.render("index", "INDEX", IndexRows.build(state), function(id: string)
            local ok, reason = claimFunction:InvokeServer(id)
            if not ok and reason then
                notify(reason)
            end
        end)
    end

    stateEvent.OnClientEvent:Connect(function(pushed: any)
        state = pushed
        render()
    end)
    discoveredEvent.OnClientEvent:Connect(function(entryId: string)
        notify(`New discovery: {entryId}`)
    end)

    return {
        render = render,
        setFeedback = function(api: any)
            feedback = api
        end,
    }
end

function CollectionBook.Start(ctx: any, api: any)
    local feedback = ctx.get("Feedback")
    if feedback then
        api.setFeedback(feedback)
    end
end

return CollectionBook
