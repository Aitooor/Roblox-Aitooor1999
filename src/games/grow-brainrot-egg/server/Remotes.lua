--!strict
-- Creates and exposes RemoteEvents for GrowBrainrotEgg.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = {}

local NAMES = {
    "HitMeteor",
    "BuyTool",
    "BuyEgg",
    "HatchEgg",
    "Hatched",
    "PetOptions",
    "DoRebirth",
    "ConfirmAction",
    "EquipAvatar",
    "BuyAvatar",
    "SpinWheel",
    "ClaimPlaytime",
    "ClaimSeason",
    "DailyReward",
    "RedeemCode",
    "BuyRobuxItem",
    "StateSync",
    "StatePulse",
    "BossSync",
    "ClimateSync",
    "HitVfx",
    "RobuxPrompt",
    "ToastMsg",
    "ClaimMilestone",
    "TeleportPlot",
    "TradeAction",
    "FuseCreature",
    "ClaimQuest",
    "SendGift",
    "ClaimMastery",
    "ManagePets",
    "RollEnchant",
    "FeedGiantEgg",
    "ToggleAutoSmash",
    "SetLanguage",
}

function Remotes.get(): { [string]: RemoteEvent }
    local folder = ReplicatedStorage:FindFirstChild("GrowBrainrotRemotes")
    if not folder then
        folder = Instance.new("Folder")
        folder.Name = "GrowBrainrotRemotes"
        folder.Parent = ReplicatedStorage
    end
    local map: { [string]: RemoteEvent } = {}
    for _, name in ipairs(NAMES) do
        local ev = folder:FindFirstChild(name)
        if not ev then
            ev = Instance.new("RemoteEvent")
            ev.Name = name
            ev.Parent = folder
        end
        map[name] = ev :: RemoteEvent
    end
    return map
end

return Remotes
