--!strict
-- GiftFlow: pending gifts, Robux prompts, and delivery to the recipient.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Gifts = require(ReplicatedStorage.Framework.Capability.GiftShop.Gifts)

local GiftFlow = {}

function GiftFlow.create(deps: any): any
    local catalog = deps.catalog
    local economy = deps.economy
    local pending: { [number]: { RecipientId: number, GiftId: string } } = {}

    local function push(player: Player)
        local recipients: { [number]: string } = {}
        for _, other in ipairs(Players:GetPlayers()) do
            recipients[other.UserId] = other.Name
        end
        local entry = pending[player.UserId]
        deps.stateEvent:FireClient(
            player,
            Gifts.snapshot(catalog, recipients, player.UserId, if entry then entry.RecipientId else nil)
        )
    end

    local function deliverGift(sender: Player, recipient: Player, giftId: string): (boolean, string?)
        local item = Gifts.find(catalog, giftId)
        local ok, reason = Gifts.canGift(item, sender.UserId, recipient.UserId)
        if not ok or not item then
            return false, reason
        end
        if item.RewardCoins > 0 then
            economy.add(recipient, item.RewardCoins, "gift_received")
        end
        deps.gifted:fire(sender, recipient, item)
        deps.receivedEvent:FireClient(recipient, { From = sender.Name, Title = item.Title, Coins = item.RewardCoins })
        return true, nil
    end

    local function send(sender: Player, recipientId: number, giftId: string): (boolean, string?)
        local recipient = Players:GetPlayerByUserId(recipientId)
        local item = Gifts.find(catalog, giftId)
        if not recipient then
            return false, "Player left the server"
        end
        local ok, reason = Gifts.canGift(item, sender.UserId, recipientId)
        if not ok or not item then
            return false, reason
        end
        if item.ProductId <= 0 then
            return false, "Gift not available yet: configure ProductId in manifest"
        end
        pending[sender.UserId] = { RecipientId = recipientId, GiftId = giftId }
        MarketplaceService:PromptProductPurchase(sender, item.ProductId)
        return true, nil
    end

    local function onFinished(userId: number, productId: number, purchased: boolean)
        local entry = pending[userId]
        pending[userId] = nil
        local item = if entry then Gifts.find(catalog, entry.GiftId) else nil
        if not purchased or not entry or not item or item.ProductId ~= productId then
            return
        end
        local sender, recipient = Players:GetPlayerByUserId(userId), Players:GetPlayerByUserId(entry.RecipientId)
        if sender and recipient then
            deliverGift(sender, recipient, entry.GiftId)
        end
    end

    return {
        push = push,
        send = send,
        deliverGift = deliverGift,
        onFinished = onFinished,
        clear = function(player: Player)
            pending[player.UserId] = nil
        end,
    }
end

return GiftFlow
