--!strict
-- GrowBrainrotEgg client host: boots the framework and Arcade Purple UI.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = require(ReplicatedStorage.Games.GrowBrainrotEgg.Game)
local Runner = require(script.Parent.Parent.Parent.Framework.Platform.Runner)
local ClientSubsystems = require(script.Parent.ClientSubsystems)
local GuideBeam = require(script.Parent.GuideBeam)
local HudController = require(script.Parent.HudController)
local ModalPanels = require(script.Parent.ModalPanels)
local PromptOpener = require(script.Parent.PromptOpener)
local PetFollowCombat = require(script.Parent.PetFollowCombat)
local TradePanel = require(script.Parent.TradePanel)

local booted = Runner.startClient(Game)
local folder = ReplicatedStorage:WaitForChild("GrowBrainrotRemotes")
local remotes: { [string]: RemoteEvent } = {}
local REMOTE_NAMES = string.split(
    "HitMeteor BuyTool BuyEgg HatchEgg Hatched PetOptions ConfirmAction DoRebirth EquipAvatar BuyAvatar SpinWheel "
        .. "ClaimPlaytime ClaimSeason DailyReward RedeemCode BuyRobuxItem StateSync StatePulse BossSync ClimateSync "
        .. "HitVfx RobuxPrompt ToastMsg ClaimMilestone TeleportPlot TradeAction FuseCreature ClaimQuest SendGift ClaimMastery ManagePets RollEnchant FeedGiantEgg ToggleAutoSmash",
    " "
)
for _, name in ipairs(REMOTE_NAMES) do
    remotes[name] = folder:WaitForChild(name) :: RemoteEvent
end

local modals: any = nil
local hud = HudController.build(function(tab: string)
    if modals then
        modals.open(tab)
    end
end, function(dest: string)
    remotes.TeleportPlot:FireServer(dest)
end, function()
    remotes.ToggleAutoSmash:FireServer()
end)
modals = ModalPanels.build(hud.gui, remotes)
require(script.Parent.ConfirmDialog)(hud.gui, remotes.ConfirmAction)
require(script.Parent.GiantFeedPicker)(hud.gui, remotes.FeedGiantEgg)
require(script.Parent.PatternView)(hud.gui)

if booted.apis and booted.apis.Audio then
    require(script.Parent.EggAudio)(hud.gui, remotes, booted.apis.Audio)
end
PromptOpener.start(modals.open)
if game:GetService("RunService"):IsStudio() then
    hud.gui:GetAttributeChangedSignal("TestOpenTab"):Connect(function()
        local tab = hud.gui:GetAttribute("TestOpenTab")
        if type(tab) == "string" and tab ~= "" then
            if tab == "close" then
                modals.close()
            else
                modals.open(tab)
            end
        end
    end)
end

local function notify(text: string)
    require(script.Parent.TutorialFlow).notify(hud.gui, text)
end

TradePanel.bind(remotes.TradeAction, modals.refresh, notify)
-- Start pets, tool visuals, and listeners before initial StateSync arrives.
ClientSubsystems(hud.gui, remotes)
require(script.Parent.HudVisibility)(hud.gui)
require(script.Parent.ZoneEffects)(hud.gui)

remotes.StateSync.OnClientEvent:Connect(function(state: any)
    hud.setState(state)
    modals.updateState(state)
    GuideBeam.updateState(state)
    PetFollowCombat.sync(state)
end)
remotes.StatePulse.OnClientEvent:Connect(function(state: any)
    hud.setPulse(state)
    modals.setBalance(state.coins or 0)
end)
remotes.BossSync.OnClientEvent:Connect(function(boss: any)
    hud.setBoss(boss)
end)
remotes.RobuxPrompt.OnClientEvent:Connect(function(offer: any)
    modals.showRobux(offer)
end)
remotes.ToastMsg.OnClientEvent:Connect(function(msg: any)
    if type(msg) == "string" then
        notify(msg)
    end
end)
remotes.ClimateSync.OnClientEvent:Connect(function(climate: any)
    hud.setClimate(climate)
end)
