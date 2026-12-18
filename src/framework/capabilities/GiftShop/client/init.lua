--!strict
-- GiftShop (client): renders the GIFT tab in Ui; Feedback toasts are optional.

local GiftRows = require(script.GiftRows)

local GiftShop = { Id = "GiftShop" }
local DEFINITION = { Folder = "GiftShop", Events = { "State", "Received" }, Functions = { "Send" } }

function GiftShop.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent, receivedEvent = remotes.State :: RemoteEvent, remotes.Received :: RemoteEvent
    local sendFunction = remotes.Send :: RemoteFunction
    local api: any =
        { feedback = nil :: any, state = nil :: any, targetId = nil :: number?, targetName = nil :: string? }

    local function notify(text: string)
        if api.feedback and type(api.feedback.notify) == "function" then
            api.feedback.notify(text)
        end
    end

    local function render()
        if not api.state then
            return
        end
        ui.render("gift_shop", "GIFT", GiftRows.build(api.state, api.targetName), function(id: string)
            if id == GiftRows.TARGET_ID then
                api.targetId, api.targetName = GiftRows.pickTarget(api.state, api.targetId)
                render()
                return
            end
            local ok, reason = sendFunction:InvokeServer(api.targetId, id)
            if not ok and type(reason) == "string" then
                notify(reason)
            end
        end)
    end

    stateEvent.OnClientEvent:Connect(function(pushed: any)
        api.state = pushed
        render()
    end)
    receivedEvent.OnClientEvent:Connect(function(info: any)
        if type(info) == "table" then
            notify(`{info.From} gifted you {info.Title} (+{info.Coins} coins)!`)
        end
    end)
    return api
end

function GiftShop.Start(ctx: any, api: any)
    api.feedback = ctx.get("Feedback")
end

return GiftShop
