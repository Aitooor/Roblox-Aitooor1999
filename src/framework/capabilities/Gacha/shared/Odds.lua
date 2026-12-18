--!strict
-- Pure gacha odds: weighted rarity tables, visible percentages, guaranteed pity counter,
-- and coin-only roll cost (never Robux). No Roblox APIs.

local OddsNormaliser = require("./OddsNormaliser")
local OddsRoller = require("./OddsRoller")
local OddsTypes = require("./OddsTypes")

local Odds = {}

export type Rarity = OddsTypes.Rarity
export type WeightEntry = OddsTypes.WeightEntry
export type PercentageEntry = OddsTypes.PercentageEntry
export type Spec = OddsTypes.Spec

Odds.RARITY_ORDER = OddsTypes.RARITY_ORDER
Odds.normalise = OddsNormaliser.normalise
Odds.percentages = OddsRoller.percentages
Odds.canRoll = OddsRoller.canRoll
Odds.rollRarity = OddsRoller.rollRarity
Odds.pickItem = OddsRoller.pickItem

return Odds
