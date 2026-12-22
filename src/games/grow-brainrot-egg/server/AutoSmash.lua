--!strict
-- Free toggleable proximity auto-smash for ALL players (super_magnet owners hit 1.35x harder).

local Players = game:GetService("Players")

local MeteorDamage = require(script.Parent.MeteorDamage)
local MeteorSpawner = require(script.Parent.MeteorSpawner)
local PlayerState = require(script.Parent.PlayerState)

local LocalePack = require(game:GetService("ReplicatedStorage").Games.GrowBrainrotEgg.LocalePack)
local AutoSmash = {}

function AutoSmash.start(remotes: { [string]: RemoteEvent })
    remotes.ToggleAutoSmash.OnServerEvent:Connect(function(player: Player)
        local p = PlayerState.get(player)
        p.autoSmash = not (p.autoSmash ~= false)
        local key = if p.autoSmash then "toast_auto_on" else "toast_auto_off"
        remotes.ToastMsg:FireClient(player, LocalePack.t(PlayerState.locale(player), key))
        PlayerState.sync(player)
    end)
    task.spawn(function()
        while true do
            task.wait(0.55)
            for _, player in ipairs(Players:GetPlayers()) do
                local p = PlayerState.peek(player)
                local char = player.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
                if p and hrp and p.autoSmash ~= false then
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
