--!strict
-- OrbRush client host: boots the framework with this game's manifest, and tells a player who has
-- just landed what the game is. A game that explains nothing is a game nobody plays: two lines, one
-- for what to do and one for where to spend what you earn.

local PlayersService = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = require(ReplicatedStorage.Games.OrbRush.Game)
local Runner = require(PlayersService.LocalPlayer.PlayerScripts.Framework.Platform.Runner)

local runner = Runner.startClient(Game)

task.defer(function()
    local feedback = runner.apis.Feedback
    if not feedback then
        return
    end
    feedback.notify("Run into the glowing orbs to collect them. Coins buy speed and magnet upgrades.")
    feedback.notify("Move with WASD, jump with Space. Your MENU is the button at the bottom left.")
end)
