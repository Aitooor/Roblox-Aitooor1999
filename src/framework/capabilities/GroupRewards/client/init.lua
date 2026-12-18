--!strict
-- GroupRewards (client): registers the GROUP tab in Ui with chest + like-goal rows.

local GroupRows = require(script.GroupRows)

local GroupRewards = { Id = "GroupRewards" }
local DEFINITION = { Folder = "GroupRewards", Events = { "State" }, Functions = { "Claim" } }

function GroupRewards.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local claimFunction = remotes.Claim :: RemoteFunction
    local state: any = nil
    local feedback: any = nil

    local function render()
        if not state then
            return
        end
        ui.render("group", "GROUP", GroupRows.build(state), function(id: string)
            local ok, reason, coins = claimFunction:InvokeServer(id)
            if feedback and type(feedback.notify) == "function" then
                feedback.notify(if ok then `Claimed +{tostring(coins or 0)} coins` else tostring(reason))
            end
        end)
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

function GroupRewards.Start(ctx: any, api: any)
    local feedback = ctx.get("Feedback")
    if feedback then
        api.setFeedback(feedback)
    end
end

return GroupRewards
