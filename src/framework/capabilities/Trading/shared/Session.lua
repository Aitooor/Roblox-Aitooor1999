--!strict
-- Pure 2-player coin trade state machine. No Roblox API.

local Lifecycle = require("./Lifecycle")
local Settlement = require("./Settlement")
local Types = require("./Types")

local Session = {}

export type Status = Types.Status
export type State = Types.State
export type ExecuteResult = Types.ExecuteResult

Session.create = Lifecycle.create
Session.setOffer = Lifecycle.setOffer
Session.confirm = Lifecycle.confirm
Session.cancel = Lifecycle.cancel
Session.canExecute = Settlement.canExecute
Session.execute = Settlement.execute

return Session
