--!strict
-- Trading (client): renders the TRADE tab in Ui for active 2-player coin trades.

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

    local function rows(): { any }
        if not state or state.Status ~= "open" then
            local summary = if state and state.Note then state.Note else "No active trade"
            return {
                {
                    Id = "trade_status",
                    Label = "Trade Status",
                    Value = summary,
                    Action = "none",
                    Enabled = false,
                },
            }
        end

        local myOffer = state.MyOffer or 0
        local partnerOffer = state.PartnerOffer or 0
        local partnerTag = if state.PartnerConfirmed then "Confirmed" else "Pending"
        return {
            {
                Id = "trade_summary",
                Label = `Trading with {state.PartnerName or "Player"}`,
                Value = `You: {myOffer} · Them: {partnerOffer} ({partnerTag})`,
                Action = "none",
                Enabled = false,
            },
            {
                Id = "offer_add_10",
                Label = "Offer +10 Coins",
                Value = `Current offer: {myOffer}`,
                Action = "claim",
                Enabled = true,
            },
            {
                Id = "offer_add_100",
                Label = "Offer +100 Coins",
                Value = `Current offer: {myOffer}`,
                Action = "claim",
                Enabled = true,
            },
            {
                Id = "confirm",
                Label = if state.MyConfirmed then "Confirmed" else "Confirm Trade",
                Value = if state.MyConfirmed then "Waiting for partner" else "Lock in your offer",
                Action = "claim",
                Enabled = state.MyConfirmed ~= true,
            },
            {
                Id = "cancel",
                Label = "Cancel Trade",
                Value = "Close current trade",
                Action = "claim",
                Enabled = true,
            },
        }
    end

    local function render()
        ui.render("trade", "TRADE", rows(), function(id: string)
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
        end)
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
