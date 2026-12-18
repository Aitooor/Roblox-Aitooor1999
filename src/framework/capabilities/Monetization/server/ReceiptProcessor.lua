--!strict
-- ReceiptProcessor: resolves and persists developer product receipts idempotently.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Framework.Capability.Monetization.Catalog)
local Receipts = require(ReplicatedStorage.Framework.Capability.Monetization.Receipts)

local ReceiptProcessor = {}

function ReceiptProcessor.bind(catalog: any, persistence: any, economy: any, log: any)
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

        local before = persistence.get(player)
        local decision = Receipts.resolve(product, receiptInfo.PurchaseId, before)
        if not decision.grant then
            -- Already paid: confirm it so Roblox stops retrying.
            return Enum.ProductPurchaseDecision.PurchaseGranted
        end

        -- Grant and record in memory, then persist once: one write covers both, so
        -- a receipt can never be recorded without its grant. If the write fails,
        -- the in-memory grant is undone and Roblox retries.
        if decision.coins > 0 then
            economy.add(player, decision.coins, product.Id)
        end
        persistence.markReward(player, decision.key)
        if not persistence.save(player) then
            persistence.restore(player, before)
            return Enum.ProductPurchaseDecision.NotProcessedYet
        end

        return Enum.ProductPurchaseDecision.PurchaseGranted
    end
end

return ReceiptProcessor
