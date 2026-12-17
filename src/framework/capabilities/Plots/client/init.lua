--!strict
-- Plots (client): registers the PLOTS tab in Ui with buyable plot props.

local Plots = { Id = "Plots", Depends = { "Ui" } }
local DEFINITION = { Folder = "Plots", Events = { "State" }, Functions = { "Place" } }

function Plots.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local placeFn = remotes.Place :: RemoteFunction

    local state: any = nil
    local feedback: any = nil

    local function rows(): { any }
        local list: { any } = {}
        local coins = state.Coins or 0
        for _, prop in ipairs(state.Props or {}) do
            table.insert(list, {
                Id = prop.Id,
                Label = prop.Title,
                Value = if prop.Full then "FULL" else `{prop.Cost} coins`,
                Action = "buy",
                Enabled = (not prop.Full) and coins >= prop.Cost,
            })
        end
        return list
    end

    local function render()
        if not state then
            return
        end
        ui.render("plots", "PLOTS", rows(), function(id: string)
            local ok, reason = placeFn:InvokeServer(id)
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
        setFeedback = function(api: any)
            feedback = api
        end,
        cleanup = function()
            conn:Disconnect()
        end,
    }
end

function Plots.Start(ctx: any, api: any)
    local feedback = ctx.get("Feedback")
    if feedback then
        api.setFeedback(feedback)
    end
end

function Plots.Destroy(_ctx: any, api: any)
    if api and type(api.cleanup) == "function" then
        api.cleanup()
    end
end

return Plots
