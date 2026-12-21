--!strict
-- GrowBrainrotEgg client host: boots the framework and initializes Arcade Purple UI.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = require(ReplicatedStorage.Games.GrowBrainrotEgg.Game)
local Runner = require(script.Parent.Parent.Parent.Framework.Platform.Runner)
local BossVictoryVfx = require(script.Parent.BossVictoryVfx)
local ChestTimers = require(script.Parent.ChestTimers)
local CoinOrbs = require(script.Parent.CoinOrbs)
local GuideBeam = require(script.Parent.GuideBeam)
local HitFeedback = require(script.Parent.HitFeedback)
local HudController = require(script.Parent.HudController)
local ModalPanels = require(script.Parent.ModalPanels)
local PetFollowCombat = require(script.Parent.PetFollowCombat)
local PlazaLocalizer = require(script.Parent.PlazaLocalizer)
local PromptOpener = require(script.Parent.PromptOpener)
local SkyMeteors = require(script.Parent.SkyMeteors)
local ToolVisual = require(script.Parent.ToolVisual)
local TradePanel = require(script.Parent.TradePanel)
local TutorialFlow = require(script.Parent.TutorialFlow)
local WheelSpinVfx = require(script.Parent.WheelSpinVfx)

local booted = Runner.startClient(Game)
local feedback = booted.apis and booted.apis.Feedback

local folder = ReplicatedStorage:WaitForChild("GrowBrainrotRemotes")
local remotes: { [string]: RemoteEvent } = {}
local REMOTE_NAMES = string.split(
    "HitMeteor BuyTool BuyEgg HatchEgg Hatched PetOptions DoRebirth EquipAvatar BuyAvatar SpinWheel "
        .. "ClaimPlaytime ClaimSeason DailyReward RedeemCode BuyRobuxItem StateSync BossSync ClimateSync "
        .. "HitVfx RobuxPrompt ToastMsg ClaimMilestone TeleportPlot TradeAction FuseCreature ClaimQuest SendGift ClaimMastery ManagePets RollEnchant",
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
end)
modals = ModalPanels.build(hud.gui, remotes)
if booted.apis and booted.apis.Audio then
    require(script.Parent.EggAudio)(hud.gui, remotes, booted.apis.Audio)
end
task.spawn(require(script.Parent.PlazaShowcase))
PromptOpener.start(modals.open)

local function notify(text: string)
    if feedback and type(feedback.notify) == "function" then
        feedback.notify(text, "info")
    end
end

TradePanel.bind(remotes.TradeAction, modals.refresh, notify)
remotes.StateSync.OnClientEvent:Connect(function(state: any)
    hud.setState(state)
    modals.updateState(state)
    GuideBeam.updateState(state)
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
    if type(climate) == "table" and climate.id ~= "clear" then
        local pack = require(ReplicatedStorage.Games.GrowBrainrotEgg.LocalePack)
        local locale = game:GetService("LocalizationService").RobloxLocaleId
        notify((if climate.featured then "★ " else "") .. pack.t(locale, climate.nameKey) .. " ×" .. climate.mult)
    end
end)

require(script.Parent.HatchReveal)(hud.gui, remotes.Hatched)
require(script.Parent.PetMotion)()
HitFeedback.start(remotes, hud.gui)
WheelSpinVfx.start(remotes)
SkyMeteors.start()
BossVictoryVfx.start(remotes)
ChestTimers.start(remotes)
CoinOrbs.start(remotes)
ToolVisual.start(remotes)
PetFollowCombat.start(remotes)
PlazaLocalizer.start()
GuideBeam.start()
TutorialFlow.start(hud.gui)
