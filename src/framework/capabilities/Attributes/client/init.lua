--!strict
-- Attributes (client): renders the STATS tab in Ui to spend attribute points.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Points = require(ReplicatedStorage.Framework.Capability.Attributes.Points)

local Attributes = { Id = "Attributes" }
local DEFINITION = { Folder = "Attributes", Events = { "State" }, Functions = { "Raise" } }

function Attributes.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local raiseFn = remotes.Raise :: RemoteFunction

    local state: any = nil
    local feedback: any = nil

    local function rows(): { any }
        local list: { any } = {}
        local points = if state then (state.Points or 0) else 0
        local attr = if state then (state.Attr or {}) else {}
        for index, key in ipairs(Points.STAT_KEYS) do
            local val = attr[index] or 1
            local cost = Points.cost(val)
            local canBuy = points >= cost and val < 99
            table.insert(list, {
                Id = key,
                Label = `{key} ({val})`,
                Value = if val >= 99 then "MAX" else `Cost {cost} · Pts {points}`,
                Action = "buy",
                Enabled = canBuy,
            })
        end
        return list
    end

    local function render()
        if not state then
            return
        end
        ui.render("stats", "STATS", rows(), function(id: string)
            local index = table.find(Points.STAT_KEYS, id)
            if not index then
                return
            end
            local ok, reason = raiseFn:InvokeServer(index, 1)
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
        connection = conn,
        setFeedback = function(api: any)
            feedback = api
        end,
    }
end

function Attributes.Start(ctx: any, api: any)
    local feedback = ctx.get("Feedback")
    if feedback then
        api.setFeedback(feedback)
    end
end

function Attributes.Destroy(_ctx: any, api: any)
    if api.connection then
        api.connection:Disconnect()
    end
end

return Attributes
