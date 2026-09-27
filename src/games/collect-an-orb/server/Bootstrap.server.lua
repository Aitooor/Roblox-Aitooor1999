--!strict
-- CollectAnOrb server host: boots the framework with this game's manifest.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Game = require(ReplicatedStorage.Games.CollectAnOrb.Game)
local Runner = require(ServerScriptService.Framework.Platform.Runner)

Runner.startServer(Game)
