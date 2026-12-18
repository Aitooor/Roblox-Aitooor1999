--!strict
-- RobuxStore (client): renders the ROBUX tab in Ui and shows purchase toasts via Feedback.

local StoreRows = require(script.StoreRows)

local RobuxStore = { Id = "RobuxStore" }
local DEFINITION = { Folder = "RobuxStore", Events = { "State", "Purchased" }, Functions = { "Buy" } }

function RobuxStore.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local purchasedEvent = remotes.Purchased :: RemoteEvent
    local buyFunction = remotes.Buy :: RemoteFunction

    local state: any = nil
    local feedback: any = nil

    local function notify(text: string)
        if feedback and type(feedback.notify) == "function" then
            feedback.notify(text)
        end
    end

    local function render()
        if not state then
            return
        end
        ui.render("robux_store", "ROBUX", StoreRows.build(state), function(id: string)
            local ok, reason = buyFunction:InvokeServer(id)
            if not ok and type(reason) == "string" and reason ~= "" then
                notify(reason)
            end
        end)
    end

    stateEvent.OnClientEvent:Connect(function(pushed: any)
        state = pushed
        render()
    end)

    purchasedEvent.OnClientEvent:Connect(function(info: any)
        if type(info) ~= "table" then
            return
        end
        local title = if type(info.Title) == "string" then info.Title else "Item"
        local coins = if type(info.Coins) == "number" and info.Coins > 0 then ` (+{info.Coins} coins)` else ""
        notify(`Purchased {title}{coins}`)
    end)

    return {
        render = render,
        setFeedback = function(api: any)
            feedback = api
        end,
    }
end

function RobuxStore.Start(ctx: any, api: any)
    local feedback = ctx.get("Feedback")
    if feedback then
        api.setFeedback(feedback)
    end
end

return RobuxStore
