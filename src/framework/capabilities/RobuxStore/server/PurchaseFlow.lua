--!strict
-- PurchaseFlow: handles MarketplaceService prompts, grants, and state sync.

local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Framework.Capability.RobuxStore.Catalog)
local Ownership = require(script.Parent.Ownership)

local PurchaseFlow = {}

function PurchaseFlow.create(deps: any): any
    local catalog = deps.catalog
    local economy = deps.economy
    local stateEvent = deps.stateEvent :: RemoteEvent
    local purchasedEvent = deps.purchasedEvent :: RemoteEvent
    local purchasedSignal = deps.purchasedSignal
    local own = Ownership.create()

    local function push(player: Player)
        for _, item in ipairs(catalog.Items) do
            if item.Kind == "pass" then
                own.checkPass(player, item)
            end
        end
        stateEvent:FireClient(player, {
            Items = Catalog.snapshot(catalog, own.ownedPasses[player], own.boughtOneTime[player]),
        })
    end

    local function grantItem(player: Player, item: Catalog.StoreItem): number
        local coins = Catalog.totalCoins(item)
        if coins > 0 then
            economy.add(player, coins, "robux_store")
        end
        own.grantPerk(player, item.PerkKey)
        if item.OneTime then
            own.markOneTime(player, item.Id)
        end
        if item.Kind == "pass" then
            own.markPass(player, item.Id)
        end
        purchasedSignal:fire(player, item, coins)
        purchasedEvent:FireClient(player, { Id = item.Id, Title = item.Title, Coins = coins, Kind = item.Kind })
        push(player)
        return coins
    end

    local function buy(player: Player, id: string): (boolean, string?)
        local item = Catalog.find(catalog, id)
        if not item then
            return false, "Unknown item"
        end
        if item.Kind == "pass" then
            own.checkPass(player, item)
        end
        if not Catalog.canPurchase(item, own.ownedPasses[player], own.boughtOneTime[player]) then
            return false, "Already owned"
        end
        if item.ProductId == 0 and item.PassId == 0 then
            return false, "Configure ProductId/PassId in manifest"
        end
        if item.Kind == "pass" then
            if item.PassId <= 0 then
                return false, "Configure ProductId/PassId in manifest"
            end
            MarketplaceService:PromptGamePassPurchase(player, item.PassId)
            return true, nil
        end
        if item.ProductId <= 0 then
            return false, "Configure ProductId/PassId in manifest"
        end
        MarketplaceService:PromptProductPurchase(player, item.ProductId)
        return true, nil
    end

    return {
        push = push,
        buy = buy,
        grantItem = grantItem,
        hasPerk = own.hasPerk,
        ownsPass = function(player: Player, id: string): boolean
            local item = Catalog.find(catalog, id)
            return if item and item.Kind == "pass" then own.checkPass(player, item) else false
        end,
        setMonetization = own.setMonetization,
        clear = own.clear,
    }
end

return PurchaseFlow
