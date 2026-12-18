--!strict
-- Achievements/server/Evaluator: evaluates player progress against achievement
-- rules, persists unlocks, awards coins/badges, and notifies listeners.

local BadgeService = game:GetService("BadgeService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Framework.Capability.Achievements.Catalog)

local Evaluator = {}

export type Dependencies = {
    rules: { any },
    persistence: any,
    progress: any,
    unlockedSignal: any,
    unlockedEvent: RemoteEvent,
    push: (player: Player) -> (),
}

export type Instance = {
    evaluate: (player: Player) -> (),
    setEconomy: (api: any) -> (),
}

local function awardRule(deps: Dependencies, economy: any, player: Player, rule: any, key: string)
    deps.persistence.markReward(player, key)
    if rule.RewardCoins and rule.RewardCoins > 0 and economy and type(economy.add) == "function" then
        economy.add(player, rule.RewardCoins, key)
    end
    if rule.BadgeId and rule.BadgeId > 0 then
        local badgeId = rule.BadgeId
        pcall(function()
            BadgeService:AwardBadge(player.UserId, badgeId)
        end)
    end
    deps.unlockedSignal:fire(player, rule)
    deps.unlockedEvent:FireClient(player, {
        Id = rule.Id,
        Title = rule.Title,
        RewardCoins = rule.RewardCoins or 0,
    })
end

function Evaluator.new(deps: Dependencies): Instance
    local economy: any = nil

    local function setEconomy(api: any)
        economy = api
    end

    local function evaluate(player: Player)
        for _, rule in ipairs(deps.rules) do
            local key = Catalog.rewardKey(rule)
            if not deps.persistence.hasReward(player, key) then
                local count = deps.progress.get(player, rule.Counter)
                if Catalog.isUnlocked(rule, count) then
                    awardRule(deps, economy, player, rule, key)
                end
            end
        end
        deps.push(player)
    end

    return {
        evaluate = evaluate,
        setEconomy = setEconomy,
    }
end

return Evaluator
