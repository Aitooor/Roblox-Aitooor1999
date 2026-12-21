--!strict
-- Headless spec for Audio/shared/DefaultCatalog.lua

local DefaultCatalog = require("../../src/framework/capabilities/Audio/shared/DefaultCatalog")

local keys = DefaultCatalog.listKeys()
assert(#keys >= 10, "expected at least 10 curated SFX entries")
local pop = DefaultCatalog.get("CoinPop")
assert(pop ~= nil and string.sub(pop.id, 1, 13) == "rbxassetid://", "expected rbxassetid URI")
assert(DefaultCatalog.get("MissingSfx") == nil, "expected nil for unknown SFX key")

print("audio_default_catalog.spec PASS")
