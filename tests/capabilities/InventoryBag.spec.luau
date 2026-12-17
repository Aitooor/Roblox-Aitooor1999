--!strict
-- Run headless: luau tests/capabilities/InventoryBag.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Bag = require("../../src/framework/capabilities/Inventory/shared/Bag")

-- Default catalog includes all 3 slots and all 4 rarities.
local defaults = Bag.normalise(nil)
Assert.isTrue(#defaults >= 9, "default catalog has items")

local seenSlots: { [string]: boolean } = {}
local seenRarities: { [string]: boolean } = {}
for _, item in ipairs(defaults) do
    seenSlots[item.Slot] = true
    seenRarities[item.Rarity] = true
end
Assert.isTrue(seenSlots.Weapon, "default catalog covers Weapon slot")
Assert.isTrue(seenSlots.Armor, "default catalog covers Armor slot")
Assert.isTrue(seenSlots.Accessory, "default catalog covers Accessory slot")
Assert.isTrue(seenRarities.Common, "default catalog covers Common rarity")
Assert.isTrue(seenRarities.Rare, "default catalog covers Rare rarity")
Assert.isTrue(seenRarities.Epic, "default catalog covers Epic rarity")
Assert.isTrue(seenRarities.Legendary, "default catalog covers Legendary rarity")

-- Empty state & stat totals.
local state = Bag.emptyState()
local emptyTotals = Bag.statTotals(state, defaults)
Assert.equal(emptyTotals.Attack, 0, "empty bag has 0 attack")
Assert.equal(emptyTotals.Defense, 0, "empty bag has 0 defense")
Assert.equal(emptyTotals.Speed, 0, "empty bag has 0 speed")

-- Cannot equip unowned item.
local okUnowned, reasonUnowned = Bag.equip(state, defaults, "wooden_sword")
Assert.equal(okUnowned, false, "cannot equip unowned item")
Assert.equal(reasonUnowned, "item not owned", "unowned equip reports reason")

-- Cannot equip unknown item.
local okUnknown, reasonUnknown = Bag.equip(state, defaults, "missing_item")
Assert.equal(okUnknown, false, "cannot equip unknown item")
Assert.equal(reasonUnknown, "unknown item", "unknown equip reports reason")

-- Adding items and equipping across slots updates stat totals.
Bag.addItem(state, defaults, "wooden_sword", 1)
Bag.addItem(state, defaults, "leather_tunic", 1)
Bag.addItem(state, defaults, "lucky_charm", 2)
Assert.equal(Bag.countOf(state, "lucky_charm"), 2, "countOf tracks stackable grants")
Assert.isTrue(Bag.hasItem(state, "wooden_sword"), "hasItem is true after addItem")

local okEq1, errEq1 = Bag.equip(state, defaults, "wooden_sword")
Assert.isTrue(okEq1, "can equip owned weapon")
Assert.equal(errEq1, nil, "equip has no error")

local okEq2 = Bag.equip(state, defaults, "leather_tunic")
Assert.isTrue(okEq2, "can equip owned armor")
local okEq3 = Bag.equip(state, defaults, "lucky_charm")
Assert.isTrue(okEq3, "can equip owned accessory")

local totals = Bag.statTotals(state, defaults)
Assert.equal(totals.Attack, 6, "weapon + armor + accessory attack sums to 6")
Assert.equal(totals.Defense, 6, "weapon + armor + accessory defense sums to 6")
Assert.equal(totals.Speed, 5, "weapon + armor + accessory speed sums to 5")

-- Equipping an already equipped item is refused.
local okDupEq, reasonDupEq = Bag.equip(state, defaults, "wooden_sword")
Assert.equal(okDupEq, false, "cannot re-equip already equipped item")
Assert.equal(reasonDupEq, "already equipped", "already equipped reports reason")

-- Equipping another weapon replaces the Weapon slot.
Bag.addItem(state, defaults, "iron_blade", 1)
local okSwap = Bag.equip(state, defaults, "iron_blade")
Assert.isTrue(okSwap, "can swap weapon slot to iron_blade")
Assert.equal(state.Equipped.Weapon, "iron_blade", "weapon slot updated to iron_blade")
local swappedTotals = Bag.statTotals(state, defaults)
Assert.equal(swappedTotals.Attack, 13, "swapped weapon updates attack total")

-- Unequipping by itemId and by slot both work.
local okUneqItem, errUneqItem = Bag.unequip(state, defaults, "iron_blade")
Assert.isTrue(okUneqItem, "can unequip by item id")
Assert.equal(errUneqItem, nil, "unequip by id has no error")
Assert.equal(state.Equipped.Weapon, nil, "weapon slot cleared")

local okUneqSlot = Bag.unequip(state, defaults, "Armor")
Assert.isTrue(okUneqSlot, "can unequip by slot name")
Assert.equal(state.Equipped.Armor, nil, "armor slot cleared")

local okUneqEmpty, reasonUneqEmpty = Bag.unequip(state, defaults, "Armor")
Assert.equal(okUneqEmpty, false, "cannot unequip empty slot")
Assert.equal(reasonUneqEmpty, "slot is empty", "empty slot reports reason")

-- Snapshot reflects owned and equipped flags.
local snap = Bag.snapshot(state, defaults)
local charmSnap: Bag.SnapshotEntry? = nil
for _, entry in ipairs(snap) do
    if entry.Id == "lucky_charm" then
        charmSnap = entry
    end
end
Assert.notNil(charmSnap, "snapshot includes lucky_charm")
Assert.isTrue((charmSnap :: Bag.SnapshotEntry).Owned, "snapshot marks owned")
Assert.isTrue((charmSnap :: Bag.SnapshotEntry).Equipped, "snapshot marks equipped")
Assert.equal((charmSnap :: Bag.SnapshotEntry).Count, 2, "snapshot preserves count")

-- Custom config normalisation and validation.
local custom = Bag.normalise({
    Inventory = {
        Items = {
            {
                Id = "railgun",
                Name = "Neon Railgun",
                Slot = "Weapon",
                Rarity = "Legendary",
                Stats = { Attack = 99, Speed = 5 },
            },
        },
    },
})
Assert.equal(#custom, 1, "custom config overrides default items")
Assert.equal(custom[1].Stats.Defense, 0, "omitted stat defaults to 0")

local function rejects(fn: () -> ()): boolean
    local ok = pcall(fn)
    return not ok
end

Assert.isTrue(
    rejects(function()
        Bag.normalise({ Inventory = { Items = {} } })
    end),
    "rejects empty item list"
)
Assert.isTrue(
    rejects(function()
        Bag.normalise({ Inventory = { Items = { { Id = "bad", Slot = "Helmet" } } } })
    end),
    "rejects invalid slot"
)
Assert.isTrue(
    rejects(function()
        Bag.normalise({ Inventory = { Items = { { Id = "bad", Slot = "Weapon", Rarity = "Mythic" } } } })
    end),
    "rejects invalid rarity"
)
Assert.isTrue(
    rejects(function()
        Bag.normalise({
            Inventory = {
                Items = {
                    { Id = "dup", Slot = "Weapon" },
                    { Id = "dup", Slot = "Armor" },
                },
            },
        })
    end),
    "rejects duplicate item ids"
)

print("Inventory/Bag tests passed")
