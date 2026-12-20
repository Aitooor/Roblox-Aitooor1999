-- Server-side offers scoped to a single life. ReceiptLedger handles the payment.
type Offer = { id: string, expires: number, restore: () -> boolean }
local offers: { [unknown]: Offer? } = {}
local M = {}
function M.cancel(p)
    offers[p] = nil
end
function M.open(p, id, expires, restore)
    offers[p] = { id = id, expires = expires, restore = restore }
end
function M.reserve(p: unknown, id: string, clock: () -> number): ((boolean) -> boolean)?
    local current = offers[p]
    if not current or current.id ~= id or clock() >= current.expires then
        return nil
    end
    return function(paid)
        if not paid or offers[p] ~= current or clock() >= current.expires then
            return false
        end
        if not current.restore() then
            return false
        end
        offers[p] = nil
        return true
    end
end
return M
