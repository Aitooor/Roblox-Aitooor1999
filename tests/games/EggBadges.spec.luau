--!strict
-- Unit specs for HUD quick-action notification badge rules.

local BadgeRules = require("../../src/games/grow-brainrot-egg/shared/BadgeRules")

local empty = BadgeRules.compute({})
assert(not empty.eggs and not empty.rewards and not empty.rebirth and not empty.tools, "empty state has no badges")

local eggsOnly = BadgeRules.compute({ eggs = { meteor_egg = 1 } })
assert(eggsOnly.eggs and not eggsOnly.rewards and not eggsOnly.rebirth, "eggs badge")

local spinsOnly = BadgeRules.compute({ freeSpins = 2 })
assert(spinsOnly.rewards and not spinsOnly.eggs, "rewards badge")

local rebirthReady = BadgeRules.compute({ coins = 5000, rebirthCost = 5000, ownedTools = {} })
assert(rebirthReady.rebirth and rebirthReady.tools, "rebirth and tool badges")

local allToolsOwned = BadgeRules.compute({
    coins = 1000000,
    rebirthCost = 2000000,
    ownedTools = {
        wood_bat = true,
        stone_mallet = true,
        crystal_pick = true,
        gold_breaker = true,
        neon_hammer = true,
        rainbow_smasher = true,
        galaxy_blade = true,
        glitch_crusher = true,
    },
})
assert(not allToolsOwned.tools and not allToolsOwned.rebirth, "owned tools ignored and rebirth locked")

print("EggBadges OK")
