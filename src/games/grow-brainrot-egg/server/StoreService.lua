--!strict
-- Handles Robux store purchases, GamePasses, Server Meteor Shower, and Studio dev-test fulfillment.

local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MonetizationIds = require(ReplicatedStorage.Games.GrowBrainrotEgg.MonetizationIds)
local LocalePack = require(ReplicatedStorage.Games.GrowBrainrotEgg.LocalePack)

local StoreService = {}

function StoreService.start(
    remotes: { [string]: RemoteEvent },
    spawnBossFn: () -> (),
    announceFn: ((string, string, string) -> ())?,
    triggerShowerFn: ((Player?) -> ())?
)
    local fulfill = require(script.Parent.Fulfillment)(spawnBossFn, announceFn, triggerShowerFn)
    local payments = require(script.Parent.Payments)
    payments.start(fulfill, remotes)
    remotes.BuyRobuxItem.OnServerEvent:Connect(function(player: Player, itemKey: any)
        if type(itemKey) ~= "string" then
            return
        end
        if itemKey == "fallback" then
            require(script.Parent.FallbackOffers).prompt(player, remotes)
            return
        end
        local coinAmount = tonumber(itemKey:match("^coins:(%d+)$") or "")
        if coinAmount then
            require(script.Parent.FallbackOffers).selectPack(player, remotes, coinAmount)
            return
        end
        if
            itemKey == "secret_egg_pack"
            or itemKey == "spins_x5"
            or itemKey == "x2_luck"
            or itemKey == "x4_luck"
            or itemKey == "triple_hatch"
        then
            if not require(script.Parent.PurchasePolicy).randomAllowed(player) then
                remotes.ToastMsg:FireClient(player, "This purchase is unavailable.")
                return
            end
        end
        local prod = MonetizationIds.byKey(itemKey, game.GameId)
        local avatar = tonumber(itemKey:match("^avatar_(%d+)$") or "")
        if avatar and require(script.Parent.PlayerState).get(player).ownedAvatars[avatar] then
            return
        end
        if itemKey == "season_pass_premium" or itemKey == "skip_pass_tier" then
            local p = require(script.Parent.PlayerState).get(player)
            local season = require(ReplicatedStorage.Games.GrowBrainrotEgg.Season)
            if
                (itemKey == "season_pass_premium" and p.passPremium)
                or (itemKey == "skip_pass_tier" and p.passXp >= season.tiers * season.step)
            then
                return
            end
        end
        if prod and prod.id > 0 then
            if prod.kind == "pass" then
                MarketplaceService:PromptGamePassPurchase(player, prod.id)
            elseif payments.enabled[itemKey] then
                MarketplaceService:PromptProductPurchase(player, prod.id)
            end
            return
        end
        remotes.ToastMsg:FireClient(
            player,
            LocalePack.t(require(script.Parent.PlayerState).locale(player), "toast_not_configured")
        )
    end)
end

return StoreService
