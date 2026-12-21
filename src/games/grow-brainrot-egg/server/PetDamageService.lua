--!strict
-- Autonomous Brainrot pet combat: pets actively attack the nearest meteor within 32 studs.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RebirthZones = require(ReplicatedStorage.Games.GrowBrainrotEgg.RebirthZones)
local MeteorSpawner = require(script.Parent.MeteorSpawner)
local PlayerState = require(script.Parent.PlayerState)

local PetDamageService = {}
local started = false

local function totalPetCps(creatures: { any }): number
    local sum = 0
    for i = 1, math.min(12, #creatures) do
        local c = creatures[i]
        sum += tonumber(c.cps or c.baseCps) or 2
    end
    return sum
end

function PetDamageService.start(remotes: { [string]: RemoteEvent }?)
    if started then
        return
    end
    started = true
    local rem = remotes or require(script.Parent.Remotes).get()
    task.spawn(function()
        while true do
            task.wait(0.85)
            for _, plr in ipairs(Players:GetPlayers()) do
                local p = PlayerState.peek(plr)
                local char = plr.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
                if p and hrp and #p.creatures > 0 then
                    local target = MeteorSpawner.findNearest(hrp.Position, 32)
                    if target then
                        local mult = RebirthZones.multiplierFor(p.rebirths)
                        local petDmg = math.max(4, math.floor(totalPetCps(p.creatures) * 0.45 * mult))
                        MeteorSpawner.damageAny(plr, p, target, petDmg, rem)
                    end
                end
            end
        end
    end)
end

return PetDamageService
