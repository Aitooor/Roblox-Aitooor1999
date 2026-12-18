--!strict
-- Pure FlashSale catalog normalisation, rotation, and snapshot builder.

local DealNormalise = require("./DealNormalise")
local DealRotation = require("./DealRotation")
local DealTypes = require("./DealTypes")

local Deals = {}

export type DealSpec = DealTypes.DealSpec
export type DealWindow = DealTypes.DealWindow
export type Snapshot = DealTypes.Snapshot

Deals.DEFAULT_DEALS = DealTypes.DEFAULT_DEALS
Deals.normalise = DealNormalise.normalise
Deals.remainingSeconds = DealRotation.remainingSeconds
Deals.canBuy = DealRotation.canBuy

function Deals.activeDeal(config: any, now: number): DealWindow?
    return DealRotation.activeDeal(Deals.normalise(config), now)
end

function Deals.snapshot(
    config: any,
    now: number,
    remainingStock: number?,
    boughtMap: ({ [string]: boolean } | boolean)?,
    coins: number?
): Snapshot
    local window = Deals.activeDeal(config, now)
    local balance = if type(coins) == "number" then coins else 0
    if not window then
        return {
            Active = false,
            Deal = nil,
            WindowIndex = 0,
            RemainingSeconds = 0,
            RemainingStock = 0,
            AlreadyBought = false,
            CanBuy = false,
            Reason = "no active deal",
            Coins = balance,
        }
    end
    local deal = window.Deal
    local stock = if type(remainingStock) == "number" then math.max(0, math.floor(remainingStock)) else deal.Stock
    local bought = if type(boughtMap) == "boolean"
        then boughtMap
        elseif type(boughtMap) == "table" then (boughtMap :: { [string]: boolean })[deal.Id] == true
        else false
    local ok, reason = Deals.canBuy(deal, stock, balance, bought)
    return {
        Active = true,
        Deal = deal,
        WindowIndex = window.WindowIndex,
        RemainingSeconds = Deals.remainingSeconds(window, now),
        RemainingStock = stock,
        AlreadyBought = bought,
        CanBuy = ok,
        Reason = reason,
        Coins = balance,
    }
end

return Deals
