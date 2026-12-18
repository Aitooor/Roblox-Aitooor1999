--!strict
-- Pure tycoon blueprint maths: normalises configured pads, validates dependency
-- chains, checks purchase eligibility, and computes passive income.
--
-- The work lives in sibling modules; this file is the stable public api.

local Catalog = require("./Catalog")
local Queries = require("./Queries")
local Types = require("./Types")

local Blueprint = {}

export type Pad = Types.Pad

Blueprint.normalise = Catalog.normalise
Blueprint.find = Queries.find
Blueprint.unlockKey = Queries.unlockKey
Blueprint.dependenciesMet = Queries.dependenciesMet
Blueprint.canPurchase = Queries.canPurchase
Blueprint.totalIncomePerSec = Queries.totalIncomePerSec

return Blueprint
