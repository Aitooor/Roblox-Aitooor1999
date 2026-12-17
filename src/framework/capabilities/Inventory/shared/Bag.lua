--!strict
-- Pure inventory bag: validates item catalogs, tracks owned item counts and equipped slots
-- (Weapon, Armor, Accessory), and computes total equipped stats without Roblox APIs.

local Bag = {}

export type Slot = "Weapon" | "Armor" | "Accessory"
export type Rarity = "Common" | "Rare" | "Epic" | "Legendary"

export type Stats = {
    Attack: number,
    Defense: number,
    Speed: number,
}

export type Item = {
    Id: string,
    Name: string,
    Slot: Slot,
    Rarity: Rarity,
    Stats: Stats,
}

export type State = {
    Items: { [string]: number },
    Equipped: { [Slot]: string? },
}

export type SnapshotEntry = {
    Id: string,
    Name: string,
    Slot: Slot,
    Rarity: Rarity,
    Stats: Stats,
    Count: number,
    Owned: boolean,
    Equipped: boolean,
}

Bag.SLOTS = { "Weapon", "Armor", "Accessory" }
Bag.RARITIES = { "Common", "Rare", "Epic", "Legendary" }

local VALID_SLOTS: { [string]: boolean } = {
    Weapon = true,
    Armor = true,
    Accessory = true,
}

local VALID_RARITIES: { [string]: boolean } = {
    Common = true,
    Rare = true,
    Epic = true,
    Legendary = true,
}

local DEFAULTS: { Item } = {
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

local function nonNegativeNumber(value: any, fallback: number, label: string): number
    if value == nil then
        return fallback
    end
    if type(value) ~= "number" or value ~= value or value < 0 then
        error(`{label} must be a non-negative number`, 3)
    end
    return value
end

local function normaliseStats(raw: any, label: string): Stats
    if raw == nil then
        return { Attack = 0, Defense = 0, Speed = 0 }
    end
    if type(raw) ~= "table" then
        error(`{label}.Stats must be a table`, 3)
    end
    return {
        Attack = nonNegativeNumber(raw.Attack, 0, `{label}.Stats.Attack`),
        Defense = nonNegativeNumber(raw.Defense, 0, `{label}.Stats.Defense`),
        Speed = nonNegativeNumber(raw.Speed, 0, `{label}.Stats.Speed`),
    }
end

local function cloneItem(item: Item): Item
    return {
        Id = item.Id,
        Name = item.Name,
        Slot = item.Slot,
        Rarity = item.Rarity,
        Stats = {
            Attack = item.Stats.Attack,
            Defense = item.Stats.Defense,
            Speed = item.Stats.Speed,
        },
    }
end

function Bag.normalise(config: any): { Item }
    local section = if type(config) == "table" and type(config.Inventory) == "table" then config.Inventory else nil
    local rawItems = if section and type(section.Items) == "table"
        then section.Items
        elseif section and type(section.Catalog) == "table" then section.Catalog
        else nil

    if rawItems == nil then
        local result: { Item } = {}
        for _, item in ipairs(DEFAULTS) do
            table.insert(result, cloneItem(item))
        end
        return result
    end

    if #rawItems == 0 then
        error("Inventory.Items must not be empty", 2)
    end

    local result: { Item } = {}
    local seen: { [string]: boolean } = {}
    for index, raw in ipairs(rawItems) do
        if type(raw) ~= "table" then
            error(`Inventory.Items[{index}] must be a table`, 2)
        end
        local entry: { [string]: any } = raw :: any
        local id = entry.Id
        if type(id) ~= "string" or id == "" then
            error(`Inventory.Items[{index}].Id must be a non-empty string`, 2)
        end
        if seen[id] then
            error(`Inventory.Items: duplicate item id "{id}"`, 2)
        end
        seen[id] = true

        local slot = entry.Slot
        if type(slot) ~= "string" or not VALID_SLOTS[slot] then
            error(`Inventory.Items[{index}].Slot must be Weapon, Armor, or Accessory`, 2)
        end

        local rarity = if entry.Rarity == nil then "Common" else entry.Rarity
        if type(rarity) ~= "string" or not VALID_RARITIES[rarity] then
            error(`Inventory.Items[{index}].Rarity must be Common, Rare, Epic, or Legendary`, 2)
        end

        local name = if entry.Name == nil then id else entry.Name
        if type(name) ~= "string" or name == "" then
            error(`Inventory.Items[{index}].Name must be a non-empty string`, 2)
        end

        table.insert(result, {
            Id = id,
            Name = name,
            Slot = slot :: Slot,
            Rarity = rarity :: Rarity,
            Stats = normaliseStats(entry.Stats, `Inventory.Items[{index}]`),
        })
    end

    return result
end

function Bag.find(catalog: { Item }, id: string): (Item?, number?)
    for index, item in ipairs(catalog) do
        if item.Id == id then
            return item, index
        end
    end
    return nil, nil
end

function Bag.emptyState(): State
    return {
        Items = {},
        Equipped = {},
    }
end

function Bag.countOf(state: State, itemId: string): number
    return state.Items[itemId] or 0
end

function Bag.hasItem(state: State, itemId: string): boolean
    return (state.Items[itemId] or 0) > 0
end

function Bag.addItem(state: State, catalog: { Item }, itemId: string, amount: number?): State
    local item = Bag.find(catalog, itemId)
    if not item then
        error(`unknown item "{itemId}"`, 2)
    end
    local delta = if amount == nil then 1 else amount
    if type(delta) ~= "number" or delta ~= delta or delta <= 0 or delta % 1 ~= 0 then
        error("amount must be a positive whole number", 2)
    end
    state.Items[itemId] = (state.Items[itemId] or 0) + delta
    return state
end

function Bag.equip(state: State, catalog: { Item }, itemId: string): (boolean, string?)
    local item = Bag.find(catalog, itemId)
    if not item then
        return false, "unknown item"
    end
    if not Bag.hasItem(state, itemId) then
        return false, "item not owned"
    end
    if state.Equipped[item.Slot] == itemId then
        return false, "already equipped"
    end
    state.Equipped[item.Slot] = itemId
    return true, nil
end

function Bag.unequip(state: State, catalog: { Item }, slotOrItemId: string): (boolean, string?)
    if VALID_SLOTS[slotOrItemId] then
        local slot = slotOrItemId :: Slot
        if state.Equipped[slot] == nil then
            return false, "slot is empty"
        end
        state.Equipped[slot] = nil
        return true, nil
    end

    local item = Bag.find(catalog, slotOrItemId)
    if not item then
        return false, "unknown item"
    end
    if state.Equipped[item.Slot] ~= item.Id then
        return false, "item not equipped"
    end
    state.Equipped[item.Slot] = nil
    return true, nil
end

function Bag.statTotals(state: State, catalog: { Item }): Stats
    local totals: Stats = { Attack = 0, Defense = 0, Speed = 0 }
    for _, slot in ipairs(Bag.SLOTS) do
        local equippedId = state.Equipped[slot :: Slot]
        if equippedId then
            local item = Bag.find(catalog, equippedId)
            if item then
                totals.Attack += item.Stats.Attack
                totals.Defense += item.Stats.Defense
                totals.Speed += item.Stats.Speed
            end
        end
    end
    return totals
end

function Bag.snapshot(state: State, catalog: { Item }): { SnapshotEntry }
    local entries: { SnapshotEntry } = {}
    for _, item in ipairs(catalog) do
        local count = state.Items[item.Id] or 0
        table.insert(entries, {
            Id = item.Id,
            Name = item.Name,
            Slot = item.Slot,
            Rarity = item.Rarity,
            Stats = {
                Attack = item.Stats.Attack,
                Defense = item.Stats.Defense,
                Speed = item.Stats.Speed,
            },
            Count = count,
            Owned = count > 0,
            Equipped = state.Equipped[item.Slot] == item.Id,
        })
    end
    return entries
end

return Bag
