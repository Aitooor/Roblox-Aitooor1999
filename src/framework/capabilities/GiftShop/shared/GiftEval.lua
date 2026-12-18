--!strict
-- Pure gift rules for GiftShop.

local GiftTypes = require("./GiftTypes")

local GiftEval = {}

function GiftEval.canGift(item: GiftTypes.GiftItem?, senderId: number, recipientId: number): (boolean, string?)
    if not item then
        return false, "Unknown gift"
    end
    if type(senderId) ~= "number" or type(recipientId) ~= "number" or recipientId <= 0 then
        return false, "Pick a player to gift"
    end
    if senderId == recipientId then
        return false, "You can't gift yourself"
    end
    return true, nil
end

function GiftEval.snapshot(
    catalog: { GiftTypes.GiftItem },
    senderId: number,
    recipientId: number?
): { GiftTypes.GiftRow }
    local rows: { GiftTypes.GiftRow } = {}
    for _, item in ipairs(catalog) do
        local ok, reason = GiftEval.canGift(item, senderId, recipientId or 0)
        table.insert(rows, {
            Id = item.Id,
            Title = item.Title,
            Robux = item.Robux,
            RewardCoins = item.RewardCoins,
            Badge = item.Badge,
            CanGift = ok,
            Reason = reason,
        })
    end
    return rows
end

return GiftEval
