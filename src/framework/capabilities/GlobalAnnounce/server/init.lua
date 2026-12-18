--!strict
-- GlobalAnnounce (server): broadcasts tiered banners to every client.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Banner = require(ReplicatedStorage.Framework.Capability.GlobalAnnounce.Banner)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)

local GlobalAnnounce = { Id = "GlobalAnnounce" }
local DEFINITION = { Folder = "GlobalAnnounce", Events = { "Show" }, Functions = { "Ping" } }

local RARITY_TIER =
    { Epic = "epic", Legendary = "legendary", Mythic = "mythic", Secret = "secret" } :: { [string]: string }

function GlobalAnnounce.Init(ctx: any): any
    local config = Banner.normalise(ctx.Config)
    local remotes = ctx.Remotes.server(DEFINITION)
    local show = remotes.Show :: RemoteEvent
    local ping = remotes.Ping :: RemoteFunction
    local announced = Signal.new()

    ping.OnServerInvoke = function(_player: Player): boolean
        return true
    end

    local function broadcast(tier: string, title: string, message: string, actorName: string?)
        local item = Banner.build(config, tier, title, message, actorName)
        show:FireAllClients(item)
        announced:Fire(item)
    end

    local function announceDrop(player: Player, itemName: string, rarity: string, oddsLabel: string?)
        local tier = RARITY_TIER[rarity]
        if not tier then
            return
        end
        local odds = if oddsLabel and oddsLabel ~= "" then " (" .. oddsLabel .. ")" else ""
        broadcast(tier, string.upper(rarity) .. " DROP!", "found " .. tostring(itemName) .. odds, player.DisplayName)
    end

    return { config = config, broadcast = broadcast, announceDrop = announceDrop, announced = announced }
end

return GlobalAnnounce
