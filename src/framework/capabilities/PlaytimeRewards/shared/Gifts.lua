--!strict
-- Pure playtime-gift milestones and snapshot calculation. No Roblox API.

local Gifts = {}

export type Gift = {
    Id: string,
    Title: string,
    Seconds: number,
    Coins: number,
}

export type GiftSnapshot = {
    Id: string,
    Title: string,
    Seconds: number,
    Coins: number,
    Unlocked: boolean,
    Claimed: boolean,
    Claimable: boolean,
    RemainingSeconds: number,
}

Gifts.DEFAULT = {
    { Id = "gift_60", Title = "1 Min Gift", Seconds = 60, Coins = 25 },
    { Id = "gift_180", Title = "3 Min Gift", Seconds = 180, Coins = 50 },
    { Id = "gift_300", Title = "5 Min Gift", Seconds = 300, Coins = 100 },
    { Id = "gift_600", Title = "10 Min Gift", Seconds = 600, Coins = 200 },
    { Id = "gift_900", Title = "15 Min Gift", Seconds = 900, Coins = 400 },
} :: { Gift }

local function nonNegativeNumber(value: any, label: string): number
    if type(value) ~= "number" or value ~= value or value < 0 then
        error(`{label} must be a non-negative number`, 3)
    end
    return value
end

local function validateGift(gift: any, index: number?): Gift
    if type(gift) ~= "table" then
        error("gift must be a table", 3)
    end
    local prefix = if index then `gift #{index}` else "gift"
    if type(gift.Id) ~= "string" or gift.Id == "" then
        error(`{prefix} Id must be a non-empty string`, 3)
    end
    if type(gift.Title) ~= "string" or gift.Title == "" then
        error(`{prefix} Title must be a non-empty string`, 3)
    end
    local seconds = nonNegativeNumber(gift.Seconds, `{prefix} Seconds`)
    if seconds <= 0 then
        error(`{prefix} Seconds must be positive`, 3)
    end
    local coins = nonNegativeNumber(gift.Coins, `{prefix} Coins`)
    return {
        Id = gift.Id,
        Title = gift.Title,
        Seconds = seconds,
        Coins = coins,
    }
end

function Gifts.normalise(gifts: any): { Gift }
    local source = if gifts == nil then Gifts.DEFAULT else gifts
    if type(source) ~= "table" or #source == 0 then
        error("gifts must be a non-empty list", 2)
    end
    local result: { Gift } = {}
    local seen: { [string]: boolean } = {}
    for index, entry in ipairs(source) do
        local validated = validateGift(entry, index)
        if seen[validated.Id] then
            error(`duplicate gift Id: {validated.Id}`, 2)
        end
        seen[validated.Id] = true
        table.insert(result, validated)
    end
    return result
end

function Gifts.find(gifts: { Gift }, id: string): Gift?
    if type(id) ~= "string" or id == "" then
        return nil
    end
    for _, gift in ipairs(gifts) do
        if gift.Id == id then
            return gift
        end
    end
    return nil
end

function Gifts.isUnlocked(elapsed: number, gift: Gift): boolean
    local cleanElapsed = nonNegativeNumber(elapsed, "elapsed")
    local cleanGift = validateGift(gift)
    return cleanElapsed >= cleanGift.Seconds
end

function Gifts.snapshot(gifts: { Gift }, elapsed: number, claimedMap: { [string]: boolean }?): { GiftSnapshot }
    local cleanElapsed = nonNegativeNumber(elapsed, "elapsed")
    local cleanGifts = Gifts.normalise(gifts)
    local claimedTable: { [string]: boolean } = if type(claimedMap) == "table" then claimedMap else {}

    local list: { GiftSnapshot } = {}
    for _, gift in ipairs(cleanGifts) do
        local unlocked = cleanElapsed >= gift.Seconds
        local claimed = claimedTable[gift.Id] == true
        local remaining = math.max(0, math.ceil(gift.Seconds - cleanElapsed))
        table.insert(list, {
            Id = gift.Id,
            Title = gift.Title,
            Seconds = gift.Seconds,
            Coins = gift.Coins,
            Unlocked = unlocked,
            Claimed = claimed,
            Claimable = unlocked and not claimed,
            RemainingSeconds = remaining,
        })
    end
    return list
end

return Gifts
