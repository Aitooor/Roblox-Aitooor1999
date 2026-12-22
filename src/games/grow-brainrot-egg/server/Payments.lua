--!strict
local Players = game:GetService("Players")
local Market = game:GetService("MarketplaceService")
local RS = game:GetService("ReplicatedStorage")
local Ledger = require(RS.Framework.Capability.ReceiptLedger.Reservation)
local Ids = require(RS.Games.GrowBrainrotEgg.MonetizationIds)
local State = require(script.Parent.PlayerState)
local Payments = {}
-- Only persistable rewards can be sold.
Payments.enabled = require(RS.Games.GrowBrainrotEgg.ProductAvailability)

local function refresh(player: Player, onlyId: number?)
    local p = State.get(player)
    for _, item in Ids.list(game.GameId) do
        if item.kind == "pass" and item.id > 0 and (not onlyId or onlyId == item.id) then
            local ok, owns = pcall(Market.UserOwnsGamePassAsync, Market, player.UserId, item.id)
            if ok then
                p.ownedPasses[item.key] = owns
            end
        end
    end
    local apply = require(script.Parent.PassPerks)
    if not onlyId then
        player.CharacterAdded:Connect(function(character)
            apply(player, p, character)
        end)
    end
    apply(player, p, player.Character)
    State.sync(player)
end

function Payments.start(fulfill: any)
    local offers = require(script.Parent.FallbackOffers)
    local packReceipt = require(script.Parent.PackReceipt)
    Market.PromptProductPurchaseFinished:Connect(offers.finished)
    Players.PlayerAdded:Connect(function(player)
        refresh(player, nil)
    end)
    for _, player in Players:GetPlayers() do
        task.spawn(refresh, player, nil)
    end
    Market.PromptGamePassPurchaseFinished:Connect(function(player, id, bought)
        if bought then
            refresh(player, id)
        end
    end)
    Market.ProcessReceipt = function(info)
        local retry = Enum.ProductPurchaseDecision.NotProcessedYet
        local player = Players:GetPlayerByUserId(info.PlayerId)
        if not player or info.ProductId <= 0 then
            return retry
        end
        local decision = packReceipt(player, info)
        if decision then
            return decision
        end
        for _, item in Ids.list(game.GameId) do
            if item.kind == "product" and item.id == info.ProductId and Payments.enabled[item.key] then
                local p = State.get(player)
                if Ledger.grantReceipt(p.ledger, info.PurchaseId, item.key) then
                    if item.key == "secret_egg_pack" or item.key == "spins_x5" then
                        p.hasPaidCurrency = true
                    end
                    fulfill(player, item.key)
                end
                if State.save(player) then
                    return Enum.ProductPurchaseDecision.PurchaseGranted
                end
                return retry
            end
        end
        return retry
    end
end
return Payments
