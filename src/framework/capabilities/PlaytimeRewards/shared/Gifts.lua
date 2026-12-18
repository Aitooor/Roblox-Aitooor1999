--!strict
-- Pure playtime-gift milestones and snapshot calculation. No Roblox API.

local GiftSnapshot = require("./GiftSnapshot")
local GiftTypes = require("./GiftTypes")
local GiftValidation = require("./GiftValidation")

export type Gift = GiftTypes.Gift
export type GiftSnapshot = GiftTypes.GiftSnapshot

local Gifts = {
    DEFAULT = GiftTypes.DEFAULT,
    normalise = GiftValidation.normalise,
    find = GiftSnapshot.find,
    isUnlocked = GiftSnapshot.isUnlocked,
    snapshot = GiftSnapshot.snapshot,
}

return Gifts
