--!strict
-- Pure catalog and validation helpers for player-to-player coin gifts.

export type GiftItem = {
    id: string,
    cost: number,
    kind: "egg" | "spins",
    eggId: string?,
    amount: number,
    label: string,
}

local ITEMS: { GiftItem } = {
    { id = "gift_meteor_egg", cost = 500, kind = "egg", eggId = "meteor_egg", amount = 1, label = "Meteor Egg" },
    { id = "gift_neon_egg", cost = 2500, kind = "egg", eggId = "neon_egg", amount = 1, label = "Neon Egg" },
    { id = "gift_spins_x2", cost = 1200, kind = "spins", amount = 2, label = "2x Spins" },
}

local GiftCatalog = {}

function GiftCatalog.list(): { GiftItem }
    return ITEMS
end

function GiftCatalog.byId(id: string): GiftItem?
    for _, item in ipairs(ITEMS) do
        if item.id == id then
            return item
        end
    end
    return nil
end

function GiftCatalog.canGift(senderId: number, targetId: number, coins: number, giftId: string): (boolean, string?)
    if senderId == targetId then
        return false, "self"
    end
    local item = GiftCatalog.byId(giftId)
    if not item then
        return false, "unknown"
    end
    if coins < item.cost then
        return false, "coins"
    end
    return true, nil
end

return GiftCatalog
