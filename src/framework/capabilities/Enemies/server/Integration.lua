--!strict
-- Wires Enemies signals to Economy and Progress capabilities.

local PlayersService = game:GetService("Players")

local Integration = {}

function Integration.wire(ctx: any, api: any)
    local economy = ctx.get("Economy")
    local progress = ctx.get("Progress")

    api.lootCollected:connect(function(collector: Player?, reward: number)
        if collector and economy and reward > 0 then
            economy.add(collector, reward, "loot_orb")
        end
    end)

    api.killed:connect(function(attacker: Player?, _reward: number)
        if attacker and progress then
            progress.add(attacker, "enemies_killed", 1)
        end
    end)

    api.waveCleared:connect(function(attacker: Player?, _wave: number)
        if progress then
            if attacker then
                progress.add(attacker, "waves_cleared", 1)
            else
                for _, player in ipairs(PlayersService:GetPlayers()) do
                    progress.add(player, "waves_cleared", 1)
                end
            end
        end
    end)
end

return Integration
