--!strict
-- Pure player preferences facade for Settings: no Roblox APIs, deterministic, unit-tested.

local PrefsDefaults = require("./PrefsDefaults")
local PrefsSchema = require("./PrefsSchema")
local PrefsStore = require("./PrefsStore")

export type Key = PrefsSchema.Key
export type State = PrefsSchema.State

local Prefs = {}

Prefs.ORDER = PrefsSchema.ORDER
Prefs.LABELS = PrefsSchema.LABELS
Prefs.CAMERA_MODES = PrefsSchema.CAMERA_MODES

Prefs.isValidKey = PrefsSchema.isValidKey
Prefs.counterKey = PrefsSchema.counterKey
Prefs.nextCameraMode = PrefsSchema.nextCameraMode
Prefs.formatValue = PrefsSchema.formatValue

Prefs.defaults = PrefsDefaults.defaults
Prefs.toggle = PrefsDefaults.toggle

Prefs.toCounterValue = PrefsStore.toCounterValue
Prefs.fromStats = PrefsStore.fromStats

return Prefs
