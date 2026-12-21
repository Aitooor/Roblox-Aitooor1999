--!strict
-- Handles Robux store purchases, GamePasses, Server Meteor Shower, and Studio dev-test fulfillment.

local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local MonetizationIds = require(ReplicatedStorage.Games.GrowBrainrotEgg.MonetizationIds)

local StoreService = {}

function StoreService.start(
    remotes: { [string]: RemoteEvent },
    spawnBossFn: () -> (),
    announceFn: ((string, string, string) -> ())?,
    triggerShowerFn: ((Player?) -> ())?
)
    local fulfill = require(script.Parent.Fulfillment)(remotes, spawnBossFn, announceFn, triggerShowerFn)
    local payments = require(script.Parent.Payments)
    payments.start(fulfill)
    remotes.BuyRobuxItem.OnServerEvent:Connect(function(player: Player, itemKey: any)
        if type(itemKey) ~= "string" then
            return
        end
        local prod = MonetizationIds.byKey(itemKey)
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
        if RunService:IsStudio() then
            fulfill(player, itemKey)
        else
            remotes.ToastMsg:FireClient(player, "Product ID not set yet")
        end
    end)
end

return StoreService
