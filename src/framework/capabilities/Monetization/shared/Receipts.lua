--!strict
-- Pure once-only rule for Roblox receipts. A PurchaseId is granted exactly once,
-- ever: the decision lives here so it is the thing under test, not the wiring.

local Receipts = {}

export type Decision = {
    grant: boolean,
    coins: number,
    key: string,
}

local function keyFor(purchaseId: any): string
    if type(purchaseId) ~= "string" or purchaseId == "" then
        error("a receipt needs a purchase id", 2)
    end
    return `receipt_{purchaseId}`
end

Receipts.keyFor = keyFor

-- `profile` is only read. The caller records the key once the grant is persisted,
-- so a crash between the two can only replay an ungranted receipt, never a paid one.
function Receipts.resolve(product: any, purchaseId: any, profile: any): Decision
    local key = keyFor(purchaseId)
    if type(product) ~= "table" or type(product.Coins) ~= "number" then
        error("a receipt needs to know what it grants", 2)
    end
    if type(profile) ~= "table" or type(profile.rewards) ~= "table" then
        error("a receipt needs the player's profile", 2)
    end

    if profile.rewards[key] == true then
        return { grant = false, coins = 0, key = key }
    end
    return { grant = true, coins = product.Coins, key = key }
end

return Receipts
