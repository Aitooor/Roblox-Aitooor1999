--!strict
-- Quests (client): renders the QUESTS tab in Ui with a CLAIM button for completed quests.

local Quests = { Id = "Quests", Depends = { "Ui" } }
local DEFINITION = { Folder = "Quests", Events = { "State" }, Functions = { "Claim" } }

function Quests.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local claimFunction = remotes.Claim :: RemoteFunction

    local state: any = nil
    local feedback: any = nil

    local function rows(): { any }
        local list: { any } = {}
        for _, quest in ipairs(state.Quests or {}) do
            local value = if quest.Claimed
                then "CLAIMED"
                else `{quest.Progress}/{quest.Target} · +{quest.RewardCoins} coins`
            table.insert(list, {
                Id = quest.Id,
                Label = quest.Title,
                Value = value,
                Action = "claim",
                Enabled = quest.Claimable == true,
            })
        end
        return list
    end

    local function render()
        if not state then
            return
        end
        ui.render("quests", "QUESTS", rows(), function(id: string)
            local ok, reason = claimFunction:InvokeServer(id)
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

function Quests.Start(ctx: any, api: any)
    local feedback = ctx.get("Feedback")
    if feedback then
        api.setFeedback(feedback)
    end
end

return Quests
