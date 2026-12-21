--!strict
local Players = game:GetService("Players")
local Market = game:GetService("MarketplaceService")
local RS = game:GetService("ReplicatedStorage")
local Ledger = require(RS.Framework.Capability.ReceiptLedger.Reservation)
local Ids = require(RS.Games.GrowBrainrotEgg.MonetizationIds)
local State = require(script.Parent.PlayerState)
local Payments = {}
-- Only persistable rewards can be sold.
Payments.enabled = {
    instant_hatch = true,
    server_meteor_shower = true,
    server_glitch_boss = true,
    boost_x5_15m = true,
    boost_x10_30m = true,
    skip_rebirth = true,
    secret_egg_pack = true,
    spins_x5 = true,
    season_pass_premium = true,
    skip_pass_tier = true,
    flash_sale = true,
    gift_vip = true,
}

local function refresh(player: Player, onlyId: number?)
    local p = State.get(player)
    for _, item in Ids.list() do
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
        for _, item in Ids.list() do
            if item.kind == "product" and item.id == info.ProductId and Payments.enabled[item.key] then
                local p = State.get(player)
                if Ledger.grantReceipt(p.ledger, info.PurchaseId, item.key) then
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
