--!strict
local PlayerTypes = require(script.Parent.PlayerTypes)
return function(): PlayerTypes.Profile
    local now = os.time()
    return {
        ledger = { receipts = {}, usosPendientes = {} },
        megaUntil = 0,
        coins = 75,
        essences = {},
        ownedTools = { wooden_bat = true },
        equippedTool = "wooden_bat",
        eggs = { meteor_egg = 1 },
        autoSell = false,
        autoSmash = false,
        creatures = {},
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
    }
end
