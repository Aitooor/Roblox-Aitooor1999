--!strict
-- PartyRoyale client host: boots the framework with this game's manifest.

local PlayersService = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = require(ReplicatedStorage.Games.PartyRoyale.Game)
local Runner = require(PlayersService.LocalPlayer.PlayerScripts.Framework.Platform.Runner)

Runner.startClient(Game)
