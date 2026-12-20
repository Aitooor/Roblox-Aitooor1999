--!strict
-- EscapaPuebloTest client host: boots GameFramework capabilities and client interface.

local PlayersService = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = require(ReplicatedStorage.Games.EscapaPuebloTest.Game)
local Runner = require(PlayersService.LocalPlayer.PlayerScripts.Framework.Platform.Runner)
local Interface = require(script.Parent.Interface)

local runtime = Runner.startClient(Game)
local feedback = require(ReplicatedStorage.Games.EscapaPuebloTest.CoinFeedback)
feedback(PlayersService.LocalPlayer, runtime.apis.FloatingText)
Interface.start(runtime.apis)
