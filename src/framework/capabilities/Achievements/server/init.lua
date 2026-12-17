--!strict
-- Achievements (server): watches Progress in Start, awards Roblox badges and
-- optional coin rewards via Economy, persists unlocks via Persistence.markReward.

local BadgeService = game:GetService("BadgeService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Framework.Capability.Achievements.Catalog)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)

local Achievements = { Id = "Achievements" }
local DEFINITION = { Folder = "Achievements", Events = { "State", "Unlocked" }, Functions = {} }

function Achievements.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local progress = ctx.get("Progress")
    local rules = Catalog.normalise(ctx.Config)
    local unlockedSignal = Signal.new()

    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local unlockedEvent = remotes.Unlocked :: RemoteEvent

    local sent: { [Player]: string } = {}
    local economy: any = nil

    local function buildPayload(player: Player): (string, { [string]: any })
        local counts: { [string]: number } = {}
        local unlockedMap: { [string]: boolean } = {}
        for _, rule in ipairs(rules) do
            if counts[rule.Counter] == nil then
                counts[rule.Counter] = progress.get(player, rule.Counter)
            end
            if persistence.hasReward(player, Catalog.rewardKey(rule)) then
                unlockedMap[rule.Id] = true
            end
        end

        local rows = Catalog.snapshot(rules, counts, unlockedMap)
        local parts: { string } = {}
        for _, row in ipairs(rows) do
            table.insert(parts, `{row.Id}={row.Progress}/{row.Target}:{tostring(row.Unlocked)}`)
        end
        return table.concat(parts, ","), { Achievements = rows }
    end

    local function push(player: Player)
        local signature, payload = buildPayload(player)
        if sent[player] == signature then
            return
        end
        sent[player] = signature
        stateEvent:FireClient(player, payload)
    end

    local function evaluate(player: Player)
        for _, rule in ipairs(rules) do
            local key = Catalog.rewardKey(rule)
            if not persistence.hasReward(player, key) then
                local count = progress.get(player, rule.Counter)
                if Catalog.isUnlocked(rule, count) then
                    persistence.markReward(player, key)
                    if rule.RewardCoins and rule.RewardCoins > 0 and economy and type(economy.add) == "function" then
                        economy.add(player, rule.RewardCoins, key)
                    end
                    if rule.BadgeId and rule.BadgeId > 0 then
                        local badgeId = rule.BadgeId
                        pcall(function()
                            BadgeService:AwardBadge(player.UserId, badgeId)
                        end)
                    end
                    unlockedSignal:fire(player, rule)
                    unlockedEvent:FireClient(player, {
                        Id = rule.Id,
                        Title = rule.Title,
                        RewardCoins = rule.RewardCoins or 0,
                    })
                end
            end
        end
        push(player)
    end

    Players.PlayerRemoving:Connect(function(player: Player)
        sent[player] = nil
    end)

    return {
        rules = rules,
        unlocked = unlockedSignal,
        evaluate = evaluate,
        push = push,
        setEconomy = function(api: any)
            economy = api
        end,
        persistence = persistence,
        progress = progress,
    }
end

function Achievements.Start(ctx: any, api: any)
    local economy = ctx.get("Economy")
    if economy then
        api.setEconomy(economy)
    end

    api.persistence.loaded:connect(function(player: Player)
        api.evaluate(player)
    end)

    api.progress.changed:connect(function(player: Player)
        api.evaluate(player)
    end)

    for _, player in ipairs(Players:GetPlayers()) do
        api.evaluate(player)
    end
end

return Achievements
