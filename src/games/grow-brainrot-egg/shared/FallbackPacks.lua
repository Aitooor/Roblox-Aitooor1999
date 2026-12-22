--!strict
-- Each product ID must always grant the same coin amount. Configure IDs per experience.
local Packs = {}
local amounts = { 50, 500, 5000, 50000, 500000, 5000000 }
local ids = {
    { 0, 0, 0, 0 },
    { 0, 0, 0, 0 },
    { 0, 0, 0, 0 },
    { 0, 0, 0, 0 },
    { 0, 0, 0, 0 },
    { 0, 0, 0, 0 },
}

function Packs.quote(deficit: number, uses: number): any?
    if deficit <= 0 then
        return nil
    end
    for i, amount in amounts do
        if amount >= deficit then
            local tier = math.clamp(math.floor(uses) + 1, 1, 4)
            return { amount = amount, tier = tier, productId = ids[i][tier] }
        end
    end
    -- Large late-game costs can be covered through multiple fixed-value packs.
    local tier = math.clamp(math.floor(uses) + 1, 1, 4)
    return { amount = amounts[#amounts], tier = tier, productId = ids[#amounts][tier] }
end

function Packs.byProduct(id: number): any?
    if id <= 0 then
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

return Packs
