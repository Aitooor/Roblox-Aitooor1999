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

    -- Say out loud when the revenue path is inert, instead of quietly selling nothing.
    local offers = 0
    for _ in pairs(catalog.Passes) do
        offers += 1
    end
    for _ in pairs(catalog.Products) do
        offers += 1
    end
    if offers == 0 then
        log:warn("Monetization: this game declares no passes or products, so it earns nothing yet")
    else
        log:info(`Monetization: {offers} offer(s) configured`)
    end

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

    -- A pass bought during the session must count from that moment, not from the next
    -- one: the ownership cache only ever holds the answer, never the refusal.
    MarketplaceService.PromptGamePassPurchaseFinished:Connect(
        function(player: Player, assetId: number, purchased: boolean)
            if not purchased then
                return
            end
            local cached = passCache[player]
            if cached then
                cached[assetId] = nil
            end
        end
    )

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

    return {
        catalog = catalog,
        ownsPass = ownsPass,
        -- The highest value any owned pass gives to this effect, or 1 when none does,
        -- so a caller can multiply without asking whether Monetization is composed.
        effectValue = function(player: Player, effect: string): number
            local best = 1
            for _, pass in pairs(catalog.Passes) do
                if pass.Effect == effect and ownsPass(player, pass.Id) then
                    best = math.max(best, pass.Value or 1)
                end
            end
            return best
        end,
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
