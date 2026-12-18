--!strict
-- Bounties (client): renders the BOUNTY tab with live top wanted targets.

local BountyRows = require(script.BountyRows)

local Bounties = { Id = "Bounties", Depends = { "Ui" } }
local DEFINITION = { Folder = "Bounties", Events = { "State", "Claimed" }, Functions = { "GetTop" } }

function Bounties.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local claimedEvent = remotes.Claimed :: RemoteEvent
    local feedback: any = nil
    local snapshot: any = nil

    local function render()
        ui.render("bounty", "BOUNTY", BountyRows.build(snapshot), function() end)
    end

    stateEvent.OnClientEvent:Connect(function(pushed: any)
        snapshot = pushed
        render()
    end)
    claimedEvent.OnClientEvent:Connect(function(victimName: string, coins: number)
        if feedback and type(feedback.notify) == "function" then
            feedback.notify(`Bounty claimed: {victimName} (+{coins} coins)`)
        end
    end)
    render()

    return {
        render = render,
        setFeedback = function(api: any)
            feedback = api
        end,
    }
end

function Bounties.Start(ctx: any, api: any)
    local feedback = ctx.get("Feedback")
    if feedback then
        api.setFeedback(feedback)
    end
end

return Bounties
