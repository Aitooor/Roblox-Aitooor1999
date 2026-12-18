--!strict
-- Lookup, unlock checks, and snapshot calculation for playtime gifts. No Roblox API.

local GiftTypes = require("./GiftTypes")
local GiftValidation = require("./GiftValidation")

type Gift = GiftTypes.Gift
type GiftSnapshot = GiftTypes.GiftSnapshot

local GiftSnapshotModule = {}

function GiftSnapshotModule.find(gifts: { Gift }, id: string): Gift?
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

function GiftSnapshotModule.isUnlocked(elapsed: number, gift: Gift): boolean
    local cleanElapsed = GiftValidation.nonNegativeNumber(elapsed, "elapsed")
    local cleanGift = GiftValidation.validateGift(gift)
    return cleanElapsed >= cleanGift.Seconds
end

function GiftSnapshotModule.snapshot(
    gifts: { Gift },
    elapsed: number,
    claimedMap: { [string]: boolean }?
): { GiftSnapshot }
    local cleanElapsed = GiftValidation.nonNegativeNumber(elapsed, "elapsed")
    local cleanGifts = GiftValidation.normalise(gifts)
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

return GiftSnapshotModule
