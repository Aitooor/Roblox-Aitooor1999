--!strict
-- Builds the client StateSync snapshot from a server PlayerTypes.Profile.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Daily = require(ReplicatedStorage.Games.GrowBrainrotEgg.Daily)
local FusionRules = require(ReplicatedStorage.Games.GrowBrainrotEgg.FusionRules)
local GiantEggRules = require(ReplicatedStorage.Games.GrowBrainrotEgg.GiantEggRules)
local MasteryCatalog = require(ReplicatedStorage.Games.GrowBrainrotEgg.MasteryCatalog)
local MeteorMath = require(ReplicatedStorage.Games.GrowBrainrotEgg.MeteorMath)
local Quests = require(ReplicatedStorage.Games.GrowBrainrotEgg.Quests)
local PlayerTypes = require(script.Parent.PlayerTypes)
local flags = require(script.Parent.ProfileFlags)

local function sliceCreatures(list: { PlayerTypes.CreatureEntry }): { PlayerTypes.CreatureEntry }
    local out: { PlayerTypes.CreatureEntry } = {}
    for i = 1, math.min(12, #list) do
        table.insert(out, list[i])
    end
    return out
end

return function(p: PlayerTypes.Profile, cps: number, luck: number): { [string]: any }
    local now = os.time()
    return {
        coins = p.coins,
        fallbackUses = p.fallbackUses or 0,
        starterEgg = p.starterEgg,
        challengeDone = p.challengeDone,
        journeyProgress = p.journeyProgress or 0,
        journeyAlt = p.journeyAlt or 0,
        unlockedZones = p.unlockedZones,
        cps = cps,
        luck = luck,
        essences = p.essences,
        ownedTools = p.ownedTools,
        equippedTool = p.equippedTool,
        eggs = p.eggs,
        creatureCount = #p.creatures,
        creatures = sliceCreatures(p.creatures),
        petStacks = require(ReplicatedStorage.Games.GrowBrainrotEgg.PetSort).stacks(p.creatures),
        autoSell = p.autoSell,
        autoSmash = p.autoSmash,
        collection = p.collection,
        claimedMilestones = p.claimedMilestones,
        rebirths = p.rebirths,
        rebirthCost = MeteorMath.rebirthCost(p.rebirths),
        ownedAvatars = flags(p.ownedAvatars),
        equippedAvatar = p.equippedAvatar,
        ownedPasses = p.ownedPasses,
        claimedPlaytime = flags(p.claimedPlaytime),
        freeSpins = p.freeSpins,
        spinCooldown = math.max(0, 900 - (now - p.lastSpin)),
        playSec = math.max(0, now - p.joinTime),
        daily = Daily.status(p, now),
        passXp = p.passXp,
        seasonClaims = p.seasonClaims,
        passPremium = p.passPremium,
        luckBoostLeft = math.max(0, p.luckBoostUntil - now),
        coinBoostLeft = math.max(0, math.max(p.megaUntil, p.coinBoostUntil) - now),
        fuseStacks = FusionRules.groupStacks(p.creatures),
        quests = Quests.summary(p, now),
        mastery = MasteryCatalog.summary(p),
        chestClaims = p.chestClaims,
        toolEnchant = p.toolEnchant,
        language = p.language,
        giantEgg = (function()
            local lv = p.giantEggLevel or 1
            local en = GiantEggRules.total(GiantEggRules.reserve(p))
            local goal = GiantEggRules.energyGoal(lv)
            local stage = GiantEggRules.stageFor(en, goal)
            return { energy = en, goal = goal, stage = stage, level = lv, mutation = p.giantEggMutation or "normal" }
        end)(),
    }
end
