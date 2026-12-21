--!strict
-- GrowBrainrotEgg client host: boots the framework and initializes Arcade Purple UI.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = require(ReplicatedStorage.Games.GrowBrainrotEgg.Game)
local Runner = require(script.Parent.Parent.Parent.Framework.Platform.Runner)
local HitFeedback = require(script.Parent.HitFeedback)
local HudController = require(script.Parent.HudController)
local ModalPanels = require(script.Parent.ModalPanels)
local TutorialFlow = require(script.Parent.TutorialFlow)

Runner.startClient(Game)

local folder = ReplicatedStorage:WaitForChild("GrowBrainrotRemotes")
local remotes: { [string]: RemoteEvent } = {}
for _, name in ipairs({
    "HitMeteor",
    "BuyTool",
    "BuyEgg",
    "HatchEgg",
    "DoRebirth",
    "StateSync",
    "BossSync",
    "HitVfx",
    "RobuxPrompt",
}) do
    remotes[name] = folder:WaitForChild(name) :: RemoteEvent
end

local modals: any = nil
local hud = HudController.build(function(tab: string)
    if modals then
        modals.open(tab)
    end
end)
modals = ModalPanels.build(hud.gui, remotes)

remotes.StateSync.OnClientEvent:Connect(function(state: any)
    hud.setState(state)
    modals.updateState(state)
end)
remotes.BossSync.OnClientEvent:Connect(function(boss: any)
    hud.setBoss(boss)
end)
remotes.RobuxPrompt.OnClientEvent:Connect(function(offer: any)
    modals.showRobux(offer)
end)

HitFeedback.start(remotes)
TutorialFlow.start(hud.gui)
