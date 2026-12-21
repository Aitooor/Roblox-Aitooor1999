--!strict
-- Periodic auto-smash loop for super_magnet pass owners standing on their plot.

local Players = game:GetService("Players")

local MeteorDamage = require(script.Parent.MeteorDamage)
local MeteorSpawner = require(script.Parent.MeteorSpawner)
local PlayerState = require(script.Parent.PlayerState)
local PlotBuilder = require(script.Parent.PlotBuilder)

local AutoSmash = {}

function AutoSmash.start(remotes: { [string]: RemoteEvent })
    task.spawn(function()
        while true do
            task.wait(0.9)
            for _, player in ipairs(Players:GetPlayers()) do
                local p = PlayerState.peek(player)
                local char = player.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
                local plot = if p
                        and p.autoSmash
                        and p.ownedPasses.super_magnet
                    then PlotBuilder.assign(player)
                    else nil
                if p and hrp and plot and (hrp.Position - plot.origin).Magnitude <= 30 then
                    local part = MeteorSpawner.findPlotMeteor(plot)
                    if part then
                        local _, dmg = MeteorDamage.toolAndDmg(p)
                        MeteorSpawner.damagePlot(player, p, part, dmg, remotes)
                    end
                end
            end
        end
    end)
end

return AutoSmash
