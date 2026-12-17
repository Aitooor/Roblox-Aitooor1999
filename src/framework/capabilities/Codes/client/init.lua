--!strict
-- Codes (client): renders the CODES tab in Ui with redeemable code entries and
-- resolves Feedback lazily in Start for toast notifications.

local Codes = { Id = "Codes", Depends = { "Ui" } }
local DEFINITION = { Folder = "Codes", Events = { "State" }, Functions = { "Redeem" } }

function Codes.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local redeemFunction = remotes.Redeem :: RemoteFunction

    local state: any = nil
    local feedback: any = nil

    local function rows(): { any }
        local list: { any } = {}
        for _, entry in ipairs(state.Codes or {}) do
            local value = if entry.Redeemed then "REDEEMED" else `{entry.Code} · +{entry.Coins} coins`
            table.insert(list, {
                Id = entry.Code,
                Label = entry.Label,
                Value = value,
                Action = "claim",
                Enabled = entry.Redeemable == true,
            })
        end
        return list
    end

    local function render()
        if not state then
            return
        end
        ui.render("codes", "CODES", rows(), function(id: string)
            local ok, reason, coins = redeemFunction:InvokeServer(id)
            if feedback and type(feedback.notify) == "function" then
                if ok then
                    feedback.notify(`Redeemed {id} (+{tostring(coins or 0)} coins)`)
                elseif reason then
                    feedback.notify(reason)
                end
            end
        end)
    end

    stateEvent.OnClientEvent:Connect(function(pushed: any)
        state = pushed
        render()
    end)

    return {
        render = render,
        setFeedback = function(api: any)
            feedback = api
        end,
    }
end

function Codes.Start(ctx: any, api: any)
    local feedback = ctx.get("Feedback")
    if feedback then
        api.setFeedback(feedback)
    end
end

return Codes
