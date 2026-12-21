--!strict
local Ownership = require("../../src/framework/capabilities/PlayerTags/shared/Ownership")

local raw = ""
raw = Ownership.addOwned(raw, "VIP")
raw = Ownership.addOwned(raw, "PRO67")
raw = Ownership.addOwned(raw, "VIP")
assert(raw == "VIP|PRO67", "dedupe addOwned failed")
assert(Ownership.hasOwned(raw, "VIP") == true, "has VIP")
assert(Ownership.hasOwned(raw, "PRO67") == true, "has PRO67")
assert(Ownership.hasOwned(raw, "PRO") == false, "no partial match")
assert(Ownership.levelFromXp(0) == 1, "xp 0 -> lv 1")
assert(Ownership.levelFromXp(100) == 3, "xp 100 -> lv 3")
assert(Ownership.rankFor(1, 0).title == "ROOKIE", "rookie rank")
assert(Ownership.rankFor(1, 7).title == "LEGEND", "legend via wins")

print("PlayerTags.spec.luau ok")
