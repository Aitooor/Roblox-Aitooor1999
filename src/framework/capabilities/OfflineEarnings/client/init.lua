--!strict
-- OfflineEarnings (client): shows the Welcome Back modal when the server offers a payout and
-- claims it with one click. Feedback is optional and read in Start.

local WelcomeModal = require(script.WelcomeModal)

local OfflineEarnings = { Id = "OfflineEarnings" }
local DEFINITION = { Folder = "OfflineEarnings", Events = { "Offer" }, Functions = { "Claim" } }

function OfflineEarnings.Init(ctx: any): any
    local remotes = ctx.Remotes.client(DEFINITION)
    return {
        offer = remotes.Offer :: RemoteEvent,
        claim = remotes.Claim :: RemoteFunction,
        feedback = nil :: any,
        close = nil :: (() -> ())?,
        connection = nil :: RBXScriptConnection?,
    }
end

function OfflineEarnings.Start(ctx: any, api: any)
    api.feedback = ctx.get("Feedback")
    api.connection = api.offer.OnClientEvent:Connect(function(offer: any)
        if api.close then
            api.close()
        end
        api.close = WelcomeModal.show(offer, function()
            local ok, coins = api.claim:InvokeServer()
            if ok and api.feedback then
                api.feedback.notify(`+{WelcomeModal.format(coins)} coins`)
            end
        end)
    end)
end

function OfflineEarnings.Destroy(_ctx: any, api: any)
    if api.connection then
        api.connection:Disconnect()
    end
    if api.close then
        api.close()
    end
end

return OfflineEarnings
