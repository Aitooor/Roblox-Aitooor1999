--!strict
-- Pure inventory bag: validates item catalogs, tracks owned item counts and equipped slots
-- (Weapon, Armor, Accessory), and computes total equipped stats without Roblox APIs.
--
-- The work lives in sibling modules; this file is the stable public api.

local Catalog = require("./Catalog")
local State = require("./State")
local Summary = require("./Summary")
local Types = require("./Types")

local Bag = {}

export type Slot = Types.Slot
export type Rarity = Types.Rarity
export type Stats = Types.Stats
export type Item = Types.Item
export type State = Types.State
export type SnapshotEntry = Types.SnapshotEntry

Bag.SLOTS = Types.SLOTS
Bag.RARITIES = Types.RARITIES
Bag.normalise = Catalog.normalise
Bag.find = State.find
Bag.emptyState = State.empty
Bag.countOf = State.countOf
Bag.hasItem = State.hasItem
Bag.addItem = State.addItem
Bag.equip = State.equip
Bag.unequip = State.unequip
Bag.statTotals = Summary.statTotals
Bag.snapshot = Summary.snapshot

return Bag
