--!strict
-- Boosts (client): registers the BOOSTS tab in Ui with buyable timed boosts.

local Boosts = { Id = "Boosts", Depends = { "Ui" } }
local DEFINITION = { Folder = "Boosts", Events = { "State" }, Functions = { "Activate" } }

function Boosts.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local activateFn = remotes.Activate :: RemoteFunction

    local state: any = nil
    local feedback: any = nil

    local function rows(): { any }
        local list: { any } = {}
        local coins = state.Coins or 0
        for _, boost in ipairs(state.Boosts or {}) do
            local rem = boost.Remaining or 0
            local status = if rem > 0 then `{rem}s left · {boost.CostCoins}c` else `{boost.CostCoins} coins`
            table.insert(list, {
                Id = boost.Id,
                Label = boost.Title,
                Value = status,
                Action = "buy",
                Enabled = coins >= boost.CostCoins,
            })
        end
        return list
    end

    local function render()
        if not state then
            return
        end
        ui.render("boosts", "BOOSTS", rows(), function(id: string)
            local ok, reason = activateFn:InvokeServer(id)
            if not ok and reason and feedback and type(feedback.notify) == "function" then
                feedback.notify(reason)
            end
        end)
    end

    local conn = stateEvent.OnClientEvent:Connect(function(pushed: any)
        state = pushed
        render()
    end)

    return {
        render = render,
        setFeedback = function(api: any)
            feedback = api
        end,
        cleanup = function()
            conn:Disconnect()
        end,
    }
end

function Boosts.Start(ctx: any, api: any)
    local feedback = ctx.get("Feedback")
    if feedback then
        api.setFeedback(feedback)
    end
end

function Boosts.Destroy(_ctx: any, api: any)
    if api and type(api.cleanup) == "function" then
        api.cleanup()
    end
end

return Boosts
