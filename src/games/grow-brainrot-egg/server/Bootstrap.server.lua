--!strict
-- GrowBrainrotEgg server host: boots the framework and wires game systems.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Game = require(ReplicatedStorage.Games.GrowBrainrotEgg.Game)
local Runner = require(ServerScriptService.Framework.Platform.Runner)
local MeteorSpawner = require(script.Parent.MeteorSpawner)
local PlayerState = require(script.Parent.PlayerState)
local PlazaBoss = require(script.Parent.PlazaBoss)
local PlotBuilder = require(script.Parent.PlotBuilder)
local Remotes = require(script.Parent.Remotes)
local ShopIncubator = require(script.Parent.ShopIncubator)

local booted = Runner.startServer(Game)
local remotes = Remotes.get()
local bossCenter = PlotBuilder.build()

local announceFn: ((string, string, string) -> ())? = nil
local ga = booted.apis and booted.apis.GlobalAnnounce
if ga and type(ga.broadcast) == "function" then
    announceFn = function(tier: string, title: string, msg: string)
        ga.broadcast(tier, title, msg, nil)
    end
end

PlayerState.start(remotes)
ShopIncubator.start(remotes)
MeteorSpawner.start(remotes, function(player: Player, dmg: number)
    PlazaBoss.onHit(player, dmg, remotes, MeteorSpawner.clearBoss, announceFn)
end)
PlazaBoss.startLoop(bossCenter, remotes, MeteorSpawner.registerBoss)
