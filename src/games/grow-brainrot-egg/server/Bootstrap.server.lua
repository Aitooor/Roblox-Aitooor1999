--!strict
-- GrowBrainrotEgg server host: boots the framework and wires all game systems.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Game = require(ReplicatedStorage.Games.GrowBrainrotEgg.Game)
local Runner = require(ServerScriptService.Framework.Platform.Runner)
local AvatarService = require(script.Parent.AvatarService)
local AutoSmash = require(script.Parent.AutoSmash)
local ChestService = require(script.Parent.ChestService)
local EnchantService = require(script.Parent.EnchantService)
local FloorPads = require(script.Parent.FloorPads)
local FriendBoostService = require(script.Parent.FriendBoostService)
local FunnelTracker = require(script.Parent.FunnelTracker)
local FusionService = require(script.Parent.FusionService)
local GiftService = require(script.Parent.GiftService)
local MasteryService = require(script.Parent.MasteryService)
local MeteorShower = require(script.Parent.MeteorShower)
local MeteorSpawner = require(script.Parent.MeteorSpawner)
local MilestoneService = require(script.Parent.MilestoneService)
local PetDamageService = require(script.Parent.PetDamageService)
local PetManager = require(script.Parent.PetManager)
local PlayerState = require(script.Parent.PlayerState)
local PlazaBoss = require(script.Parent.PlazaBoss)
local PlotBuilder = require(script.Parent.PlotBuilder)
local PlotTeleport = require(script.Parent.PlotTeleport)
local QuestService = require(script.Parent.QuestService)
local Remotes = require(script.Parent.Remotes)
local RetentionEvents = require(script.Parent.RetentionEvents)
local ShopIncubator = require(script.Parent.ShopIncubator)
local StoreService = require(script.Parent.StoreService)
local TradeService = require(script.Parent.TradeService)

local bossCenter = PlotBuilder.build()
local bw = workspace:FindFirstChild("BrainrotWorld")
if bw and bw:IsA("Folder") then
    if not workspace:FindFirstChild("PhysicalMap") then
        require(script.Parent.PlazaDecor).build(bw)
    else
        require(script.Parent.PlazaAvatarShowcase).build(bw)
        require(script.Parent.PlazaNpcs).build(bw)
    end
end
require(ServerScriptService.Framework.Capability.Emotes).gameStore = require(script.Parent.EmoteStore)
local booted = Runner.startServer(Game)
local remotes = Remotes.get()

local announceFn: ((string, string, string) -> ())? = nil
local ga = booted.apis and booted.apis.GlobalAnnounce
if ga and type(ga.broadcast) == "function" then
    announceFn = function(tier: string, title: string, msg: string)
        ga.broadcast(tier, title, msg, nil)
    end
end

PlayerState.start(remotes)
FunnelTracker.start()
FriendBoostService.start()
ChestService.start(bossCenter, remotes)
FloorPads.start(bossCenter, remotes)
require(script.Parent.ZoneGates).start(remotes)
require(script.Parent.PlotCoinPiles).start(remotes)
require(script.Parent.PlotGiantEgg).start(remotes, announceFn)
EnchantService.start(remotes, announceFn)
ShopIncubator.start(remotes)
MilestoneService.start(remotes)
QuestService.start(remotes)
MasteryService.start(remotes, announceFn)
PetManager.start(remotes)
PetDamageService.start(remotes)
FusionService.start(remotes, announceFn)
GiftService.start(remotes, announceFn)
local triggerShower = MeteorShower.start(bossCenter, remotes, announceFn)
PlotTeleport.start(remotes)
TradeService.start(remotes)
AvatarService.start(remotes, booted.apis and booted.apis.MorphR15)
StoreService.start(remotes, function()
    PlazaBoss.spawn(bossCenter, remotes, MeteorSpawner.registerBoss)
end, announceFn, triggerShower)
RetentionEvents.start(remotes)
MeteorSpawner.start(remotes, function(player: Player, dmg: number)
    PlazaBoss.onHit(player, dmg, remotes, MeteorSpawner.clearBoss, announceFn)
end)
AutoSmash.start(remotes)
PlazaBoss.startLoop(bossCenter, remotes, MeteorSpawner.registerBoss)
