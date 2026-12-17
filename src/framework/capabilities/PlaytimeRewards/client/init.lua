--!strict
-- PlaytimeRewards (client): renders the GIFTS tab in Ui with claimable playtime milestone rows.

local PlaytimeRewards = { Id = "PlaytimeRewards" }
local DEFINITION = { Folder = "PlaytimeRewards", Events = { "State" }, Functions = { "Claim" } }

local function formatRemaining(seconds: number): string
    local mins = math.floor(seconds / 60)
    local secs = seconds % 60
    if mins > 0 then
        return `{mins}m {secs}s left`
    end
    return `{secs}s left`
end

function PlaytimeRewards.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local claimFunction = remotes.Claim :: RemoteFunction

    local state: any = nil
    local feedback: any = nil

    local function rows(): { any }
        local list: { any } = {}
        for _, entry in ipairs(state.Gifts or {}) do
            local value: string
            if entry.Claimed then
                value = `Claimed · +{entry.Coins} coins`
            elseif entry.Claimable then
                value = `Ready · +{entry.Coins} coins`
            else
                value = `{formatRemaining(entry.RemainingSeconds or 0)} · +{entry.Coins} coins`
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
        ui.render("gifts", "GIFTS", rows(), function(id: string)
            local ok, reason, coins = claimFunction:InvokeServer(id)
            if feedback and type(feedback.notify) == "function" then
                if ok then
                    feedback.notify(`Claimed gift (+{tostring(coins or 0)} coins)`)
                elseif reason then
                    feedback.notify(reason)
                end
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

function PlaytimeRewards.Start(ctx: any, api: any)
    local feedback = ctx.get("Feedback")
    if feedback then
        api.setFeedback(feedback)
    end
end

return PlaytimeRewards
