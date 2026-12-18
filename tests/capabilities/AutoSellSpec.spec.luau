--!strict
-- Run headless: luau tests/capabilities/AutoSellSpec.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Filter = require("../../src/framework/capabilities/AutoSell/shared/Filter")

-- 1. Disabled by default
local f = Filter.new(nil)
Assert.isTrue(not f.isEnabled(), "disabled by default")
local dDisabled = f.shouldSell({ Rarity = "Common", Locked = false })
Assert.isTrue(not dDisabled.Sell, "does not sell when disabled")
Assert.equal(dDisabled.Reason, "Disabled", "reason is Disabled")

-- 2. Enabled sells Common/Uncommon, keeps Rare+
f.setEnabled(true)
Assert.isTrue(f.shouldSell({ Rarity = "Common", Locked = false }).Sell, "sells Common")
Assert.isTrue(f.shouldSell({ Rarity = "Uncommon", Locked = false }).Sell, "sells Uncommon")
local dRare = f.shouldSell({ Rarity = "Rare", Locked = false })
Assert.isTrue(not dRare.Sell, "keeps Rare")
Assert.equal(dRare.Reason, "RarityProtected", "reason is RarityProtected")

-- 3. Lock protection
local dLocked = f.shouldSell({ Rarity = "Common", Locked = true })
Assert.isTrue(not dLocked.Sell, "protects locked Common")
Assert.equal(dLocked.Reason, "Locked", "reason is Locked")

f.setKeepLocked(false)
Assert.isTrue(f.shouldSell({ Rarity = "Common", Locked = true }).Sell, "sells locked when KeepLocked=false")

-- 4. Unknown rarity & rarity toggle
local dUnknown = f.shouldSell({ Rarity = "Mythic", Locked = false })
Assert.isTrue(not dUnknown.Sell, "does not sell unknown rarity")
Assert.equal(dUnknown.Reason, "UnknownRarity", "reason is UnknownRarity")

Assert.isTrue(f.toggleRarity("Rare"), "toggleRarity Rare -> true")
Assert.isTrue(f.shouldSell({ Rarity = "Rare", Locked = false }).Sell, "sells Rare after toggle")

-- 5. Serialize / hydrate roundtrip
local saved = f.serialize()
local f2 = Filter.new(nil)
f2.hydrate(saved)
Assert.isTrue(f2.isEnabled(), "hydrated Enabled matches")
Assert.isTrue(not f2.isKeepLocked(), "hydrated KeepLocked matches")
Assert.isTrue(f2.shouldSell({ Rarity = "Rare", Locked = false }).Sell, "hydrated Rare toggle matches")

print("AutoSell/Spec tests passed")
