--!strict
-- Pure pet catalog maths: normalises configured pets, checks purchase/equip rules,
-- and builds deterministic state snapshots.

local CatalogNormalise = require("./CatalogNormalise")
local CatalogQuery = require("./CatalogQuery")
local CatalogTypes = require("./CatalogTypes")

export type Pet = CatalogTypes.Pet
export type Row = CatalogTypes.Row

local Catalog = {}

Catalog.normalise = CatalogNormalise.normalise
Catalog.find = CatalogQuery.find
Catalog.ownedKey = CatalogQuery.ownedKey
Catalog.canBuy = CatalogQuery.canBuy
Catalog.canEquip = CatalogQuery.canEquip
Catalog.snapshot = CatalogQuery.snapshot

return Catalog
