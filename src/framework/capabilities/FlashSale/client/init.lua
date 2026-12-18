--!strict
-- FlashSale (client): renders live flash deal banner and handles one-click buy.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)
local SaleBanner = require(script.SaleBanner)

local FlashSale = { Id = "FlashSale" }
local DEFINITION = { Folder = "FlashSale", Events = { "State", "Purchased" }, Functions = { "Buy" } }

function FlashSale.Init(ctx: any): any
    local theme = Theme.normalise(ctx.Config)
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local purchasedEvent = remotes.Purchased :: RemoteEvent
    local buyFunction = remotes.Buy :: RemoteFunction

    local api: any = {
        feedback = nil :: any,
        handles = nil :: SaleBanner.BannerHandles?,
        connections = {} :: { RBXScriptConnection },
        buying = false,
    }

    local function onBuy()
        if api.buying then
            return
        end
        api.buying = true
        local ok, reason = buyFunction:InvokeServer()
        api.buying = false
        if api.feedback and type(api.feedback.notify) == "function" then
            if ok then
                api.feedback.notify("Flash Sale purchased!")
            elseif type(reason) == "string" and reason ~= "" then
                api.feedback.notify(reason)
            end
        end
    end

    local handles = SaleBanner.build(theme, onBuy)
    api.handles = handles

    table.insert(
        api.connections,
        stateEvent.OnClientEvent:Connect(function(payload: any)
            SaleBanner.apply(handles, payload)
        end)
    )
    table.insert(
        api.connections,
        purchasedEvent.OnClientEvent:Connect(function(info: any)
            if type(info) == "table" and api.feedback and type(api.feedback.notify) == "function" then
                if type(info.PlayerName) == "string" and type(info.Title) == "string" then
                    api.feedback.notify(`{info.PlayerName} snagged {info.Title}!`)
                end
            end
        end)
    )

    return api
end

function FlashSale.Start(ctx: any, api: any)
    -- Optional capability: read in Start so Init never violates boot-order.
    api.feedback = ctx.get("Feedback")
end

function FlashSale.Destroy(_ctx: any, api: any)
    for _, conn in ipairs(api.connections) do
        conn:Disconnect()
    end
    api.connections = {}
    if api.handles then
        api.handles.gui:Destroy()
        api.handles = nil
    end
    api.feedback = nil
end

return FlashSale
