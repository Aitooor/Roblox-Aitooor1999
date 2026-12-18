--!strict
-- Pure achievement catalog: no Roblox APIs, deterministic, unit-tested.

local CatalogNormalise = require("./CatalogNormalise")
local CatalogSnapshot = require("./CatalogSnapshot")
local CatalogTypes = require("./CatalogTypes")

export type Rule = CatalogTypes.Rule
export type SnapshotRow = CatalogTypes.SnapshotRow

local Catalog = {}

Catalog.DEFAULTS = CatalogTypes.DEFAULTS
Catalog.normalise = CatalogNormalise.normalise
Catalog.find = CatalogSnapshot.find
Catalog.rewardKey = CatalogSnapshot.rewardKey
Catalog.progress = CatalogSnapshot.progress
Catalog.isUnlocked = CatalogSnapshot.isUnlocked
Catalog.snapshot = CatalogSnapshot.snapshot

return Catalog
