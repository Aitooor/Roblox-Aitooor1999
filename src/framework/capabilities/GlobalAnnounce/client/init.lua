--!strict
-- GlobalAnnounce (client): listens for GlobalAnnounce/Show and renders queued banners.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Banner = require(ReplicatedStorage.Framework.Capability.GlobalAnnounce.Banner)
local BannerView = require(script.BannerView)

local GlobalAnnounce = { Id = "GlobalAnnounce" }
local DEFINITION = { Folder = "GlobalAnnounce", Events = { "Show" }, Functions = { "Ping" } }

function GlobalAnnounce.Init(ctx: any): any
    local config = Banner.normalise(ctx.Config)
    local remotes = ctx.Remotes.client(DEFINITION)
    local show = remotes.Show :: RemoteEvent
    local view = BannerView.new(config.MaxQueue)

    local conn = show.OnClientEvent:Connect(function(payload: any)
        if type(payload) ~= "table" then
            return
        end
        view.push(Banner.build(config, payload.tier, payload.title, payload.message))
    end)

    return {
        destroy = function()
            conn:Disconnect()
            view.destroy()
        end,
    }
end

function GlobalAnnounce.Destroy(_ctx: any, api: any)
    if api and type(api.destroy) == "function" then
        api.destroy()
    end
end

return GlobalAnnounce
