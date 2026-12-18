--!strict
-- Gifts: giftable Robux products for GiftShop (normalise, find, canGift, snapshot).

local GiftEval = require("./GiftEval")
local GiftTypes = require("./GiftTypes")

export type GiftItem = GiftTypes.GiftItem
export type GiftRow = GiftTypes.GiftRow

local Gifts = {}

local function num(value: any, fallback: number): number
    return if type(value) == "number" and value >= 0 then math.floor(value) else fallback
end

local function str(value: any, fallback: string): string
    return if type(value) == "string" then value else fallback
end

function Gifts.normalise(config: any): { GiftItem }
    local section = if type(config) == "table" then (config.GiftShop or config) else nil
    local raw = if type(section) == "table" then section.Gifts else nil
    local source: { any } = if type(raw) == "table" and #raw > 0 then raw else GiftTypes.DEFAULT_GIFTS
    local items: { GiftItem } = {}
    local seen: { [string]: boolean } = {}
    for _, entry in ipairs(source) do
        if type(entry) == "table" and type(entry.Id) == "string" and entry.Id ~= "" and not seen[entry.Id] then
            seen[entry.Id] = true
            table.insert(items, {
                Id = entry.Id,
                Title = str(entry.Title, entry.Id),
                Robux = num(entry.Robux, 0),
                ProductId = num(entry.ProductId, 0),
                RewardCoins = num(entry.RewardCoins, 0),
                PerkKey = str(entry.PerkKey, ""),
                Badge = str(entry.Badge, ""),
            })
        end
    end
    return items
end

function Gifts.find(catalog: { GiftItem }, id: string): GiftItem?
    for _, item in ipairs(catalog) do
        if item.Id == id then
            return item
        end
    end
    return nil
end

Gifts.canGift = GiftEval.canGift

function Gifts.snapshot(
    catalog: { GiftItem },
    recipients: { [number]: string }?,
    senderId: number?,
    recipientId: number?
): { [string]: any }
    local targets: { { UserId: number, Name: string } } = {}
    local source: { [number]: string } = recipients or {}
    for userId, name in pairs(source) do
        if userId ~= senderId then
            table.insert(targets, { UserId = userId, Name = name })
        end
    end
    table.sort(targets, function(a: { UserId: number, Name: string }, b: { UserId: number, Name: string })
        return a.UserId < b.UserId
    end)
    return { Items = GiftEval.snapshot(catalog, senderId or 0, recipientId), Recipients = targets }
end

return Gifts
