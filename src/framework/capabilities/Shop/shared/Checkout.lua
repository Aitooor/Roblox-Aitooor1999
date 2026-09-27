--!strict
-- Pure purchase decision: can this player buy this upgrade, at this price, right
-- now? Pure, so the rule that protects the shop is the thing under test, and it
-- needs no other module: the caller injects the pricing function it should use.

local Checkout = {}

export type Step = {
    level: number,
    cost: number,
}

export type Next = (offer: any, level: number) -> Step?

export type Decision = {
    ok: boolean,
    reason: string?,
    cost: number,
    nextLevel: number,
}

local function whole(value: any, label: string, minimum: number): number
    if type(value) ~= "number" or value ~= value or value % 1 ~= 0 or value < minimum then
        error(`{label} must be a whole number of at least {minimum}`, 3)
    end
    return value
end

function Checkout.decide(offer: any, level: number, balance: number, next: Next): Decision
    local owned = whole(level, "the level", 0)
    local coins = whole(balance, "the balance", 0)

    local step = next(offer, owned)
    if not step then
        return { ok = false, reason = "already at the maximum level", cost = 0, nextLevel = owned }
    end
    if coins < step.cost then
        return { ok = false, reason = "not enough coins", cost = 0, nextLevel = owned }
    end
    return { ok = true, cost = step.cost, nextLevel = step.level }
end

return Checkout
