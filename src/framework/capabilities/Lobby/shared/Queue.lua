--!strict
-- Pure Lobby ready-up queue model: no Roblox APIs, deterministic, unit-tested.

local QueueConfig = require("./QueueConfig")
local QueueState = require("./QueueState")

export type Config = QueueConfig.Config
export type State = QueueState.State

local Queue = {}

Queue.resolve = QueueConfig.resolve
Queue.new = QueueState.new
Queue.addPlayer = QueueState.addPlayer
Queue.removePlayer = QueueState.removePlayer
Queue.setReady = QueueState.setReady
Queue.counts = QueueState.counts
Queue.canStart = QueueState.canStart

return Queue
