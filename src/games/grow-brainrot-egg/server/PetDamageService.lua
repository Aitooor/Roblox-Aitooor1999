--!strict
-- Server-authoritative periodic bonus payout from equipped Brainrot pets assisting in combat.

local Players = game:GetService("Players")

local PlayerState = require(script.Parent.PlayerState)
local RebirthZones = require(game:GetService("ReplicatedStorage").Games.GrowBrainrotEgg.RebirthZones)

local PetDamageService = {}
local started = false

function PetDamageService.start()
    if started then
        return
    end
    started = true
    task.spawn(function()
        while true do
            task.wait(2.5)
            for _, plr in ipairs(Players:GetPlayers()) do
                local p = PlayerState.peek(plr)
                if p and #p.creatures > 0 then
                    local bonus = math.min(12, #p.creatures) * 3 * RebirthZones.multiplierFor(p.rebirths)
                    PlayerState.addCoins(plr, bonus)
                end
            end
        end
    end)
end

return PetDamageService
