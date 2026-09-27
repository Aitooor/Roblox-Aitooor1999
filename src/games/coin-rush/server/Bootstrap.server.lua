--!strict
-- CoinRush server host: boots the framework with this game's manifest.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Game = require(ReplicatedStorage.Games.CoinRush.Game)
local Runner = require(ServerScriptService.Framework.Platform.Runner)

local result = Runner.startServer(Game)

-- The game's own rule, driven by what the framework composed. If a capability the rule
-- needs is missing, that is a boot-time error here, not a surprise mid-round.
local Round = require(script.Parent.Round)
Round.start(result.apis)
