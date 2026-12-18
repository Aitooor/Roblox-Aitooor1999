--!strict
-- Pure promo code registry: case-insensitive normalisation, single-use validation,
-- coin reward lookup, and deterministic snapshots for the client.

local Catalog = require("./Catalog")
local Normalizer = require("./Normalizer")
local Types = require("./Types")

export type CodeEntry = Types.CodeEntry
export type Row = Types.Row

local Registry = {}

Registry.normalize = Normalizer.normalize
Registry.normalise = Normalizer.normalise
Registry.rewardKey = Normalizer.rewardKey
Registry.lookup = Catalog.lookup
Registry.canRedeem = Catalog.canRedeem
Registry.snapshot = Catalog.snapshot

return Registry
