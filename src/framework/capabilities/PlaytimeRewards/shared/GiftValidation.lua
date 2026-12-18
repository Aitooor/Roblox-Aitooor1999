--!strict
-- Validation and normalisation for playtime-gift milestone definitions. No Roblox API.

local GiftTypes = require("./GiftTypes")

type Gift = GiftTypes.Gift

local GiftValidation = {}

function GiftValidation.nonNegativeNumber(value: any, label: string): number
    if type(value) ~= "number" or value ~= value or value < 0 then
        error(`{label} must be a non-negative number`, 3)
    end
    return value
end

function GiftValidation.validateGift(gift: any, index: number?): Gift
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
    local seconds = GiftValidation.nonNegativeNumber(gift.Seconds, `{prefix} Seconds`)
    if seconds <= 0 then
        error(`{prefix} Seconds must be positive`, 3)
    end
    local coins = GiftValidation.nonNegativeNumber(gift.Coins, `{prefix} Coins`)
    return {
        Id = gift.Id,
        Title = gift.Title,
        Seconds = seconds,
        Coins = coins,
    }
end

function GiftValidation.normalise(gifts: any): { Gift }
    local source = if gifts == nil then GiftTypes.DEFAULT else gifts
    if type(source) ~= "table" or #source == 0 then
        error("gifts must be a non-empty list", 2)
    end
    local result: { Gift } = {}
    local seen: { [string]: boolean } = {}
    for index, entry in ipairs(source) do
        local validated = GiftValidation.validateGift(entry, index)
        if seen[validated.Id] then
            error(`duplicate gift Id: {validated.Id}`, 2)
        end
        seen[validated.Id] = true
        table.insert(result, validated)
    end
    return result
end

return GiftValidation
