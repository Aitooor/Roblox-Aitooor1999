--!strict
local Players = game:GetService("Players")
local studio = game:GetService("RunService"):IsStudio()

return function(profiles: any, state: any, newProfile: any, storage: any)
    local closing = 0
    local remainder: { [Player]: number } = {}
    local accrue = require(game.ReplicatedStorage.Games.GrowBrainrotEgg.IncomeRate)
    local friends = require(script.Parent.FriendBoostService)
    local function leave(player: Player)
        local profile = profiles[player]
        if not profile then
            return
        end
        profiles[player] = nil
        remainder[player] = nil
        closing += 1
        storage.save(player, profile, true)
        closing -= 1
    end
    local function join(player: Player)
        local p = newProfile()
        if not storage.load(player, p) then
            if not studio then
                player:Kick("Profile unavailable. Please reconnect.")
                return
            end
            warn("Egg Studio session is memory-only")
        end
        if player.Parent ~= Players then
            storage.save(player, p, true)
            return
        end
        profiles[player] = p
        player:SetAttribute("StarterEgg", p.starterEgg)
        local seconds = math.clamp(os.time() - p.lastSeen, 0, 28800)
        state.addCoins(player, math.floor(state.cpsOf(p) * seconds * 0.5))
        p.lastSeen = os.time()
        require(script.Parent.CreatureSpawn).refresh(player, p.creatures)
        state.sync(player)
        task.spawn(function()
            while profiles[player] == p do
                task.wait(60)
                if profiles[player] == p then
                    if not state.save(player) and not studio then
                        player:Kick("Save unavailable. Please reconnect.")
                    end
                end
            end
        end)
    end
    Players.PlayerAdded:Connect(join)
    Players.PlayerRemoving:Connect(leave)
    for _, player in Players:GetPlayers() do
        task.spawn(join, player)
    end
    game:BindToClose(function()
        for player in pairs(profiles) do
            task.spawn(leave, player)
        end
        while closing > 0 do
            task.wait()
        end
    end)
    task.spawn(function()
        while true do
            local elapsed = task.wait(1)
            for player, p in pairs(profiles) do
                local cps = state.cpsOf(p, friends.count(player))
                local coins, carry = accrue(cps, elapsed, remainder[player] or 0)
                remainder[player] = carry
                state.addCoins(player, coins)
                state.pulse(player, cps)
            end
        end
    end)
end
