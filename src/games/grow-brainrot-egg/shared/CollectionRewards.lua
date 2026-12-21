--!strict
-- Pure catalog and helpers for Collection Book milestone rewards.

export type Milestone = {
    count: number,
    coins: number,
    eggId: string,
    eggQty: number,
    luckBonus: number,
    label: string,
}

local CollectionRewards = {}

local LIST: { Milestone } = {
    { count = 5, coins = 500, eggId = "crystal_egg", eggQty = 1, luckBonus = 0.1, label = "+10% Luck" },
    { count = 10, coins = 2500, eggId = "neon_egg", eggQty = 1, luckBonus = 0.25, label = "+25% Luck" },
    { count = 15, coins = 15000, eggId = "galaxy_egg", eggQty = 2, luckBonus = 0.5, label = "+50% Luck" },
    { count = 20, coins = 100000, eggId = "secret_glitch_egg", eggQty = 3, luckBonus = 1.0, label = "+100% Luck" },
}

local BY_COUNT: { [number]: Milestone } = {}
for _, m in ipairs(LIST) do
    BY_COUNT[m.count] = m
end

function CollectionRewards.list(): { Milestone }
    return LIST
end

function CollectionRewards.byCount(count: number): Milestone?
    return BY_COUNT[count]
end

function CollectionRewards.discoveredCount(collection: { [string]: boolean }?): number
    if not collection then
        return 0
    end
    local n = 0
    for _, unlocked in pairs(collection) do
        if unlocked then
            n += 1
        end
    end
    return n
end

function CollectionRewards.luckMultiplier(claimed: { [string]: boolean }?): number
    if not claimed then
        return 1
    end
    local bonus = 0
    for _, m in ipairs(LIST) do
        if claimed[tostring(m.count)] then
            bonus += m.luckBonus
        end
    end
    return 1 + bonus
end

function CollectionRewards.canClaim(
    collection: { [string]: boolean }?,
    claimed: { [string]: boolean }?,
    count: number
): boolean
    local m = BY_COUNT[count]
    if not m then
        return false
    end
    if claimed and claimed[tostring(count)] then
        return false
    end
    return CollectionRewards.discoveredCount(collection) >= count
end

return CollectionRewards
