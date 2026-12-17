--!strict
-- Pure skill card catalog and roll logic for SkillDraft: no Roblox APIs, unit-tested.

local Cards = {}

export type Card = {
    Id: string,
    Title: string,
    Description: string,
    Rarity: string,
    Effect: string,
    Amount: number,
}

Cards.CATALOG = {
    {
        Id = "PowerShot",
        Title = "Power Shot",
        Description = "+2 Damage Level",
        Rarity = "Rare",
        Effect = "upgrade_Damage",
        Amount = 2,
    },
    {
        Id = "RapidFire",
        Title = "Rapid Fire",
        Description = "+2 Attack Speed Level",
        Rarity = "Rare",
        Effect = "upgrade_AttackSpeed",
        Amount = 2,
    },
    {
        Id = "Multishot",
        Title = "Multishot",
        Description = "+1 Extra Arrow",
        Rarity = "Epic",
        Effect = "upgrade_Multishot",
        Amount = 1,
    },
    {
        Id = "SwiftStep",
        Title = "Swift Step",
        Description = "+3 Move Speed",
        Rarity = "Common",
        Effect = "walk_speed",
        Amount = 3,
    },
    {
        Id = "Vitality",
        Title = "Vitality",
        Description = "+25 Max HP & Heal",
        Rarity = "Common",
        Effect = "heal_max",
        Amount = 25,
    },
    {
        Id = "GoldRush",
        Title = "Gold Rush",
        Description = "+120 Bonus Coins",
        Rarity = "Common",
        Effect = "coins",
        Amount = 120,
    },
}

function Cards.find(id: string): Card?
    for _, card in ipairs(Cards.CATALOG) do
        if card.Id == id then
            return card
        end
    end
    return nil
end

function Cards.roll(count: number, rngFn: (() -> number)?): { Card }
    if type(count) ~= "number" or count < 1 or count ~= math.floor(count) then
        error("count must be a positive integer", 2)
    end
    local rng = rngFn or math.random
    local pool = table.clone(Cards.CATALOG)
    local picked: { Card } = {}
    local limit = math.min(count, #pool)
    for _ = 1, limit do
        local idx = math.clamp(math.floor(rng() * #pool) + 1, 1, #pool)
        table.insert(picked, pool[idx])
        table.remove(pool, idx)
    end
    return picked
end

return Cards
