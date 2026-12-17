--!strict
-- SeasonPass (client): renders the PASS tab in Ui with claimable tier rows.

local SeasonPass = { Id = "SeasonPass" }
local DEFINITION = { Folder = "SeasonPass", Events = { "State" }, Functions = { "Claim" } }

function SeasonPass.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local claimFunction = remotes.Claim :: RemoteFunction

    local state: any = nil
    local feedback: any = nil

    local function rows(): { any }
        local list: { any } = {}
        for _, entry in ipairs(state.Tiers or {}) do
            local value: string
            if entry.Claimed then
                value = `Claimed · +{entry.RewardCoins} coins`
            elseif entry.Claimable then
                value = `Claim · {entry.CurrentXp}/{entry.Xp} XP · +{entry.RewardCoins} coins`
            else
                value = `Locked · {entry.CurrentXp}/{entry.Xp} XP · +{entry.RewardCoins} coins`
            end
            table.insert(list, {
                Id = entry.Id,
                Label = entry.Title,
                Value = value,
                Action = "claim",
                Enabled = entry.Claimable == true,
            })
        end
        return list
    end

    local function render()
        if not state then
            return
        end
        ui.render("pass", "PASS", rows(), function(id: string)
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

function SeasonPass.Start(ctx: any, api: any)
    local feedback = ctx.get("Feedback")
    if feedback then
        api.setFeedback(feedback)
    end
end

return SeasonPass
