--!strict
-- Pure idempotent receipt ledger and TTL consumable reservation recovery math.

local Reservation = {}

export type PendingHold = {
    key: string,
    untilTime: number,
}

export type Inventory = {
    receipts: { [string]: boolean },
    usosPendientes: { [string]: PendingHold },
    [string]: any,
}

function Reservation.normalize(raw: any, validKeys: { [string]: any }, now: number): Inventory
    local tab: Inventory = if type(raw) == "table" then raw else { receipts = {}, usosPendientes = {} }
    tab.receipts = if type(tab.receipts) == "table" then tab.receipts else {}
    tab.usosPendientes = if type(tab.usosPendientes) == "table" then tab.usosPendientes else {}
    for key in pairs(validKeys) do
        if type(tab[key]) ~= "number" then
            tab[key] = 0
        end
    end
    for id, hold in pairs(tab.usosPendientes) do
        if validKeys[hold.key] and hold.untilTime <= now then
            tab[hold.key] = (tab[hold.key] or 0) + 1
            tab.usosPendientes[id] = nil
        end
    end
    return tab
end

function Reservation.grantReceipt(tab: Inventory, receiptId: string, key: string): boolean
    if tab.receipts[receiptId] then
        return false
    end
    tab.receipts[receiptId] = true
    tab[key] = (tab[key] or 0) + 1
    return true
end

function Reservation.reserve(tab: Inventory, holdId: string, key: string, now: number, ttlSecs: number): boolean
    local count = tab[key] or 0
    if count <= 0 or tab.usosPendientes[holdId] then
        return false
    end
    tab[key] = count - 1
    tab.usosPendientes[holdId] = { key = key, untilTime = now + ttlSecs }
    return true
end

function Reservation.confirm(tab: Inventory, holdId: string): boolean
    if not tab.usosPendientes[holdId] then
        return false
    end
    tab.usosPendientes[holdId] = nil
    return true
end

function Reservation.refund(tab: Inventory, holdId: string): boolean
    local hold = tab.usosPendientes[holdId]
    if not hold then
        return false
    end
    tab[hold.key] = (tab[hold.key] or 0) + 1
    tab.usosPendientes[holdId] = nil
    return true
end

return Reservation
