--!strict
-- Server-authoritative player-to-player gifting handler.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GiftCatalog = require(ReplicatedStorage.Games.GrowBrainrotEgg.GiftCatalog)
local LocalePack = require(ReplicatedStorage.Games.GrowBrainrotEgg.LocalePack)
local PlayerState = require(script.Parent.PlayerState)

local GiftService = {}

function GiftService.start(remotes: { [string]: RemoteEvent }, announceFn: ((string, string, string) -> ())?)
    remotes.SendGift.OnServerEvent:Connect(function(sender: Player, targetUserId: any, giftId: any)
        if type(targetUserId) ~= "number" or type(giftId) ~= "string" then
            return
        end
        local target = Players:GetPlayerByUserId(targetUserId)
        if not target or target == sender or target.Parent ~= Players then
            return
        end
        local gift = GiftCatalog.byId(giftId)
        if not gift then
            return
        end
        local senderProfile = PlayerState.get(sender)
        local targetProfile = PlayerState.get(target)
        if sender.Parent ~= Players or target.Parent ~= Players then
            return
        end
        if senderProfile.hasPaidCurrency or targetProfile.hasPaidCurrency then
            local policy = require(script.Parent.PurchasePolicy)
            if
                not policy.tradeAllowed(sender)
                or not policy.tradeAllowed(target)
                or not policy.randomAllowed(target)
            then
                remotes.ToastMsg:FireClient(sender, LocalePack.t(PlayerState.locale(sender), "toast_gift_unavail"))
                return
            end
        end
        local ok, reason = GiftCatalog.canGift(sender.UserId, target.UserId, senderProfile.coins, giftId)
        if not ok then
            if reason == "coins" then
                require(script.Parent.FallbackOffers).send(sender, remotes, gift.id, gift.label, gift.cost)
                remotes.ToastMsg:FireClient(sender, LocalePack.t(PlayerState.locale(sender), "toast_not_enough_coins"))
            end
            return
        end
        senderProfile.coins -= gift.cost
        if senderProfile.hasPaidCurrency then
            targetProfile.hasPaidCurrency = true
        end
        if gift.kind == "egg" and gift.eggId then
            targetProfile.eggs[gift.eggId] = (targetProfile.eggs[gift.eggId] or 0) + gift.amount
        elseif gift.kind == "spins" then
            targetProfile.freeSpins += gift.amount
        end
        PlayerState.sync(sender)
        PlayerState.sync(target)
        remotes.ToastMsg:FireClient(sender, `Sent {gift.label} to {target.DisplayName}!`)
        remotes.ToastMsg:FireClient(target, `{sender.DisplayName} gifted you {gift.label}!`)
        if announceFn and gift.id == "gift_neon_egg" then
            announceFn("legendary", "NEON GIFT!", `{sender.DisplayName} gifted a {gift.label} to {target.DisplayName}!`)
        end
    end)
end

return GiftService
