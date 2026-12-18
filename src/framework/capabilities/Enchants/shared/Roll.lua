--!strict
-- Public facade for Enchants pure roll, cost, bonus, and snapshot helpers.

local RollDefaults = require("./RollDefaults")
local RollEval = require("./RollEval")
local RollSummary = require("./RollSummary")
local RollTypes = require("./RollTypes")

export type StatMap = RollTypes.StatMap
export type EnchantDef = RollTypes.EnchantDef
export type EnchantConfig = RollTypes.EnchantConfig
export type SlotEntry = RollTypes.SlotEntry
export type SlotView = RollTypes.SlotView
export type EnchantSnapshot = RollTypes.EnchantSnapshot

return {
    ROMAN = RollDefaults.ROMAN,
    normalise = RollDefaults.normalise,
    rerollCost = RollSummary.rerollCost,
    rollSlots = RollEval.rollSlots,
    bonuses = RollSummary.bonuses,
    snapshot = RollSummary.snapshot,
}
