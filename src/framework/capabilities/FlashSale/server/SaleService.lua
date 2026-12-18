--!strict
-- FlashSale server state, window tracking, and purchase execution.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Deals = require(ReplicatedStorage.Framework.Capability.FlashSale.Deals)

local SaleService = {}

export type State = {
    deals: { Deals.DealSpec },
    economy: any,
    purchased: any,
    stateEvent: RemoteEvent,
    purchasedEvent: RemoteEvent,
    elapsed: number,
    windowIndex: number,
    remainingStock: number,
    boughtByUser: { [number]: boolean },
}

function SaleService.syncWindow(state: State): boolean
    local window = Deals.activeDeal(state.deals, state.elapsed)
    local nextIndex = if window then window.WindowIndex else 0
    if nextIndex ~= state.windowIndex then
        state.windowIndex = nextIndex
        state.remainingStock = if window then window.Deal.Stock else 0
        state.boughtByUser = {}
        return true
    end
    return false
end

function SaleService.snapshotFor(state: State, player: Player): Deals.Snapshot
    local coins = state.economy.get(player)
    local bought = state.boughtByUser[player.UserId] == true
    return Deals.snapshot(state.deals, state.elapsed, state.remainingStock, bought, coins)
end

function SaleService.broadcast(state: State)
    for _, player in ipairs(Players:GetPlayers()) do
        state.stateEvent:FireClient(player, SaleService.snapshotFor(state, player))
    end
end

function SaleService.buy(state: State, player: Player): (boolean, string?)
    SaleService.syncWindow(state)
    local window = Deals.activeDeal(state.deals, state.elapsed)
    if not window then
        return false, "no active deal"
    end
    local deal = window.Deal
    local alreadyBought = state.boughtByUser[player.UserId] == true
    local ok, reason = Deals.canBuy(deal, state.remainingStock, state.economy.get(player), alreadyBought)
    if not ok then
        return false, reason
    end

    -- Deduct cost before granting reward and recording the purchase.
    state.economy.add(player, -deal.SaleCost, "flash_sale_cost")
    if deal.RewardCoins > 0 then
        state.economy.add(player, deal.RewardCoins, "flash_sale_reward")
    end
    state.remainingStock = math.max(0, state.remainingStock - 1)
    state.boughtByUser[player.UserId] = true

    state.purchased:fire(player, deal.Id, deal.SaleCost, deal.RewardCoins, state.remainingStock)
    state.purchasedEvent:FireAllClients({
        UserId = player.UserId,
        PlayerName = player.Name,
        DealId = deal.Id,
        Title = deal.Title,
        RemainingStock = state.remainingStock,
    })
    SaleService.broadcast(state)
    return true, nil
end

return SaleService
