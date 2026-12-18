--!strict
-- Pure SeasonPass tier definitions and helpers: no Roblox APIs, deterministic, unit-tested.

local TierDefaults = require("./TierDefaults")
local TierNormalise = require("./TierNormalise")
local TierProgress = require("./TierProgress")

local Tiers = {}

export type Tier = TierDefaults.Tier
export type SnapshotRow = TierDefaults.SnapshotRow

Tiers.DEFAULT_COUNTER = TierDefaults.DEFAULT_COUNTER
Tiers.DEFAULTS = TierDefaults.DEFAULTS

Tiers.normalise = TierNormalise.normalise
Tiers.counter = TierNormalise.counter

Tiers.find = TierProgress.find
Tiers.rewardKey = TierProgress.rewardKey
Tiers.isUnlocked = TierProgress.isUnlocked
Tiers.canClaim = TierProgress.canClaim
Tiers.snapshot = TierProgress.snapshot

return Tiers
