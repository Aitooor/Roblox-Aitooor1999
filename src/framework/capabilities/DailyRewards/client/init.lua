--!strict
-- DailyRewards (client): the claim screen. It shows the streak the server pushed and whether today
-- can be claimed; it never works out the day itself, because the day belongs to the server's clock.

local DailyRewards = { Id = "DailyRewards", Depends = { "Ui", "Feedback" } }
local DEFINITION = { Folder = "DailyRewards", Events = { "State" }, Functions = { "Claim" } }

function DailyRewards.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local feedback = ctx.get("Feedback")
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local claimFunction = remotes.Claim :: RemoteFunction

    local state: any = nil

    local function rows(): { any }
        local label = if state.Streak > 0 then `Day {state.Streak} streak` else "Daily reward"
        local value = if state.Claimable then `+{state.Coins} coins` else (state.Reason or "claimed today")
        return {
            {
                Id = "daily",
                Label = label,
                Value = `{value} · day {state.Day} of {state.Cycle}`,
                Action = "claim",
                Enabled = state.Claimable,
            },
        }
    end

    local function render()
        if state then
            ui.render("daily", "DAILY", rows(), function()
                local ok, reason = claimFunction:InvokeServer()
                if not ok and reason then
                    feedback.notify(reason)
                end
            end)
        end
    end

    stateEvent.OnClientEvent:Connect(function(pushed: any)
        state = pushed
        render()
    end)

    return { render = render }
end

return DailyRewards
