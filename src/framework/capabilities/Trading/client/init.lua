--!strict
-- Trading (client): renders the TRADE tab in Ui for active 2-player coin trades.

local TradeRows = require(script.TradeRows)

local Trading = { Id = "Trading" }
local DEFINITION = { Folder = "Trading", Events = { "State" }, Functions = { "Offer", "Confirm", "Cancel" } }

function Trading.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local offerFunction = remotes.Offer :: RemoteFunction
    local confirmFunction = remotes.Confirm :: RemoteFunction
    local cancelFunction = remotes.Cancel :: RemoteFunction

    local state: any = nil
    local feedback: any = nil

    local function notify(message: string?)
        if message and feedback and type(feedback.notify) == "function" then
            feedback.notify(message)
        end
    end

    local function handleAction(id: string)
        if not state or state.Status ~= "open" then
            return
        end
        local ok: boolean = false
        local reason: string? = nil
        if id == "offer_add_10" then
            ok, reason = offerFunction:InvokeServer((state.MyOffer or 0) + 10)
        elseif id == "offer_add_100" then
            ok, reason = offerFunction:InvokeServer((state.MyOffer or 0) + 100)
        elseif id == "confirm" then
            ok, reason = confirmFunction:InvokeServer()
        elseif id == "cancel" then
            ok, reason = cancelFunction:InvokeServer()
        end
        if not ok and reason then
            notify(reason)
        end
    end

    local function render()
        ui.render("trade", "TRADE", TradeRows.build(state), handleAction)
    end

    stateEvent.OnClientEvent:Connect(function(pushed: any)
        state = pushed
        if state and state.Note and state.Status ~= "open" then
            notify(state.Note)
        end
        render()
    end)

    return {
        render = render,
        setFeedback = function(api: any)
            feedback = api
        end,
    }
end

function Trading.Start(ctx: any, api: any)
    local feedback = ctx.get("Feedback")
    if feedback then
        api.setFeedback(feedback)
    end
end

return Trading
