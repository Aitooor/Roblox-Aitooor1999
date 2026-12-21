--!strict
-- Pure pricing helpers for coin-shortfall Robux fallback offers.

local Pricing = {}

function Pricing.missingCoins(balance: number, price: number): number
    return math.max(0, math.floor(price) - math.floor(balance))
end

function Pricing.shouldOffer(balance: number, price: number): boolean
    return price > 0 and Pricing.missingCoins(balance, price) > 0
end

function Pricing.suggestRobux(price: number, coinsPerRobux: number?, premiumFactor: number?): number
    local rate = if type(coinsPerRobux) == "number" and coinsPerRobux > 0 then coinsPerRobux else 8
    local factor = if type(premiumFactor) == "number" and premiumFactor > 0 then premiumFactor else 1.25
    if price <= 0 then
        return 0
    end
    return math.max(19, math.ceil((price / rate) * factor))
end

return Pricing
