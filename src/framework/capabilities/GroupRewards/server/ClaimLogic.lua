--!strict
-- Validates and pays group chest / like milestone claims (in-memory per-player state).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Rewards = require(ReplicatedStorage.Framework.Capability.GroupRewards.Rewards)

local ClaimLogic = {}

function ClaimLogic.isMember(player: Player, groupId: number): boolean
    if groupId == 0 then
        return true
    end
    local ok, result = pcall(function()
        return player:IsInGroup(groupId)
    end)
    return ok and result == true
end

function ClaimLogic.new(config: any, economy: any, getLikes: () -> number, onClaimed: (Player, string, number) -> ())
    local lastChest: { [Player]: number } = {}
    local claimedBy: { [Player]: { [string]: boolean } } = {}

    local function claimedFor(player: Player): { [string]: boolean }
        local map = claimedBy[player] or {}
        claimedBy[player] = map
        return map
    end

    local logic = {}

    function logic.snapshot(player: Player): any
        return Rewards.snapshot(
            config,
            ClaimLogic.isMember(player, config.GroupId),
            lastChest[player],
            os.time(),
            getLikes(),
            claimedFor(player)
        )
    end

    function logic.claim(player: Player, id: any): (boolean, string?, number)
        if type(id) ~= "string" then
            return false, "invalid id", 0
        end
        local coins = 0
        if id == "chest" then
            local ok, reason = Rewards.canClaimGroupChest(
                config,
                ClaimLogic.isMember(player, config.GroupId),
                lastChest[player],
                os.time()
            )
            if not ok then
                return false, reason, 0
            end
            lastChest[player] = os.time()
            coins = config.GroupChestCoins
        else
            local found: any = nil
            for _, m in ipairs(config.LikeMilestones) do
                if m.Id == id then
                    found = m
                end
            end
            if not found then
                return false, "unknown reward", 0
            end
            local ok, reason = Rewards.canClaimMilestone(found, getLikes(), claimedFor(player))
            if not ok then
                return false, reason, 0
            end
            claimedFor(player)[id] = true
            coins = found.RewardCoins
        end
        economy.add(player, coins, "group_reward")
        onClaimed(player, id, coins)
        return true, nil, coins
    end

    function logic.remove(player: Player)
        lastChest[player] = nil
        claimedBy[player] = nil
    end

    return logic
end

return ClaimLogic
