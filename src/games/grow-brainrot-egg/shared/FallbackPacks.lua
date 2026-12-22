--!strict
-- Each product ID must always grant the same coin amount. Configure IDs per experience.
local Packs = {}
local amounts = { 50, 500, 5000, 50000, 500000, 5000000 }
local productsByUniverse: { [number]: { { number } } } = {
    [10791950585] = {
        { 3749760185, 3749760236, 3749760244, 3749760250 },
        { 3749760254, 3749760257, 3749760261, 3749760262 },
        { 3749760265, 3749760270, 3749760275, 3749760282 },
        { 3749760287, 3749760293, 3749760297, 3749760303 },
        { 3749760307, 3749760312, 3749760319, 3749760323 },
        { 3749760327, 3749760332, 3749760336, 3749760342 },
    },
    [10792505334] = {
        { 3749771094, 3749771092, 3749771087, 3749771081 },
        { 3749771073, 3749771064, 3749771053, 3749771044 },
        { 3749771032, 3749771023, 3749771011, 3749771004 },
        { 3749770997, 3749770989, 3749770978, 3749770973 },
        { 3749770964, 3749770956, 3749770948, 3749770938 },
        { 3749770930, 3749770922, 3749770917, 3749770907 },
    },
}

function Packs.quote(deficit: number, uses: number, universeId: number?): any?
    if deficit <= 0 then
        return nil
    end
    local ids = productsByUniverse[universeId or 0]
    local function product(i: number, tier: number): number
        return if ids and ids[i] then ids[i][tier] or 0 else 0
    end
    for i, amount in amounts do
        if amount >= deficit then
            local tier = math.clamp(math.floor(uses) + 1, 1, 4)
            return { amount = amount, tier = tier, productId = product(i, tier) }
        end
    end
    -- Large late-game costs can be covered through multiple fixed-value packs.
    local tier = math.clamp(math.floor(uses) + 1, 1, 4)
    return { amount = amounts[#amounts], tier = tier, productId = product(#amounts, tier) }
end

function Packs.byProduct(id: number, universeId: number?): any?
    if id <= 0 then
        return nil
    end
    local ids = productsByUniverse[universeId or 0]
    if not ids then
        return nil
    end
    for i, row in ids do
        for tier, product in row do
            if product == id then
                return { amount = amounts[i], tier = tier, productId = id }
            end
        end
    end
    return nil
end

function Packs.list(uses: number, universeId: number?): { any }
    local result = {}
    for _, amount in amounts do
        table.insert(result, Packs.quote(amount, uses, universeId))
    end
    return result
end

return Packs
