--!strict
-- Catalog normalisation for FlashSale deals.

local DealTypes = require("./DealTypes")

local DealNormalise = {}

local function parseDeal(raw: any): DealTypes.DealSpec?
    if type(raw) ~= "table" then
        return nil
    end
    local id = raw.Id
    local duration = raw.DurationSeconds
    local stock = raw.Stock
    local saleCost = raw.SaleCost
    if type(id) ~= "string" or id == "" then
        return nil
    end
    if type(duration) ~= "number" or duration <= 0 then
        return nil
    end
    if type(stock) ~= "number" or stock <= 0 then
        return nil
    end
    if type(saleCost) ~= "number" or saleCost < 0 then
        return nil
    end
    local orig = if type(raw.OriginalCost) == "number" and raw.OriginalCost > 0 then raw.OriginalCost else saleCost
    local pct = if type(raw.DiscountPercent) == "number"
        then raw.DiscountPercent
        elseif orig > 0 then math.max(0, math.floor((1 - saleCost / orig) * 100 + 0.5))
        else 0
    local interval = if type(raw.IntervalSeconds) == "number" and raw.IntervalSeconds >= duration
        then raw.IntervalSeconds
        else duration
    return {
        Id = id,
        Title = if type(raw.Title) == "string" and raw.Title ~= "" then raw.Title else id,
        OriginalCost = orig,
        SaleCost = saleCost,
        DiscountPercent = pct,
        RewardCoins = if type(raw.RewardCoins) == "number" and raw.RewardCoins >= 0 then raw.RewardCoins else 0,
        Stock = math.floor(stock),
        DurationSeconds = duration,
        IntervalSeconds = interval,
        Badge = if type(raw.Badge) == "string" and raw.Badge ~= "" then raw.Badge else "FLASH",
    }
end

function DealNormalise.normalise(config: any): { DealTypes.DealSpec }
    local source: any = nil
    if type(config) == "table" then
        if type(config.FlashSale) == "table" and config.FlashSale.Deals ~= nil then
            source = config.FlashSale.Deals
        elseif config.Deals ~= nil then
            source = config.Deals
        elseif next(config) == nil or #config > 0 then
            source = config
        end
    end
    if type(source) ~= "table" then
        return DealTypes.DEFAULT_DEALS
    end
    local list: { DealTypes.DealSpec } = {}
    for _, raw in ipairs(source) do
        local parsed = parseDeal(raw)
        if parsed then
            table.insert(list, parsed)
        end
    end
    return list
end

return DealNormalise
