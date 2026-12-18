--!strict
-- Pure rotation and eligibility math for FlashSale.

local DealTypes = require("./DealTypes")

local DealRotation = {}

export type DealSpec = DealTypes.DealSpec
export type DealWindow = DealTypes.DealWindow

local function slotLength(deal: DealSpec): number
    return math.max(deal.DurationSeconds, deal.IntervalSeconds)
end

function DealRotation.activeDeal(deals: { DealSpec }, now: number): DealWindow?
    if #deals == 0 then
        return nil
    end
    local totalCycle = 0
    for _, deal in ipairs(deals) do
        totalCycle += slotLength(deal)
    end
    if totalCycle <= 0 then
        return nil
    end

    local t = if now < 0 then 0 else now
    local cycleIndex = math.floor(t / totalCycle)
    local offset = t - cycleIndex * totalCycle
    local cursor = 0

    for i, deal in ipairs(deals) do
        local len = slotLength(deal)
        local slotEnd = cursor + len
        if offset < slotEnd then
            local activeEnd = cursor + deal.DurationSeconds
            if offset < activeEnd then
                local cycleStart = cycleIndex * totalCycle
                return {
                    Deal = deal,
                    Index = i,
                    WindowIndex = cycleIndex * #deals + i,
                    StartsAt = cycleStart + cursor,
                    EndsAt = cycleStart + activeEnd,
                }
            end
            return nil
        end
        cursor = slotEnd
    end

    return nil
end

function DealRotation.remainingSeconds(dealWindow: DealWindow?, now: number): number
    if not dealWindow then
        return 0
    end
    return math.max(0, dealWindow.EndsAt - now)
end

function DealRotation.canBuy(
    deal: DealSpec?,
    remainingStock: number,
    coins: number,
    alreadyBought: boolean
): (boolean, string?)
    if not deal then
        return false, "no active deal"
    end
    if alreadyBought then
        return false, "already purchased"
    end
    if remainingStock <= 0 then
        return false, "sold out"
    end
    if coins < deal.SaleCost then
        return false, "not enough coins"
    end
    return true, nil
end

return DealRotation
