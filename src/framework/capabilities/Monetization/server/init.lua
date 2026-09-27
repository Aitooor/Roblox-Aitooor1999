--!strict
-- Monetization (server): the Robux side. Every receipt is decided by the pure rule
-- and recorded before it is confirmed, so a retry can never pay twice. Nothing is
-- granted for an asset id the game did not declare.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local PolicyService = game:GetService("PolicyService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Framework.Capabilities.Monetization.Catalog)
local Receipts = require(ReplicatedStorage.Framework.Capabilities.Monetization.Receipts)

local Monetization = { Id = "Monetization" }

function Monetization.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local economy = ctx.get("Economy")
    local log = ctx.Logger
    local catalog = Catalog.normalise(ctx.Config)

    local passCache: { [Player]: { [number]: boolean } } = {}

    local function ownsPass(player: Player, passId: string): boolean
        local pass = catalog.Passes[passId]
        if not pass then
            return false
        end
        local cached = passCache[player]
        if cached and cached[pass.AssetId] ~= nil then
            return cached[pass.AssetId]
        end
        local ok, owns = pcall(function()
            return MarketplaceService:UserOwnsGamePassAsync(player.UserId, pass.AssetId)
        end)
        if not ok then
            return false
        end
        passCache[player] = cached or {}
        passCache[player][pass.AssetId] = owns
        return owns
    end

    Players.PlayerRemoving:Connect(function(player: Player)
        passCache[player] = nil
    end)

    -- Roblox retries this until it is answered with Granted or NotProcessedYet.
    MarketplaceService.ProcessReceipt = function(receiptInfo: any): Enum.ProductPurchaseDecision
        local player = Players:GetPlayerByUserId(receiptInfo.PlayerId)
        if not player then
            return Enum.ProductPurchaseDecision.NotProcessedYet
        end

        local product = Catalog.productByAsset(catalog, receiptInfo.ProductId)
        if not product then
            log:error(`a receipt arrived for asset {receiptInfo.ProductId}, which the game does not sell`)
            return Enum.ProductPurchaseDecision.NotProcessedYet
        end

        local decision = Receipts.resolve(product, receiptInfo.PurchaseId, persistence.get(player))
        if not decision.grant then
            -- Already paid: confirm it so Roblox stops retrying.
            return Enum.ProductPurchaseDecision.PurchaseGranted
        end

        -- Record the receipt durably first, then pay. A crash between the two can
        -- only replay an unpaid receipt, never pay one twice.
        persistence.markReward(player, decision.key)
        if not persistence.save(player) then
            return Enum.ProductPurchaseDecision.NotProcessedYet
        end

        if decision.coins > 0 then
            economy.add(player, decision.coins, product.Id)
            if not persistence.save(player) then
                log:error(`granted {product.Id} to {player.Name} but could not save it yet`)
            end
        end

        return Enum.ProductPurchaseDecision.PurchaseGranted
    end

    return {
        catalog = catalog,
        ownsPass = ownsPass,
        promptPass = function(player: Player, passId: string)
            local pass = catalog.Passes[passId]
            if pass then
                MarketplaceService:PromptGamePassPurchase(player, pass.AssetId)
            end
        end,
        promptProduct = function(player: Player, productId: string)
            local product = catalog.Products[productId]
            if product then
                MarketplaceService:PromptProductPurchase(player, product.AssetId)
            end
        end,
        policy = function(player: Player): any
            local ok, info = pcall(function()
                return PolicyService:GetPolicyInfoForPlayerAsync(player)
            end)
            return if ok then info else nil
        end,
    }
end

return Monetization
