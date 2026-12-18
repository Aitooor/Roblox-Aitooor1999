--!strict
-- Pure VipChat rank/prestige tag resolver: no Roblox APIs, deterministic, unit-tested.

local TagConfig = require("./TagConfig")
local TagResolver = require("./TagResolver")
local TagTypes = require("./TagTypes")

local Tags = {}

export type Tag = TagTypes.Tag
export type Tier = TagTypes.Tier
export type Config = TagTypes.Config

Tags.DEFAULT_COUNTER = TagTypes.DEFAULT_COUNTER
Tags.DEFAULT_TIERS = TagTypes.DEFAULT_TIERS
Tags.resolveConfig = TagConfig.resolveConfig
Tags.resolve = TagResolver.resolve

return Tags
