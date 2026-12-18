--!strict
-- SkillTree (client): registers the TALENTS tab in Ui with buy rows per node.

local TreeRows = require(script.TreeRows)

local SkillTree = { Id = "SkillTree" }
local DEFINITION = { Folder = "SkillTree", Events = { "State" }, Functions = { "Action" } }

function SkillTree.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local actionFn = remotes.Action :: RemoteFunction
    local state: { any } = {}
    local feedback: any = nil

    local function render()
        ui.render("talents", "TALENTS", TreeRows.build(state), function(id: string)
            local ok, reason = actionFn:InvokeServer("Upgrade", id)
            if not ok and reason and feedback and type(feedback.notify) == "function" then
                feedback.notify(reason)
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

function SkillTree.Start(ctx: any, api: any)
    local feedback = ctx.get("Feedback")
    if feedback then
        api.setFeedback(feedback)
    end
end

return SkillTree
