--!strict
-- Achievements (client): renders the ACHIEVEMENTS tab in Ui using Action = "none"
-- and shows an unlock toast via Feedback wired in Start.

local Achievements = { Id = "Achievements" }
local DEFINITION = { Folder = "Achievements", Events = { "State", "Unlocked" }, Functions = {} }

function Achievements.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local unlockedEvent = remotes.Unlocked :: RemoteEvent

    local state: any = nil
    local feedback: any = nil

    local function rows(): { any }
        local list: { any } = {}
        for _, entry in ipairs(state.Achievements or {}) do
            local value: string
            if entry.Unlocked then
                value = "UNLOCKED"
            elseif type(entry.RewardCoins) == "number" and entry.RewardCoins > 0 then
                value = `{entry.Progress}/{entry.Target} · +{entry.RewardCoins} coins`
            else
                value = `{entry.Progress}/{entry.Target}`
            end
            table.insert(list, {
                Id = entry.Id,
                Label = entry.Title,
                Value = value,
                Action = "none",
                Enabled = false,
            })
        end
        return list
    end

    local function render()
        if not state then
            return
        end
        ui.render("achievements", "ACHIEVEMENTS", rows(), function() end)
    end

    stateEvent.OnClientEvent:Connect(function(pushed: any)
        state = pushed
        render()
    end)

    unlockedEvent.OnClientEvent:Connect(function(info: any)
        if feedback and type(feedback.notify) == "function" then
            local title = if type(info) == "table" and type(info.Title) == "string" then info.Title else "Achievement"
            local coins = if type(info) == "table"
                    and type(info.RewardCoins) == "number"
                    and info.RewardCoins > 0
                then ` (+{info.RewardCoins} coins)`
                else ""
            feedback.notify(`Achievement Unlocked: {title}{coins}`)
        end
    end)

    return {
        render = render,
        setFeedback = function(api: any)
            feedback = api
        end,
    }
end

function Achievements.Start(ctx: any, api: any)
    local feedback = ctx.get("Feedback")
    if feedback then
        api.setFeedback(feedback)
    end
end

return Achievements
