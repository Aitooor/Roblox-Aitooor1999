--!strict
-- Shared shapes and vocabularies of the inventory bag.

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

local Types = {}

Types.SLOTS = { "Weapon", "Armor", "Accessory" }
Types.RARITIES = { "Common", "Rare", "Epic", "Legendary" }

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

function Types.isSlot(value: string): boolean
    return VALID_SLOTS[value] == true
end

function Types.isRarity(value: string): boolean
    return VALID_RARITIES[value] == true
end

return Types
