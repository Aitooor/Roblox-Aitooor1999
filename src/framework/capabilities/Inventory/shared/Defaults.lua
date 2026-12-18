--!strict
-- The built-in item catalog, used when a game configures none.

local Types = require("./Types")

local Defaults = {}

local DEFAULTS: { Types.Item } = {
    {
        Id = "wooden_sword",
        Name = "Wooden Sword",
        Slot = "Weapon",
        Rarity = "Common",
        Stats = { Attack = 5, Defense = 0, Speed = 1 },
    },
    {
        Id = "leather_tunic",
        Name = "Leather Tunic",
        Slot = "Armor",
        Rarity = "Common",
        Stats = { Attack = 0, Defense = 5, Speed = 1 },
    },
    {
        Id = "lucky_charm",
        Name = "Lucky Charm",
        Slot = "Accessory",
        Rarity = "Common",
        Stats = { Attack = 1, Defense = 1, Speed = 3 },
    },
    {
        Id = "iron_blade",
        Name = "Iron Blade",
        Slot = "Weapon",
        Rarity = "Rare",
        Stats = { Attack = 12, Defense = 1, Speed = 2 },
    },
    {
        Id = "knight_plate",
        Name = "Knight Plate",
        Slot = "Armor",
        Rarity = "Rare",
        Stats = { Attack = 0, Defense = 14, Speed = 0 },
    },
    {
        Id = "swift_boots",
        Name = "Swift Boots",
        Slot = "Accessory",
        Rarity = "Epic",
        Stats = { Attack = 4, Defense = 4, Speed = 12 },
    },
    {
        Id = "arcane_staff",
        Name = "Arcane Staff",
        Slot = "Weapon",
        Rarity = "Epic",
        Stats = { Attack = 24, Defense = 2, Speed = 4 },
    },
    {
        Id = "dragon_scale",
        Name = "Dragon Scale",
        Slot = "Armor",
        Rarity = "Legendary",
        Stats = { Attack = 6, Defense = 35, Speed = 4 },
    },
    {
        Id = "crown_of_stars",
        Name = "Crown of Stars",
        Slot = "Accessory",
        Rarity = "Legendary",
        Stats = { Attack = 18, Defense = 18, Speed = 18 },
    },
}

-- A fresh copy per call: a caller that mutates its catalog must not poison the defaults.
function Defaults.catalog(): { Types.Item }
    local result: { Types.Item } = {}
    for _, item in ipairs(DEFAULTS) do
        table.insert(result, {
            Id = item.Id,
            Name = item.Name,
            Slot = item.Slot,
            Rarity = item.Rarity,
            Stats = {
                Attack = item.Stats.Attack,
                Defense = item.Stats.Defense,
                Speed = item.Stats.Speed,
            },
        })
    end
    return result
end

return Defaults
