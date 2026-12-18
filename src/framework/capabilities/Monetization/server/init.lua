--!strict
-- Monetization (server): the Robux side. Every receipt is decided by the pure rule
-- and recorded before it is confirmed, so a retry can never pay twice. Nothing is
-- granted for an asset id the game did not declare.

local MarketplaceService = game:GetService("MarketplaceService")
local PolicyService = game:GetService("PolicyService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Framework.Capability.Monetization.Catalog)
local PassOwnership = require(script.PassOwnership)
local ReceiptProcessor = require(script.ReceiptProcessor)

local Monetization = { Id = "Monetization" }

local function countOffers(catalog: any): number
    local offers = 0
    for _ in pairs(catalog.Passes) do
        offers += 1
    end
    for _ in pairs(catalog.Products) do
        offers += 1
    end
    return offers
end

function Monetization.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local economy = ctx.get("Economy")
    local log = ctx.Logger
    local catalog = Catalog.normalise(ctx.Config)

    -- Say out loud when the revenue path is inert, instead of quietly selling nothing.
    local offers = countOffers(catalog)
    if offers == 0 then
        log:warn("Monetization: this game declares no passes or products, so it earns nothing yet")
    else
        log:info(`Monetization: {offers} offer(s) configured`)
    end

    local ownsPass, effectValue = PassOwnership.create(catalog)
    ReceiptProcessor.bind(catalog, persistence, economy, log)

    return {
        catalog = catalog,
        ownsPass = ownsPass,
        effectValue = effectValue,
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
