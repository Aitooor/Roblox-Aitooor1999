--!strict
-- Headless spec for AssetKit/shared/Catalog.lua and DevConsole/shared/Catalog.lua

local AssetCatalog = require("../../src/framework/capabilities/AssetKit/shared/Catalog")
local DevCatalog = require("../../src/framework/capabilities/DevConsole/shared/Catalog")

local egg = AssetCatalog.find("egg_default")
assert(egg ~= nil and egg.localName == "BrainrotEgg", "expected egg_default entry")
local nature = AssetCatalog.byCategory("Nature")
assert(#nature >= 2, "expected at least 2 Nature entries")

assert(DevCatalog.isAuthorized(123, 123, false) == true, "creator must be authorized")
assert(DevCatalog.isAuthorized(999, 123, false) == false, "random player must be rejected")
assert(DevCatalog.isAuthorized(999, 123, true) == true, "Studio must allow dev commands")
assert(DevCatalog.find("give-coins") ~= nil, "give-coins command missing")

print("assetkit_catalog.spec PASS")
