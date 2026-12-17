--!strict
-- One claim, two doors: prompt and touch, both guarded by the pure rule.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Claim = require(ReplicatedStorage.Framework.Capability.Collectables.Claim)
local Types = require(script.Parent.Types)

local REACH = 16

local Claimer = {}

function Claimer.bind(env: Types.Env, record: Types.Record)
    local part, prompt = record.part, record.prompt
    -- One claim, two doors: the prompt for whoever looks for it, and touch for everyone else.
    -- The same pure rule and the same `active` flag guard both, so a touch and a
    -- press can never pay twice.
    local function claim(player: Player)
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not root or not root:IsA("BasePart") then
            return
        end

        -- The pure rule decides: live collectable, and the player close enough.
        local claimable = Claim.canTake(
            { active = record.active, X = record.base.X, Y = record.base.Y, Z = record.base.Z },
            { X = root.Position.X, Y = root.Position.Y, Z = root.Position.Z },
            REACH
        )
        if not claimable then
            return
        end

        record.active = false
        prompt.Enabled = false
        part.Transparency = 1

        env.economy.add(player, record.value, "collectable")
        env.progress.add(player, "orbs", 1)
        env.collected:fire(player, record.value)

        task.delay(env.respawnSeconds, function()
            if record.part.Parent == nil then
                return
            end
            record.active = true
            prompt.Enabled = true
            part.Transparency = 0
        end)
    end

    prompt.Triggered:Connect(claim)
    part.Touched:Connect(function(hit: BasePart)
        local player = Players:GetPlayerFromCharacter(hit.Parent)
        if player then
            claim(player)
        end
    end)
end

return Claimer
