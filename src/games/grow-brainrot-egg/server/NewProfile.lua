--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Brainrots = require(ReplicatedStorage.Games.GrowBrainrotEgg.Brainrots)
local PlayerTypes = require(script.Parent.PlayerTypes)
return function(): PlayerTypes.Profile
    local now = os.time()
    local starter = Brainrots.list()[1]
    return {
        ledger = { receipts = {}, usosPendientes = {} },
        megaUntil = 0,
        coins = 75,
        essences = {},
        ownedTools = { wooden_bat = true },
        equippedTool = "wooden_bat",
        eggs = { meteor_egg = 1 },
        autoSell = false,
        autoSmash = true,
        creatures = {
            {
                uid = "starter_1",
                creatureId = starter.id,
                mutationId = "normal",
                cps = starter.baseCps or 1,
                level = 1,
            },
        },
        collection = {},
        claimedMilestones = {},
        rebirths = 0,
        totalEarned = 0,
        lastSeen = now,
        lastHit = 0,
        ownedAvatars = { [1] = true },
        equippedAvatar = 1,
        ownedPasses = {},
        claimedPlaytime = {},
        lastSpin = now,
        freeSpins = 1,
        dailyIndex = 0,
        dailyDay = -1,
        codes = {},
        vipDay = -1,
        seasonClaims = {},
        passXp = 0,
        passPremium = false,
        joinTime = now,
        luckBoostUntil = 0,
        coinBoostUntil = 0,
        questDay = -1,
        questProgress = {},
        claimedQuests = {},
        claimedMastery = {},
        chestClaims = {},
        toolEnchant = "",
        giantEggEnergy = 0,
        giantEggLevel = 1,
        giantEggMutation = "normal",
    }
end
