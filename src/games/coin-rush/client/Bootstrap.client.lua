--!strict
-- CoinRush client host: boots the framework with this game's manifest, and tells a player who has
-- just landed what the game is. A game that explains nothing is a game nobody plays: two lines, one
-- for what to do and one for where to spend what you earn.

local PlayersService = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = require(ReplicatedStorage.Games.CoinRush.Game)
local Runner = require(PlayersService.LocalPlayer.PlayerScripts.Framework.Platform.Runner)

local runner = Runner.startClient(Game)

task.defer(function()
    local feedback = runner.apis.Feedback
    if not feedback then
        return
    end
    feedback.notify("Grab as many coins as you can before the clock runs out — the arena resets every round.")
    feedback.notify("Move with WASD, jump with Space. Your MENU is the button at the bottom left.")
end)
