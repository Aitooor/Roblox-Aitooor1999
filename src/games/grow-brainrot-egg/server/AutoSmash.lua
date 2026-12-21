--!strict
-- Free proximity auto-smash for ALL players (super_magnet owners swing 1.35x faster).

local Players = game:GetService("Players")

local MeteorDamage = require(script.Parent.MeteorDamage)
local MeteorSpawner = require(script.Parent.MeteorSpawner)
local PlayerState = require(script.Parent.PlayerState)

local AutoSmash = {}

function AutoSmash.start(remotes: { [string]: RemoteEvent })
    task.spawn(function()
        while true do
            task.wait(0.55)
            for _, player in ipairs(Players:GetPlayers()) do
                local p = PlayerState.peek(player)
                local char = player.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
                if p and hrp then
                    local target = MeteorSpawner.findNearest(hrp.Position, 16)
                    if target then
                        local _, dmg = MeteorDamage.toolAndDmg(p)
                        if p.ownedPasses.super_magnet then
                            dmg = math.floor(dmg * 1.35)
                        end
                        MeteorSpawner.damageAny(player, p, target, dmg, remotes)
                    end
                end
            end
        end
    end)
end

return AutoSmash
