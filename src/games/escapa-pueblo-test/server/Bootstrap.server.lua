--!strict
-- EscapaPuebloTest server host: boots GameFramework capabilities and game round loop.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Game = require(ReplicatedStorage.Games.EscapaPuebloTest.Game)
local Version = require(ReplicatedStorage.Games.EscapaPuebloTest.Version)
local Runner = require(ServerScriptService.Framework.Platform.Runner)
local Round = require(script.Parent.Round)

ReplicatedStorage:SetAttribute("GameVersion", Version.full(game.PlaceVersion))

local runtime = Runner.startServer(Game)
Round.start(runtime.apis)
