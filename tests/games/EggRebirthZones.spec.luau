--!strict
-- Unit specs for RebirthZones progression catalog and unlock rules.

local RebirthZones = require("../../src/games/grow-brainrot-egg/shared/RebirthZones")

assert(#RebirthZones.list() == 3, "expected 3 rebirth zones")
assert(not RebirthZones.isUnlocked(0, "crystal_ridge"), "r0 locked")
assert(RebirthZones.isUnlocked(1, "crystal_ridge"), "r1 unlocked")
assert(not RebirthZones.isUnlocked(2, "neon_volcano"), "r2 volcano locked")
assert(RebirthZones.isUnlocked(3, "neon_volcano"), "r3 volcano unlocked")
assert(RebirthZones.isUnlocked(5, "galaxy_sanctum"), "r5 galaxy unlocked")
assert(RebirthZones.multiplierFor(0) == 1, "r0 mult 1")
assert(RebirthZones.multiplierFor(1) == 2, "r1 mult 2")
assert(RebirthZones.multiplierFor(4) == 4, "r4 mult 4")
assert(RebirthZones.multiplierFor(8) == 8, "r8 mult 8")

print("EggRebirthZones OK")
