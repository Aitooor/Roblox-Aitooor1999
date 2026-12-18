--!strict
-- TradeRows: builds UI row descriptors for the Trading client tab.

local TradeRows = {}

function TradeRows.build(state: any): { any }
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

return TradeRows
